import tempfile, unittest
from pathlib import Path

class CacheTests(unittest.TestCase):
    def test_persistent_pending_job_becomes_ready_without_changing_original(self):
        import service
        with tempfile.TemporaryDirectory() as d:
            s = service.Store(str(Path(d)/'cache.db'))
            item={'id':'one','title':'Original CVE-2026-12345','summary':'Description 1.2.3'}
            self.assertEqual('pending',s.submit(item).get('status'))
            self.assertTrue(s.work_one(lambda text: 'TR '+text))
            self.assertEqual('TR '+item['title'],s.submit(item)['title'])
            self.assertEqual('ready',service.Store(str(Path(d)/'cache.db')).submit(item)['status'])
            self.assertEqual('Original CVE-2026-12345',item['title'])

    def test_failure_is_explicit_and_changed_text_invalidates_cached_translation(self):
        import service
        with tempfile.TemporaryDirectory() as d:
            s=service.Store(str(Path(d)/'cache.db'))
            item={'id':'one','title':'Original','summary':''}
            s.submit(item)
            def fail(text): raise RuntimeError('secret exception detail')
            self.assertTrue(s.work_one(fail))
            result=s.submit(item)
            self.assertEqual('error',result['status'])
            self.assertIsNone(result['title'])
            self.assertEqual('translation_failed',result['error'])
            self.assertEqual('pending',s.submit({**item,'title':'Changed'})['status'])

    def test_product_cve_version_are_preserved_when_model_alters_them(self):
        import service
        # Deliberately destructive model verifies the production protection path.
        def raw(s): return s.replace('Microsoft','Mikrosoft').replace('Windows','Pencereler').replace('CVE-2026-12345','bozuk').replace('3.14.2','314')
        text='Microsoft Windows CVE-2026-12345 affects version 3.14.2.'
        self.assertTrue(hasattr(service,'protected_translate'), 'Token protection is missing')
        result=service.protected_translate(text,raw)
        for token in ['Microsoft','Windows','CVE-2026-12345','3.14.2']:
            self.assertIn(token,result)

    def test_http_batch_enqueues_and_reads_cache_and_rejects_bad_input(self):
        import service, threading, urllib.request, urllib.error, json
        self.assertTrue(hasattr(service,'make_server'), 'HTTP service is missing')
        with tempfile.TemporaryDirectory() as d:
            store=service.Store(str(Path(d)/'cache.db'))
            server=service.make_server(store,('127.0.0.1',0))
            threading.Thread(target=server.serve_forever,daemon=True).start()
            base='http://127.0.0.1:'+str(server.server_port)
            item={'id':'one','title':'Title','summary':'Summary'}
            def post(body):
                req=urllib.request.Request(base+'/translations/batch',data=json.dumps(body).encode(),headers={'Content-Type':'application/json'})
                return json.load(urllib.request.urlopen(req))
            try:
                self.assertEqual('pending',post([item])['one']['status'])
                store.work_one(lambda x:'TR '+x)
                self.assertEqual('ready',post([item])['one']['status'])
                with self.assertRaises(urllib.error.HTTPError) as err: post([{'id':'invalid'}])
                self.assertEqual(400,err.exception.code)
                err.exception.close()
                self.assertEqual('ok',json.load(urllib.request.urlopen(base+'/health'))['status'])
            finally: server.shutdown(); server.server_close()

    def test_single_article_http_request_promotes_without_bulk_scan_promotion(self):
        import json, service, threading, urllib.request
        with tempfile.TemporaryDirectory() as d:
            store=service.Store(str(Path(d)/'cache.db'))
            server=service.make_server(store,('127.0.0.1',0))
            thread=threading.Thread(target=server.serve_forever,daemon=True)
            thread.start()
            url='http://127.0.0.1:'+str(server.server_port)+'/translations/batch'
            items=[{'id':str(i),'title':'Article '+str(i),'summary':''} for i in range(4)]
            def post(items):
                request=urllib.request.Request(url,data=json.dumps(items).encode())
                with urllib.request.urlopen(request,timeout=5) as response:
                    return json.load(response)
            try:
                post(items)
                post([items[2]])
                post(items)
                seen=[]
                def translate(text):
                    seen.append(text)
                    return 'TR '+text
                store.work_one(translate)
                self.assertEqual([items[2]['title']],seen)
                self.assertEqual('ready',post([items[2]])['2']['status'])
                with store.connect() as db:
                    priorities={row['id']:row['priority'] for row in db.execute('SELECT id,priority FROM jobs')}
                self.assertEqual({'0':0,'1':0,'2':1,'3':0},priorities)
            finally:
                server.shutdown(); server.server_close(); thread.join()

    def test_existing_cache_schema_migrates_without_losing_jobs(self):
        import sqlite3, service
        with tempfile.TemporaryDirectory() as d:
            path=str(Path(d)/'cache.db')
            with sqlite3.connect(path) as db:
                db.execute('CREATE TABLE jobs (id TEXT PRIMARY KEY, fingerprint TEXT, title TEXT, summary TEXT, status TEXT, tr_title TEXT, tr_summary TEXT, error TEXT, retry REAL DEFAULT 0)')
                db.execute("INSERT INTO jobs VALUES ('old','fingerprint','Original','','ready','Cached','',NULL,0)")
            db.close()
            store=service.Store(path)
            # Reopening an already migrated cache must also be safe.
            store=service.Store(path)
            with store.connect() as db:
                row=db.execute("SELECT * FROM jobs WHERE id='old'").fetchone()
            self.assertIn('priority',row.keys())
            self.assertEqual(0,row['priority'])
            self.assertEqual('ready',row['status'])
            self.assertEqual('Cached',row['tr_title'])

    def test_reader_priority_survives_bulk_scans_and_runs_before_fifo_backlog(self):
        import service
        with tempfile.TemporaryDirectory() as d:
            store=service.Store(str(Path(d)/'cache.db'))
            items=[{'id':str(i),'title':'Article '+str(i),'summary':''} for i in range(4)]
            for item in items: store.submit(item)
            store.submit(items[2],priority=True)
            # Both unchanged and refreshed background submissions retain reader intent.
            for item in items: store.submit(item)
            items[2]={**items[2],'title':'Updated article'}
            store.submit(items[2])
            store=service.Store(store.path)
            seen=[]
            def translate(text):
                seen.append(text)
                return 'TR '+text
            store.work_one(translate)
            self.assertEqual([items[2]['title']],seen)
            self.assertEqual('ready',store.submit(items[2])['status'])
            for _ in range(3): store.work_one(translate)
            self.assertEqual([items[i]['title'] for i in [2,0,1,3]],seen)
            self.assertFalse(store.work_one(translate))

    def test_reader_priority_uses_fifo_among_promoted_jobs(self):
        import service
        with tempfile.TemporaryDirectory() as d:
            store=service.Store(str(Path(d)/'cache.db'))
            items=[{'id':str(i),'title':'Article '+str(i),'summary':''} for i in range(3)]
            for item in items: store.submit(item)
            for i in [2,1]: store.submit(items[i],priority=True)
            seen=[]
            def translate(text):
                seen.append(text)
                return text
            for _ in items: store.work_one(translate)
            self.assertEqual([items[i]['title'] for i in [1,2,0]],seen)

    def test_reader_priority_preserves_error_backoff_and_pending_first_order(self):
        import service
        from unittest.mock import patch
        with tempfile.TemporaryDirectory() as d, patch('service.time.time',return_value=1000) as clock:
            store=service.Store(str(Path(d)/'cache.db'))
            failed={'id':'failed','title':'Broken','summary':''}
            store.submit(failed)
            def fail(text): raise ValueError('model failed')
            store.work_one(fail)
            self.assertEqual('error',store.submit(failed,priority=True)['status'])
            with store.connect() as db:
                self.assertEqual(1300,db.execute("SELECT retry FROM jobs WHERE id='failed'").fetchone()['retry'])
            self.assertFalse(store.work_one(lambda text: text))
            pending={'id':'pending','title':'New article','summary':''}
            store.submit(pending)
            clock.return_value=1400
            seen=[]
            def translate(text):
                seen.append(text)
                return 'TR '+text
            store.work_one(translate)
            self.assertEqual(['New article'],seen)
            self.assertEqual('error',store.submit(failed)['status'])
            store.work_one(translate)
            self.assertEqual(['New article','Broken'],seen)
            self.assertEqual('ready',store.submit(failed,priority=True)['status'])
            self.assertFalse(store.work_one(translate))

    def test_pending_jobs_run_before_due_failed_retries(self):
        import service
        with tempfile.TemporaryDirectory() as d:
            store=service.Store(str(Path(d)/'cache.db'))
            failed={'id':'first','title':'Broken','summary':''}
            pending={'id':'second','title':'New article','summary':''}
            store.submit(failed)
            def fail(text): raise ValueError('model failed')
            store.work_one(fail)
            with store.connect() as db: db.execute('UPDATE jobs SET retry=0')
            store.submit(pending)
            store.work_one(lambda text:'TR '+text)
            self.assertEqual('ready',store.submit(pending)['status'])
            self.assertEqual('error',store.submit(failed)['status'])
            store.work_one(lambda text:'TR '+text)
            self.assertEqual('ready',store.submit(failed)['status'])

    def test_truncated_model_segments_are_retried_as_bounded_safe_phrases(self):
        import service
        model=service.Model.__new__(service.Model)
        calls=[]
        def raw(text):
            calls.append(text)
            if len(text)>90: raise ValueError('output_truncated')
            return text.replace('vulnerability','güvenlik açığı').replace('allows','izin verir')
        model.raw=raw
        text='Microsoft Windows contains a vulnerability that allows remote attackers to exploit `select: false` and CVE-2026-12345 in version 3.14.2 without authentication.'
        result=model.translate(text)
        self.assertIn('güvenlik açığı',result)
        for token in ['Microsoft','Windows','`select: false`','CVE-2026-12345','3.14.2']:
            self.assertIn(token,result)
        self.assertLess(len(calls),20)

    def test_real_cpu_model_translates_without_changing_identifiers(self):
        import os, service
        if not os.environ.get('MODEL_DIR'): self.skipTest('real model path not provided')
        self.assertTrue(hasattr(service,'Model'), 'Production model adapter is missing')
        model=service.Model(os.environ['MODEL_DIR'])
        original='Microsoft Windows 11 contains a remote code execution vulnerability (CVE-2026-12345).'
        result=model.translate(original)
        self.assertNotEqual(original,result)
        for token in ['Microsoft','Windows','11','CVE-2026-12345']: self.assertIn(token,result)
        self.assertIn('kod',result.lower())

    def test_real_github_headline_translates_prose_not_just_package_name(self):
        import os, service
        if not os.environ.get('MODEL_DIR'): self.skipTest('real model path not provided')
        model=service.Model(os.environ['MODEL_DIR'])
        text='Laravel: Cross-Origin Auth Token Leakage Through Broadcasting JSONP Callback'
        result=model.translate(text)
        self.assertIn('Laravel',result)
        self.assertIn('JSONP',result)
        self.assertNotIn('Auth Token Leakage Through Broadcasting',result)
        self.assertRegex(result.lower(),r'sız|sızdır|sızınt')

    def test_sentence_splitting_preserves_multiline_code_verbatim(self):
        import service
        model=service.Model.__new__(service.Model)
        model.raw=lambda text:text.replace('const','sabit').replace('allows','izin verir')
        code='```js\nconst value = 1;\n// First. Second sentence.\n```'
        result=model.translate('The vulnerability allows execution.\n'+code+'\nApply patches.')
        self.assertIn(code,result)
        self.assertIn('izin verir',result)

    def test_embedded_backticks_do_not_close_a_fenced_code_block(self):
        import service
        model=service.Model.__new__(service.Model)
        code='```python\nvalue = "```"\nprint(123)\n```'
        calls=[]
        def raw(value):
            calls.append(value)
            return value.replace('value','bozuk').replace('print','bozuk').replace('patches','yamalar')
        model.raw=raw
        result=model.translate('Apply patches.\n'+code+'\nApply patches.')
        self.assertEqual(['Apply patches.','Apply patches.'],calls)
        self.assertIn(code,result)
        self.assertEqual('Apply yamalar. '+code+' Apply yamalar.',result)

    def test_only_matching_fence_lines_close_code_blocks(self):
        import service
        cases=[
            ('````python', '```\nprint(123)', '`````'),
            ('~~~python', '```\n~~~ trailing text\nprint(123)', '~~~~'),
            ('   ```python', '    ```\n``` trailing text\n~~~\nprint(123)', '   ```` \t'),
            ('````python', 'value = "````"\r\n```\r\nprint(123)', '````'),
        ]
        for opener,body,closer in cases:
            with self.subTest(opener=opener,body=body):
                newline='\r\n' if '\r\n' in body else '\n'
                code=opener+newline+body+newline+closer
                calls=[]
                def raw(value):
                    calls.append(value)
                    return value.replace('print','bozuk').replace('patches','yamalar')
                model=service.Model.__new__(service.Model)
                model.raw=raw
                result=model.translate('Apply patches.\n'+code+'\nApply patches.')
                self.assertEqual(['Apply patches.','Apply patches.'],calls)
                self.assertIn(code,result)
                self.assertEqual('Apply yamalar. '+code+' Apply yamalar.',result)

    def test_1000_character_summary_segments_without_losing_identifiers_or_code(self):
        import service
        model=service.Model.__new__(service.Model)
        code='```js\nconst value = 1;\n// First. Second sentence.\n```'
        prefix='Microsoft Windows CVE-2026-12345 version 3.14.2 uses `select: false` '
        prose=prefix+('ordinary prose words '*50)
        text=prose[:1000-len(code)-1].rstrip()+' '+code
        text=text.ljust(1000)
        self.assertEqual(1000,len(text))
        accepted=[]
        rejected=[]
        def raw(value):
            # Deterministic size-limited adapter exercises the real retry/protection path.
            self.assertNotIn('```',value)
            if len(value)>120:
                rejected.append(value)
                raise ValueError('segment_too_long')
            accepted.append(value)
            return value.strip()
        model.raw=raw
        result=model.translate(text)
        self.assertTrue(rejected)
        self.assertGreater(len(accepted),1)
        self.assertEqual(text.rstrip(),result)
        for token in ['Microsoft Windows','CVE-2026-12345','3.14.2','`select: false`',code]:
            self.assertIn(token,result)

    def test_1000_character_unbreakable_prose_fails_instead_of_truncating(self):
        import service
        model=service.Model.__new__(service.Model)
        def raw(value):
            if len(value)>120: raise ValueError('segment_too_long')
            return value
        model.raw=raw
        with self.assertRaisesRegex(ValueError,'^segment_too_long$'):
            model.translate('a'*1000)

    def test_fenced_code_is_never_translated_even_when_model_rejects_it(self):
        import service
        code='```js const spawn = require("cross-spawn"); spawn.sync("foo.cmd", ["x\\\\\\\\"]); ```'
        text='The vulnerability allows execution. '+code+' Apply patches.'
        def raw(value):
            if 'spawn.sync' in value: raise ValueError('output_truncated')
            return value.replace('allows','izin verir').replace('patches','yamalar')
        result=service.protected_translate(text,raw)
        self.assertIn(code,result)
        self.assertIn('izin verir',result)
        self.assertIn('yamalar',result)

    def test_urls_and_release_branch_versions_remain_verbatim(self):
        import service
        text='see https://github.com/laravel/framework/pull/62589 and release 12.x or 13.x.'
        def raw(value):
            return value.replace('https://','https : //').replace('12.x','12 .x').replace('13.x','13 .x').replace('see','Bakınız')
        result=service.protected_translate(text,raw)
        for token in ['https://github.com/laravel/framework/pull/62589','12.x','13.x']:
            self.assertIn(token,result)
        self.assertIn('Bakınız',result)

    def test_lowercase_package_prefix_is_preserved(self):
        import service
        def raw(text): return text.replace('cross-spawn','çapraz doğurma').replace('allows','izin verir')
        result=service.protected_translate('cross-spawn: allows command injection on Windows.',raw)
        self.assertIn('cross-spawn:',result)
        self.assertIn('izin verir',result)

    def test_protection_keeps_sentence_context_and_never_translates_tiny_fragments(self):
        import service
        calls=[]
        def raw(s): calls.append(s); return s.replace('contains','içerir').replace('Microsoft','Mikrosoft')
        result=service.protected_translate('Microsoft Windows contains CVE-2026-12345.',raw)
        self.assertEqual(2,len(calls))
        self.assertNotIn('Microsoft',calls[1])
        self.assertNotIn('__',result)
        self.assertIn('Microsoft Windows',result)

    def test_unreliable_placeholders_fall_back_to_safe_phrases(self):
        import service
        def raw(s): return s.replace('Microsoft','Mikrosoft').replace('__0__','lost').replace('contains','içerir')
        result=service.protected_translate('Microsoft Windows contains a vulnerability.',raw)
        self.assertIn('Microsoft Windows',result)
        self.assertIn('içerir',result)
        self.assertNotIn('lost',result)

