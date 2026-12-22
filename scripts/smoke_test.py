"""Read-only live smoke test. Usage: python scripts/smoke_test.py BASE_URL"""
import json, sys, urllib.error, urllib.parse, urllib.request
base=(sys.argv[1] if len(sys.argv)>1 else "http://127.0.0.1:30880").rstrip("/")
def get(path):
    with urllib.request.urlopen(base+path,timeout=20) as response:
        assert response.status==200
        return json.load(response)
assert get("/health")["application"]=="Mergen"
assert get("/ready")["status"]=="ready"
categories=get("/api/categories")
assert {c["slug"] for c in categories}=={"gundem","spor","magazin","teknoloji","saglik","yazilim","siber-guvenlik"}
page=get("/api/articles?pageSize=3")
assert page["total"]>0 and len(page["items"])>0
article=page["items"][0]
assert get("/api/articles/"+article["id"])["url"]==article["url"]
for category in categories:
    result=get("/api/articles?"+urllib.parse.urlencode({"category":category["slug"],"pageSize":3}))
    assert all(a["categorySlug"]==category["slug"] for a in result["items"])
    print(category["name"]+": "+str(result["total"]))
try:
    get("/api/articles?page=0")
    raise AssertionError("Invalid page was accepted")
except urllib.error.HTTPError as error:
    assert error.code==400
with urllib.request.urlopen(base+"/",timeout=20) as response:
    assert response.headers.get("Referrer-Policy")=="no-referrer"
    html=response.read().decode()
assert "flutter_bootstrap.js" in html
with urllib.request.urlopen(base+"/flutter_bootstrap.js",timeout=20) as response:
    assert response.status==200 and len(response.read())>100
print("PASS: Flutter assets + same-origin API + real database news. Total:",page["total"])
