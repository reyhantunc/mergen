"""Local translation queue; originals are never written back to the news database."""
import hashlib
import json
import sqlite3
import time
import re
from contextlib import contextmanager
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

# Copy technical identifiers and product-name tokens verbatim when a model changes them.
TECHNICAL = re.compile(r"```[\s\S]*?```|https?://[^\s<>`\[\]()]+|\bv?\d+(?:\.\d+)*\.[xX]\b|^[A-Za-z0-9@][\w@./-]*(?=:)|CVE-\d{4}-\d{4,}|GHSA-[\w-]+|(?:v?\d+\.)+\d+[\w.-]*|\b\d+(?:[-.]\d+)*\b|`[^`]+`|[\w@]+(?:[./_@][\w.-]+)+|\b[A-Za-z]*\d+[A-Za-z0-9]*\b|\b[A-Za-z]*[a-z][A-Z][A-Za-z]*\b|\b[A-Z][A-Za-z0-9]+\b")
GENERIC = set('A An The This That It In On At Of For To With From As And Or By If Is Are Has Have Can Could Will Would May Must Apply Follow Known Improper Incorrect Missing Use After Before When During Allows Remote Code Execution Vulnerability Cross Site Scripting Authentication Authorization Denial Service Information Disclosure Privilege Escalation Arbitrary Read Write Injection Security Update Buffer Overflow Integer Out Bounds Unauthenticated Attacker Neutralization Input Web Page Generation Access Control Traversal Directory File Path Request Forgery Execution Deserialization Untrusted Data Side Reflected Stored SQL Improperly Unrestricted Upload Download Command Injection Weakness Uninitialized Memory Corruption Uncontrolled Resource Consumption Protection Sensitive Exposure Null Pointer Dereference Unauthenticated Sensitive Stack Heap Based Overflow Flaw Attack Critical High Medium Low Severity Versions Version Prior Patch Updated Released Affected Unvalidated Unchecked Insufficient Validation Escaping Bypass Certificate Cryptographic Unsafe Race Condition Type Confusion Use After Free Double Summary Impact Details Without Depending Fixed Because Port Stakeholders Prioritizing Updates Risk Notes Forensics Triage Requirements Opener Policy Single Sign Origin Unauthorized Auth Token Leakage Through Broadcasting Callback Numeric Argument Preservation Permissions Permission Assignment'.split())

def protected_translate(text, raw):
    spans=[]
    for m in TECHNICAL.finditer(text):
        if m.group() in GENERIC: continue
        if spans and text[spans[-1][1]:m.start()].isspace():
            spans[-1]=(spans[-1][0],m.end())
        else: spans.append((m.start(),m.end()))
    try:
        natural=raw(text)
    except ValueError as error:
        if not spans or str(error) not in ('segment_too_long','output_truncated'): raise
        natural=None
    if natural is not None and all(natural.count(text[start:end]) >= text.count(text[start:end]) for start,end in spans):
        return natural
    values=[]
    pieces=[]
    pos=0
    for start,end in spans:
        values.append(text[start:end])
        pieces.extend([text[pos:start],f'__{len(values)-1}__'])
        pos=end
    pieces.append(text[pos:])
    output=raw(''.join(pieces))
    for i,value in enumerate(values):
        marker=f'__{i}__'
        if output.count(marker)!=1:
            chunks=[]
            pos=0
            for start,end in spans:
                chunk=text[pos:start]
                chunks.append(raw(chunk) if re.search(r'[A-Za-z]',chunk) else chunk)
                chunks.append(text[start:end])
                pos=end
            tail=text[pos:]
            chunks.append(raw(tail) if re.search(r'[A-Za-z]',tail) else tail)
            return ' '.join(x.strip() for x in chunks if x.strip())
        output=output.replace(marker,value)
    if re.search(r'__\s*\d+\s*__',output): raise ValueError('unexpected_placeholder')
    return output

ENGINE = 'quickmt-en-tr-32ae64a-ct2-int8-v2'

