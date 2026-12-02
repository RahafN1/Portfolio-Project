import json
from collections import Counter
from pathlib import Path

d = Path(__file__).parent / "routes"
for i in range(24, 30):
    p = d / f"{i}.geojson"
    data = json.loads(p.read_text(encoding="utf-8"))
    feats = data.get("features", [])
    types = Counter((f.get("geometry") or {}).get("type") for f in feats)
    print(f"--- {i} | {p.stat().st_size // 1024} KB | {dict(types)}")
    for f in feats:
        g = f.get("geometry") or {}
        t = g.get("type")
        name = (f.get("properties") or {}).get("name")
        if t == "LineString":
            c = g["coordinates"]
            print(f"   LINE  {name!r} points={len(c)} first={c[0][:2]} last={c[-1][:2]}")
        elif t == "MultiLineString":
            n = sum(len(s) for s in g["coordinates"])
            print(f"   MULTI {name!r} points={n}")
        elif t == "Point" and name in ("start", "end"):
            print(f"   {name.upper():5} {g['coordinates'][:2]}")
        elif t not in ("Point",):
            print(f"   ODD   {name!r} type={t} keys={list(g.keys())}")