class HttpReliabilityTests(unittest.TestCase):
    def test_cache_failure_returns_sanitized_retryable_service_error(self):
        import json, service, threading, urllib.error, urllib.request
        with tempfile.TemporaryDirectory() as d:
            store=service.Store(str(Path(d)/'cache.db'))
            server=service.make_server(store,('127.0.0.1',0))
            errors=[]
            server.handle_error=lambda *args:errors.append('unhandled exception')
            thread=threading.Thread(target=server.serve_forever,daemon=True)
            thread.start()
            try:
                with store.connect() as db: db.execute('DROP TABLE jobs')
                body=json.dumps([{'id':'one','title':'Original','summary':''}]).encode()
                request=urllib.request.Request('http://127.0.0.1:'+str(server.server_port)+'/translations/batch',data=body)
                with self.assertRaises(urllib.error.HTTPError) as caught:
                    urllib.request.urlopen(request,timeout=5)
                with caught.exception as response:
                    self.assertEqual(503,response.code)
                    self.assertEqual({'error':'translation_unavailable'},json.load(response))
                    self.assertEqual('5',response.headers.get('Retry-After'))
                self.assertEqual([],errors)
            finally:
                server.shutdown(); server.server_close(); thread.join()

    def test_disconnected_client_does_not_raise_or_lose_queued_job(self):
        import json, service, socket, struct, threading, urllib.request
        from unittest.mock import patch
        entered, release, finished = threading.Event(), threading.Event(), threading.Event()
        errors=[]
        with tempfile.TemporaryDirectory() as d:
            store=service.Store(str(Path(d)/'cache.db'))
            submit=store.submit
            def delayed_submit(item, priority=False):
                result=submit(item,priority=priority)
                entered.set()
                if not release.wait(5): raise RuntimeError('test release timed out')
                return result
            server=service.make_server(store,('127.0.0.1',0))
            original_process=server.process_request_thread
            def process(request, address):
                try: original_process(request,address)
                finally: finished.set()
            server.process_request_thread=process
            server.handle_error=lambda *args: errors.append('unhandled request exception')
            thread=threading.Thread(target=server.serve_forever,daemon=True)
            thread.start()
            item={'id':'disconnect','title':'Original','summary':''}
            try:
                with patch.object(store,'submit',side_effect=delayed_submit):
                    client=socket.create_connection(server.server_address,timeout=5)
                    body=json.dumps([item]).encode()
                    client.sendall(b'POST /translations/batch HTTP/1.0\r\nContent-Length: '+str(len(body)).encode()+b'\r\n\r\n'+body)
                    self.assertTrue(entered.wait(5))
                    client.setsockopt(socket.SOL_SOCKET,socket.SO_LINGER,struct.pack('ii',1,0))
                    client.close()
                    release.set()
                    self.assertTrue(finished.wait(5))
                self.assertEqual([],errors)
                self.assertEqual('pending',store.submit(item)['status'])
                with urllib.request.urlopen('http://127.0.0.1:'+str(server.server_port)+'/health') as response:
                    self.assertEqual('ok',json.load(response)['status'])
            finally:
                release.set()
                server.shutdown(); server.server_close(); thread.join()

if __name__=='__main__': unittest.main()