class Store:
    def __init__(self, path):
        self.path = path
        with self.connect() as db:
            db.execute('PRAGMA journal_mode=WAL')
            db.execute('CREATE TABLE IF NOT EXISTS jobs (id TEXT PRIMARY KEY, fingerprint TEXT, title TEXT, summary TEXT, status TEXT, tr_title TEXT, tr_summary TEXT, error TEXT, retry REAL DEFAULT 0)')
            if 'priority' not in {row['name'] for row in db.execute('PRAGMA table_info(jobs)')}:
                db.execute('ALTER TABLE jobs ADD COLUMN priority INTEGER NOT NULL DEFAULT 0')
    @contextmanager
    def connect(self):
        db = sqlite3.connect(self.path, timeout=10)
        db.row_factory = sqlite3.Row
        try:
            with db: yield db
        finally: db.close()
    def submit(self, item, priority=False):
        fingerprint = hashlib.sha256(json.dumps([ENGINE,item['title'],item['summary']],ensure_ascii=False).encode()).hexdigest()
        with self.connect() as db:
            db.execute('INSERT INTO jobs (id,fingerprint,title,summary,status) VALUES (?,?,?,?,?) ON CONFLICT(id) DO UPDATE SET fingerprint=excluded.fingerprint,title=excluded.title,summary=excluded.summary,status=excluded.status,tr_title=NULL,tr_summary=NULL,error=NULL,retry=0 WHERE jobs.fingerprint != excluded.fingerprint', (item['id'],fingerprint,item['title'],item['summary'],'pending'))
            if priority:
                db.execute('UPDATE jobs SET priority=1 WHERE id=?',(item['id'],))
            row = db.execute('SELECT * FROM jobs WHERE id=?',(item['id'],)).fetchone()
        return {'status':row['status'],'language':'tr','title':row['tr_title'],'summary':row['tr_summary'],'engine':ENGINE,'error':row['error']}
    def work_one(self, translate):
        with self.connect() as db:
            row = db.execute("SELECT * FROM jobs WHERE status='pending' OR (status='error' AND retry < ?) ORDER BY CASE status WHEN 'pending' THEN 0 ELSE 1 END, priority DESC, rowid LIMIT 1",(time.time(),)).fetchone()
        if row is None: return False
        try:
            title = translate(row['title'])
            summary = translate(row['summary']) if row['summary'].strip() else ''
            if not title.strip() or (row['summary'].strip() and not summary.strip()):
                raise ValueError('empty translation')
            with self.connect() as db:
                db.execute("UPDATE jobs SET status='ready',tr_title=?,tr_summary=?,error=NULL WHERE id=? AND fingerprint=?",(title,summary,row['id'],row['fingerprint']))
        except Exception:
            with self.connect() as db:
                db.execute("UPDATE jobs SET status='error',tr_title=NULL,tr_summary=NULL,error='translation_failed',retry=? WHERE id=? AND fingerprint=?",(time.time()+300,row['id'],row['fingerprint']))
        return True
def make_server(store, address):
    class Handler(BaseHTTPRequestHandler):
        def log_message(self, *args): pass
        def reply(self, code, body):
            data=json.dumps(body,ensure_ascii=False).encode()
            try:
                self.send_response(code)
                self.send_header('Content-Type','application/json; charset=utf-8')
                self.send_header('Content-Length',str(len(data)))
                if code==503: self.send_header('Retry-After','5')
                self.end_headers()
                self.wfile.write(data)
            except (BrokenPipeError, ConnectionResetError):
                # Callers may time out after enqueueing; the durable job still runs.
                self.close_connection=True
        def do_GET(self):
            self.reply(200,{'status':'ok'}) if self.path=='/health' else self.reply(404,{})
        def do_POST(self):
            if self.path!='/translations/batch': return self.reply(404,{})
            try:
                size=int(self.headers.get('Content-Length','0'))
                if size<=0 or size>250000: raise ValueError()
                items=json.loads(self.rfile.read(size))
                if not isinstance(items,list) or len(items)>100: raise ValueError()
                for item in items:
                    if not isinstance(item,dict) or any(not isinstance(item.get(k),str) for k in ['id','title','summary']): raise ValueError()
                    if not item['id'] or len(item['id'])>100 or len(item['title'])>500 or len(item['summary'])>1000: raise ValueError()
                self.reply(200,{i['id']:store.submit(i,priority=len(items)==1) for i in items})
            except (ValueError,KeyError,TypeError): self.reply(400,{'error':'invalid_request'})
            except sqlite3.Error: self.reply(503,{'error':'translation_unavailable'})
    return ThreadingHTTPServer(address,Handler)
