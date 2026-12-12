import io, os, re
root = os.getcwd()
files = sorted(f for f in os.listdir(root) if f.endswith(".html"))
bad = []
for f in files:
    html = io.open(os.path.join(root, f), encoding="utf-8").read()
    for m in re.finditer(r'(?:href|src)="([^"]+)"', html):
        u = m.group(1)
        if u.startswith(("http", "#", "mailto:", "data:")):
            continue
        p = u.split("#")[0]
        if not p:
            continue
        cur = root; ok = True
        for part in p.replace("/", "\\").split("\\"):
            if part in ("", "."):
                continue
            if part not in os.listdir(cur):
                ok = False; break
            cur = os.path.join(cur, part)
        if not ok:
            bad.append((f, u, "missing"))
    for tag in ("div","table","figure","pre","ol","ul","dl","article","nav","section"):
        o = len(re.findall(r"<%s[\s>]" % tag, html)); c = len(re.findall(r"</%s>" % tag, html))
        if o != c:
            bad.append((f, tag, "open=%d close=%d" % (o, c)))
print("html files:", len(files))
print("problems:", bad if bad else "none")
