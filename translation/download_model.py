"""Download pinned QuickMT en→tr weights (CC BY 4.0), no API key/service."""
import argparse
import hashlib
from pathlib import Path
import urllib.request

REPO='quickmt/quickmt-en-tr'
REVISION='32ae64a2a1373c6057dac8d641cba8e10d0549c6'
FILES={'README.md': 'e309b713870be46e17a1013a8d96331089b56dd6aa51ce9ba6f393ec5cf2ca04', 'config.json': '66edc5d58ceb812a41b4b784497001f815c35400884f40984b19de29e1bc3d69', 'model.bin': '79394af8333ac9a41cda7813cd7e00c3c324e228aac34dcb7d03afce146ef5d2', 'source_vocabulary.json': 'd4c23c0b330328199b2bc2dfed7eff3ae8b163314b0ee6d24f8a03f60687b55e', 'src.spm.model': '5c4b6f8bf657c61b0219015022eba70ae06f19c7ae4ac9bd7dbacdb9bafa2ea4', 'target_vocabulary.json': 'e8ae340558f907c249f17fd82c002e742b3a0cebb96f2cd72561749cdbaee521', 'tgt.spm.model': '453f064230753d99aecab739b8de017e91836692acd2566812de6f96ffa83f26'}
p=argparse.ArgumentParser()
p.add_argument('destination');p.add_argument('--cached-source')
a=p.parse_args()
root=Path(a.destination);root.mkdir(parents=True,exist_ok=True)
for name,expected in FILES.items():
    data=(Path(a.cached_source)/name).read_bytes() if a.cached_source else urllib.request.urlopen(f'https://huggingface.co/{REPO}/resolve/{REVISION}/{name}',timeout=120).read()
    if hashlib.sha256(data).hexdigest()!=expected: raise SystemExit('Model checksum mismatch: '+name)
    (root/name).write_bytes(data)
print('Verified model: '+REPO+'@'+REVISION)