class Model:
    def __init__(self, path):
        import ctranslate2, sentencepiece
        self.sp=sentencepiece.SentencePieceProcessor(model_file=path+'/src.spm.model')
        self.target_sp=sentencepiece.SentencePieceProcessor(model_file=path+'/tgt.spm.model')
        self.model=ctranslate2.Translator(path,device='cpu',compute_type='int8',intra_threads=1,inter_threads=1)
    def raw(self, text):
        if not re.search(r'[A-Za-z]',text): return text
        tokens=self.sp.encode(text.strip(),out_type=str)
        if len(tokens)>240: raise ValueError('segment_too_long')
        limit=min(300,max(20,len(tokens)*3))
        result=self.model.translate_batch([tokens],beam_size=5,max_decoding_length=limit)[0]
        if len(result.hypotheses[0])>=limit: raise ValueError('output_truncated')
        output=self.target_sp.decode(result.hypotheses[0])
        # Domain glossary corrects untranslated technical labels, never product names.
        glossary={'Incorrect Authorization':'hatalı yetkilendirme','Improper Neutralization of Input During Web Page Generation':'web sayfası oluşturulurken girdinin uygunsuz etkisizleştirilmesi','Cross-site Scripting':'siteler arası betik çalıştırma','remote code execution':'uzaktan kod yürütme','Vulnerability':'güvenlik açığı'}
        for en,tr in glossary.items(): output=re.sub(re.escape(en),lambda _:tr,output,flags=re.I)
        return output
    def translate_segment(self, text, depth=0):
        try:
            return protected_translate(text,self.raw)
        except ValueError as error:
            if str(error) not in ('segment_too_long','output_truncated') or depth>=6:
                raise
            # Split only outside literal identifiers/code, never return truncated output.
            spans=[match.span() for match in TECHNICAL.finditer(text)]
            boundaries=[match for match in re.finditer(r'\s+',text)
                        if match.start()>0 and match.end()<len(text)
                        and not any(start<match.end() and match.start()<end for start,end in spans)]
            if not boundaries: raise
            boundary=min(boundaries,key=lambda match:abs(match.start()-len(text)/2))
            return self.translate_segment(text[:boundary.start()],depth+1)+' '+self.translate_segment(text[boundary.end():],depth+1)
    def translate(self, text):
        # Copy fenced code verbatim before splitting prose into short sentences.
        # Retain legacy summaries with a fence immediately after prose and a space.
        opening=re.compile(r'(?m)(?:^ {0,3}|(?<=\S ))(?P<fence>`{3,}|~{3,})[^\r\n]*\r?\n')
        parts=[]
        pos=0
        while match:=opening.search(text,pos):
            fence=match['fence']
            closing=re.compile(r'(?m)^ {0,3}'+re.escape(fence[0])+'{'+str(len(fence))+r',}[ \t]*(?=\r?$)')
            end=closing.search(text,match.end())
            if end is None: break
            parts.extend(self.translate_segment(p) for p in
                         re.split(r'(?<=[.!?])\s+(?=[A-Z])|\n+',text[pos:match.start()]) if p.strip())
            parts.append(text[match.start():end.end()])
            pos=end.end()
        parts.extend(self.translate_segment(p) for p in
                     re.split(r'(?<=[.!?])\s+(?=[A-Z])|\n+',text[pos:]) if p.strip())
        return ' '.join(parts)

if __name__=='__main__':
    import os, threading
    store=Store(os.environ.get('CACHE_DB','/data/translations.db'))
    model=Model(os.environ.get('MODEL_DIR','/models/quickmt-en-tr'))
    def worker():
        while True:
            try:
                if not store.work_one(model.translate): time.sleep(1)
            except Exception:
                time.sleep(5)
    threading.Thread(target=worker,daemon=True).start()
    make_server(store,('0.0.0.0',8080)).serve_forever()