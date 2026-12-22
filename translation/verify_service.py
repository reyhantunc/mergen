"""Exercise actual local HTTP queue and CPU model with captured deployed articles.

Run with MODEL_DIR pointing at the verified QuickMT model. Uses an isolated
SQLite cache, never the deployed cache or the news database. JSON is stdout.
"""
import json
import os
from pathlib import Path
import resource
import tempfile
import threading
import time
import urllib.error
import urllib.request

import service


def main():
    samples=json.loads((Path(__file__).parent/'verification/deployed-samples.json').read_text())
    wanted={'9136bdf6-d3c4-4715-9d26-24edca44ab1d',
            '7e440693-56de-4757-8b0c-41ad72243061',
            '2c642b86-2994-4ea6-9f4b-89d2490cd99b',
            '27556f13-21dd-4568-ad45-6e4bf222c778'}
    selected=[item for item in samples if item['id'] in wanted]
    assert len(selected)==len(wanted)
    model=service.Model(os.environ['MODEL_DIR'])
    results=[]
    with tempfile.TemporaryDirectory() as directory:
        store=service.Store(str(Path(directory)/'cache.db'))
        server=service.make_server(store,('127.0.0.1',0))
        thread=threading.Thread(target=server.serve_forever,daemon=True)
        thread.start()
        base='http://127.0.0.1:'+str(server.server_port)
        def post(items):
            request=urllib.request.Request(base+'/translations/batch',data=json.dumps(items).encode(),headers={'Content-Type':'application/json'})
            with urllib.request.urlopen(request,timeout=15) as response:
                return json.load(response)
        try:
            for article in selected:
                item={key:article[key] for key in ('id','title','summary')}
                original=dict(item)
                started=time.monotonic()
                assert post([item])[item['id']]['status']=='pending'
                assert store.work_one(model.translate)
                translated=post([item])[item['id']]
                assert item==original
                with store.connect() as db:
                    stored=db.execute('SELECT title,summary FROM jobs WHERE id=?',(item['id'],)).fetchone()
                assert dict(stored)=={key:item[key] for key in ('title','summary')}
                results.append({'id':item['id'],'sourceName':article['sourceName'],
                                'originalTitle':item['title'],'translation':translated,
                                'originalsUnchanged':True,'seconds':round(time.monotonic()-started,3)})
            try:
                post([{'id':'invalid'}])
                raise AssertionError('Invalid request was accepted')
            except urllib.error.HTTPError as error:
                with error:
                    invalid={'status':error.code,'body':json.load(error)}
                assert invalid=={'status':400,'body':{'error':'invalid_request'}}
        finally:
            server.shutdown(); server.server_close(); thread.join()
    print(json.dumps({'engine':service.ENGINE,'results':results,'invalidRequest':invalid,
                      'rssKib':resource.getrusage(resource.RUSAGE_SELF).ru_maxrss},ensure_ascii=False,indent=2),flush=True)
    assert all(row['translation']['status']=='ready' for row in results), 'At least one actual sample failed'


if __name__=='__main__':
    main()
