"""Listet Dateien eines Ordners mit Groesse, Hash und Verweisanzahl (nur lesen).
Aufruf: python3 -X utf8 tools/datei_inventar.py <ordner> [--refs]  (Ausgabe: Markdown-Tabelle)"""
import hashlib, os, sys
SKIP = {".git", "node_modules", "Packages", "_archiv"}
def walk(root):
    for d, ds, fs in os.walk(root):
        ds[:] = [x for x in ds if x not in SKIP]
        for f in fs:
            yield os.path.join(d, f)
def sha(p):
    h = hashlib.sha1()
    with open(p, "rb") as f:
        for b in iter(lambda: f.read(1 << 20), b""):
            h.update(b)
    return h.hexdigest()[:10]
def main():
    root = sys.argv[1] if len(sys.argv) > 1 else "."
    refs = "--refs" in sys.argv
    files = sorted(walk(root))
    corpus = ""
    if refs:
        for d in ("src", "tools", "tests", "docs", ".claude"):
            for p in walk(d):
                if p.endswith((".luau", ".lua", ".md", ".ps1", ".py", ".json", ".toml", ".bat")):
                    try: corpus += open(p, encoding="utf-8", errors="ignore").read()
                    except OSError: pass
        for p in ("default.project.json",):
            if os.path.exists(p): corpus += open(p, encoding="utf-8", errors="ignore").read()
    print("| Datei | KB | Hash |" + (" Verweise |" if refs else ""))
    print("|---|---|---|" + ("---|" if refs else ""))
    for p in files:
        name = os.path.splitext(os.path.basename(p))[0]
        row = f"| {p.replace(os.sep, '/')} | {os.path.getsize(p)//1024} | {sha(p)} |"
        if refs: row += f" {corpus.count(name)} |"
        print(row)
main()
