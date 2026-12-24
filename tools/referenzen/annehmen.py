#!/usr/bin/env python3
"""Annahme-Automat fuer Claude-Design-Lieferungen (GLB, HTML, Manifest). Stufe C (Skript misst).

    python3 -X utf8 tools/referenzen/annehmen.py                 # eingang\\ annehmen
    python3 -X utf8 tools/referenzen/annehmen.py --suche <ordner>   # nur LESEND melden (z. B. Downloads)
    python3 -X utf8 tools/referenzen/annehmen.py --kopiere <ordner> # Treffer nach eingang\\ KOPIEREN, Quelle bleibt
    python3 -X utf8 tools/referenzen/annehmen.py --bestand          # Dateien in ausgabe\\ als v1 eintragen (ueberschreibt nichts)
    python3 -X utf8 tools/referenzen/annehmen.py --index            # nur INDEX.md neu schreiben

Nichts wird geloescht. Angenommene Eingangsdateien wandern nach _archiv/<Datum>/eingang_angenommen/ (mit INHALT.md),
unbekannte Ids nach _archiv/<Datum>/unbekannte_id/. Die Datei wird nie nach ihrem Namen beurteilt, sondern nach ihrem Inhalt.
"""
import sys, os, re, json, glob, hashlib, shutil, struct, datetime

R = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lauf_messen as LM  # noqa: E402

CD0 = os.path.join(R, "docs", "neubau-360", "modelle", "claude_design")
PK = os.path.join(CD0, "pakete")
CD = os.environ.get("ANNEHMEN_ROOT", CD0)  # nur fuer Angriffstests auf eine Wegwerf-Kopie
ARCH = os.environ.get("ANNEHMEN_ARCHIV", os.path.join(R, "_archiv"))
D = {k: os.path.join(CD, k) for k in ("eingang", "ausgabe", "seiten", "fassungen", "renders", "bericht")}
HEUTE = datetime.date.today().isoformat()
GLOW_PLAN = {"base_or_stem": "base_plate", "top_shell_or_petals": "top_shell"}


def lesen(p):
    return open(p, encoding="utf-8").read()


def pakete():
    """id -> dict(typ, ziel, ordner, zone)"""
    res = {}
    for d in sorted(glob.glob(os.path.join(PK, "*", "*"))):
        if not os.path.isdir(d):
            continue
        i = os.path.basename(d)
        t = lesen(os.path.join(d, "PROMPT.md"))
        m = re.search(r"^TYPE: (\w+)", t, re.M)
        z = re.search(r"TARGET SIZE[^\n]*?:\s*([\d.]+) x ([\d.]+) x ([\d.]+)", t)
        res[i] = {"typ": m.group(1) if m else "ENEMY", "ziel": [float(x) for x in z.groups()] if z else None,
                  "ordner": d, "zone": os.path.basename(os.path.dirname(d))}
    return res


def sha(p):
    return hashlib.sha256(open(p, "rb").read()).hexdigest()


def erkennen(p, ids):
    """-> (art, id|None, fehler|None). art: glb, glb_spiel, html, manifest, unbekannt"""
    b = open(p, "rb").read()
    if b[:4] == b"glTF":
        try:
            jl = struct.unpack("<I", b[12:16])[0]
            j = json.loads(b[20:20 + jl])
        except Exception as e:
            return "glb", None, "JSON-Block ungueltig: %s" % e
        ex = [n.get("extras") for n in j.get("nodes", []) if isinstance(n.get("extras"), dict) and "id" in n["extras"]]
        i = ex[0]["id"] if ex else None
        namen = [n.get("name", "") for n in j.get("nodes", [])]
        spiel = sum(1 for n in namen if re.search(r"__[0-9A-F]{6}$", n)) >= 3
        if not i:
            c = [x for x in ids if any(n == x or n.startswith(x + "__") for n in namen)]
            i = c[0] if c else None
        fehler = None if struct.unpack("<I", b[8:12])[0] == len(b) else "Dateilaenge im Kopf stimmt nicht (abgeschnitten?)"
        return ("glb_spiel" if spiel else "glb"), i, fehler
    t = b[:400000].decode("utf-8", "ignore")
    if re.search(r"<!doctype html|<html", t[:2000], re.I):
        zaehl = {x: len(re.findall(r"\b%s\b" % re.escape(x), t)) for x in ids}
        zaehl = {k: v for k, v in zaehl.items() if v}
        return "html", (max(zaehl, key=zaehl.get) if zaehl else None), None
    try:
        j = json.loads(b.decode("utf-8"))
        if isinstance(j, dict) and "parts" in j:
            return "manifest", j.get("id"), None
    except Exception:
        pass
    return "unbekannt", None, None


def archiv(quelle, grund, text):
    z = os.path.join(ARCH, HEUTE, grund)
    os.makedirs(z, exist_ok=True)
    ziel = os.path.join(z, os.path.basename(quelle))
    if os.path.exists(ziel):
        ziel = os.path.join(z, "%s_%s" % (sha(quelle)[:6], os.path.basename(quelle)))
    shutil.move(quelle, ziel)
    inh = os.path.join(z, "INHALT.md")
    with open(inh, "a", encoding="utf-8", newline="\r\n") as f:
        f.write("- %s: %s\r\n" % (os.path.basename(ziel), text))


def naechste_version(i):
    v = [int(re.sub(r"\D", "", os.path.basename(x))) for x in glob.glob(os.path.join(D["fassungen"], i, "v*"))]
    return (max(v) + 1) if v else 1


def schon_da(i, h):
    for x in glob.glob(os.path.join(D["fassungen"], i, "v*", "*")):
        if os.path.isfile(x) and sha(x) == h:
            return x
    return None


def fix_zeilen(r):
    z = []
    for n in r["generisch"]:
        z.append('Rename "%s" to "%s", change nothing else.' % (n, GLOW_PLAN.get(n, "<meaningful_snake_case_name>")))
    for c in r["clips_fehlen"]:
        z.append('Add the missing clip "%s" (played once, not looped), change nothing else.' % c)
    for n in r["glow_falsch"]:
        z.append('Part "%s" is flagged glow but its colour is not one of the allowed glow colours; set glow false or use an allowed hex, change nothing else.' % n)
    if r.get("abw_prozent") and max(abs(x) for x in r["abw_prozent"]) > 2.0:
        z.append("Scale the whole model so the bounding box is %s (W x H x D) within 2 percent, change nothing else." % r["ziel"])
    if abs(r["boden"]) >= 0.01:
        z.append("Move the model so its lowest point is exactly at Y = 0, change nothing else.")
    if r["front"] != "-Z":
        z.append('Set root extras front to "-Z" and make the model face -Z, change nothing else.')
    if r["dreiecke"] > r["budget"]:
        z.append("Reduce the triangle total from %d to at most %d by simplifying the least visible parts, change nothing else." % (r["dreiecke"], r["budget"]))
    if r["extras_ok"] != r["teile"]:
        z.append("Every mesh node needs extras {part, colour, glow}; add them where missing, change nothing else.")
    if r["color0"] != r["teile"]:
        z.append("Every mesh needs vertex colours (COLOR_0) and white baseColorFactor, change nothing else.")
    if not r["laenge_ok"]:
        z.append("The GLB file is cut off; export it again and download the complete file.")
    return z


def bericht(i, v, r, art_html):
    os.makedirs(D["bericht"], exist_ok=True)
    p = os.path.join(D["bericht"], i + ".md")
    L = ["# Pruefbericht %s (Fassung v%d, %s)\r\n" % (i, v, HEUTE),
         "Automatischer Teil (`annehmen.py`, Stufe C). Urteil mit Auge (Stufe D) und Studio (Stufe B) folgt unten, wenn gemacht.\r\n",
         "| Messung | Wert |", "|---|---|",
         "| Dreiecke | %d von %d |" % (r["dreiecke"], r["budget"]), "| Teile | %d |" % r["teile"],
         "| Namen eindeutig | %s |" % r["namen_eindeutig"], "| generische Namen | %s |" % (r["generisch"] or "keine"),
         "| Clips | %d, fehlen %s |" % (r["clips"], r["clips_fehlen"] or "keine"),
         "| extras | %d von %d |" % (r["extras_ok"], r["teile"]), "| Glow-Teile | %d (falsche Hex: %s) |" % (r["glow"], r["glow_falsch"] or "keine"),
         "| COLOR_0 | %d von %d |" % (r["color0"], r["teile"]), "| Blick | %s |" % r["front"],
         "| Box gegen Ziel | %s gegen %s, Abweichung Prozent %s |" % (r["box"], r.get("ziel"), r.get("abw_prozent")),
         "| tiefster Punkt Y | %s |" % r["boden"], "| Dateilaenge | %s |" % ("stimmt" if r["laenge_ok"] else "FALSCH"),
         "| HTML-Seite mitgeliefert | %s |" % ("ja" if art_html else "nein"),
         "| **Urteil Skript** | **%s** |" % ("ALLES GRUEN" if r["gruen"] else "ROT"), ""]
    fz = fix_zeilen(r)
    if fz:
        L += ["## Fix-Nachrichten (je eine in Claude Design in DEMSELBEN Chat senden)", ""] + ["%d. `%s`" % (n + 1, x) for n, x in enumerate(fz)] + [""]
    old = lesen(p).split("## Urteil mit Auge")[1] if os.path.exists(p) and "## Urteil mit Auge" in lesen(p) else None
    L += ["## Urteil mit Auge"] + ([old.rstrip()] if old else ["noch nicht gemacht (Teil 2)."])
    open(p, "w", encoding="utf-8", newline="\r\n").write("\r\n".join(L) + "\r\n")


def annehmen_gruppe(i, dateien, pk, bestand=False):
    """dateien: liste (art, pfad). Legt Version an, kopiert, misst."""
    glbs = [(a, p) for a, p in dateien if a == "glb"]
    if not glbs:
        vs = sorted(glob.glob(os.path.join(D["fassungen"], i, "v*")), key=lambda x: int(re.sub(r"\D", "", os.path.basename(x))))
        if not vs:
            return "FEHLER %s: nur Zusatzdateien, aber noch keine Fassung; Dateien bleiben im Eingang" % i
        vd, vn, erg = vs[-1], int(re.sub(r"\D", "", os.path.basename(vs[-1]))), []
        for art, pp in dateien:
            zn = {"html": i + ".html", "manifest": i + "_manifest.json", "glb_spiel": i + "_spielnamen.glb"}.get(art)
            if zn and not os.path.exists(os.path.join(vd, zn)):
                shutil.copy2(pp, os.path.join(vd, zn)); erg.append(zn)
                if art == "html":
                    shutil.copy2(pp, os.path.join(D["seiten"], "%s_v%d.html" % (i, vn)))
        return "%s: Zusatzdateien an v%d gehaengt: %s" % (i, vn, erg or "nichts")
    glb = glbs[0][1]
    h = sha(glb)
    da = schon_da(i, h)
    if da:
        vd = os.path.dirname(da)
        vn = int(re.sub(r"\D", "", os.path.basename(vd)))
        ergaenzt = []
        for art, ext, zielname in (("glb_spiel", None, i + "_spielnamen.glb"), ("manifest", None, i + "_manifest.json"), ("html", None, i + ".html")):
            q = [pp for aa, pp in dateien if aa == art]
            if q and not os.path.exists(os.path.join(vd, zielname)):
                shutil.copy2(q[0], os.path.join(vd, zielname))
                ergaenzt.append(zielname)
                if art == "html":
                    os.makedirs(D["seiten"], exist_ok=True)
                    shutil.copy2(q[0], os.path.join(D["seiten"], "%s_v%d.html" % (i, vn)))
                if art in ("glb_spiel", "manifest") and not os.path.exists(os.path.join(D["ausgabe"], zielname)):
                    shutil.copy2(q[0], os.path.join(D["ausgabe"], zielname))
        return "%s: GLB ist Dublette von v%d (nichts ueberschrieben); ergaenzt: %s" % (i, vn, ergaenzt or "nichts")
    v = naechste_version(i)
    fd = os.path.join(D["fassungen"], i, "v%d" % v)
    os.makedirs(fd, exist_ok=True)
    spiel = [p for a, p in dateien if a == "glb_spiel"]
    man = [p for a, p in dateien if a == "manifest"]
    html = [p for a, p in dateien if a == "html"]
    shutil.copy2(glb, os.path.join(fd, i + ".glb"))
    if spiel:
        shutil.copy2(spiel[0], os.path.join(fd, i + "_spielnamen.glb"))
    if man:
        shutil.copy2(man[0], os.path.join(fd, i + "_manifest.json"))
    if html:
        os.makedirs(D["seiten"], exist_ok=True)
        shutil.copy2(html[0], os.path.join(D["seiten"], "%s_v%d.html" % (i, v)))
        shutil.copy2(html[0], os.path.join(fd, i + ".html"))
    r = LM.messen(glb, pk["typ"], pk["ziel"])
    lauf = {"id": i, "version": v, "datum": HEUTE, "prompt_version": "unbekannt", "modell_in_claude_design": "unbekannt",
            "limit_vorher_nachher": "nicht geliefert", "hash_glb": h, "messung": r, "urteil_skript": "gruen" if r["gruen"] else "rot", "urteil_auge": "offen"}
    json.dump(lauf, open(os.path.join(fd, "lauf.json"), "w", encoding="utf-8"), indent=1)
    os.makedirs(D["ausgabe"], exist_ok=True)
    ziel_glb = os.path.join(D["ausgabe"], i + ".glb")
    ueber = (not os.path.exists(ziel_glb)) or (r["gruen"] and sha(ziel_glb) != h)
    if bestand and os.path.exists(ziel_glb):
        ueber = False
    if ueber:
        shutil.copy2(glb, ziel_glb)
        if man:
            shutil.copy2(man[0], os.path.join(D["ausgabe"], i + "_manifest.json"))
        if spiel:
            shutil.copy2(spiel[0], os.path.join(D["ausgabe"], i + "_spielnamen.glb"))
    bericht(i, v, r, bool(html))
    return "%s v%d: %s, Hauptfassung %s" % (i, v, "ALLES GRUEN" if r["gruen"] else "ROT (Fix-Nachrichten im Bericht)", "aktualisiert" if ueber else "unveraendert")


def index_schreiben(P):
    zeilen = ["# INDEX der Claude-Design-Modelle (erzeugt von annehmen.py, %s)\r\n" % HEUTE,
              "Stand je Modell: offen, geliefert (GLB da), geprueft (Skript gruen), in Studio, im Spiel gesehen, freigegeben. Die letzten drei Stufen traegt Claude per Hand ein (Spalte Stufe B); das Skript kennt nur Dateien.\r\n",
              "| Id | Typ | Zone | Stand | Dreiecke | Teile | Clips | Version | Datum | Beweisstufe | Hinweis |", "|---|---|---|---|---|---|---|---|---|---|---|"]
    hand = {}
    hp = os.path.join(CD, "INDEX_handeintrag.json")
    if os.path.exists(hp):
        hand = json.load(open(hp, encoding="utf-8"))
    for i, pk in P.items():
        vs = sorted(glob.glob(os.path.join(D["fassungen"], i, "v*")), key=lambda x: int(re.sub(r"\D", "", os.path.basename(x))))
        if not vs:
            zeilen.append("| %s | %s | %s | offen | | | | | | | |" % (i, pk["typ"], pk["zone"]))
            continue
        l = json.load(open(os.path.join(vs[-1], "lauf.json"), encoding="utf-8"))
        m = l["messung"]
        st = hand.get(i, {}).get("stand") or ("geprueft" if m["gruen"] else "geliefert")
        stufe = hand.get(i, {}).get("stufe") or "C"
        zeilen.append("| %s | %s | %s | %s | %d | %d | %d | v%d | %s | %s | %s |" % (i, pk["typ"], pk["zone"], st, m["dreiecke"], m["teile"], m["clips"], l["version"], l["datum"], stufe, "; ".join(hand.get(i, {}).get("hinweis", [])) or ("rot: %s" % (m["generisch"] or "siehe Bericht") if not m["gruen"] else "")))
    open(os.path.join(CD, "INDEX.md"), "w", encoding="utf-8", newline="\r\n").write("\r\n".join(zeilen) + "\r\n")


def main():
    a = sys.argv[1:]
    P = pakete()
    ids = list(P)
    for d in D.values():
        os.makedirs(d, exist_ok=True)
    if "--roblox" in a:  # weisse Vertexfarben fuer Roblox: ausgabe\<Id>_roblox.glb aus <Id>_spielnamen.glb
        import importlib.util
        sp = importlib.util.spec_from_file_location("gvw", os.path.join(os.path.dirname(os.path.abspath(__file__)), "glb_vertexfarben_weiss.py"))
        gv = importlib.util.module_from_spec(sp); sp.loader.exec_module(gv)
        i = a[a.index("--roblox") + 1]
        q = os.path.join(D["ausgabe"], i + "_spielnamen.glb")
        z = os.path.join(D["ausgabe"], i + "_roblox.glb")
        if not os.path.exists(q):
            print("keine Spielnamen-GLB fuer", i); return
        if os.path.exists(z):
            print("existiert schon, nicht ueberschrieben:", z); return
        print("Roblox-Fassung:", gv.weiss(q, z), z); return
    if "--neu" in a:  # Randidee 79: alle neuesten Fassungen neu messen, Ampel
        for i, pk in P.items():
            vs = sorted(glob.glob(os.path.join(D["fassungen"], i, "v*")), key=lambda x: int(re.sub(r"\D", "", os.path.basename(x))))
            if vs:
                r = LM.messen(os.path.join(vs[-1], i + ".glb"), pk["typ"], pk["ziel"])
                print("%-14s %s  v%s  Dreiecke %d  generisch %d  Clips fehlen %d" % (i, "GRUEN" if r["gruen"] else "ROT  ", os.path.basename(vs[-1])[1:], r["dreiecke"], len(r["generisch"]), len(r["clips_fehlen"])))
        return
    if "--zurueck" in a:  # Randidee 84: Hauptfassung in ausgabe\ auf die Vorversion setzen (aktuelle bleibt in fassungen)
        i = a[a.index("--zurueck") + 1]
        vs = sorted(glob.glob(os.path.join(D["fassungen"], i, "v*")), key=lambda x: int(re.sub(r"\D", "", os.path.basename(x))))
        if len(vs) < 2:
            print("keine Vorversion fuer", i); return
        for f in glob.glob(os.path.join(vs[-2], "*")):
            n = os.path.basename(f)
            if n.endswith((".glb", ".json")) and n != "lauf.json":
                shutil.copy2(f, os.path.join(D["ausgabe"], n))
        print("ausgabe\\%s steht jetzt auf %s (neuere Fassung bleibt in fassungen)" % (i, os.path.basename(vs[-2]))); return
    if "--index" in a:
        index_schreiben(P); print("INDEX.md geschrieben"); return
    if "--suche" in a or "--kopiere" in a:
        ordner = a[a.index("--suche") + 1] if "--suche" in a else a[a.index("--kopiere") + 1]
        for p in sorted(glob.glob(os.path.join(ordner, "*"))):
            if os.path.isfile(p) and p.lower().endswith((".glb", ".html", ".json")):
                art, i, f = erkennen(p, ids)
                if i in P:
                    print("%s | %s | Id %s | %d Bytes | %s" % (art, p, i, os.path.getsize(p), f or "ok"))
                    if "--kopiere" in a:
                        shutil.copy2(p, os.path.join(D["eingang"], os.path.basename(p)))
        return
    gruppen = {}
    if "--bestand" in a:
        for p in glob.glob(os.path.join(D["ausgabe"], "*")):
            art, i, f = erkennen(p, ids)
            if i in P:
                gruppen.setdefault(i, []).append((art, p))
    else:
        for p in sorted(glob.glob(os.path.join(D["eingang"], "*"))):
            if not os.path.isfile(p):
                continue
            art, i, f = erkennen(p, ids)
            if i not in P:
                archiv(p, "unbekannte_id", "Id %s nicht in EnemyConfig/BossConfig/PetConfig/Titan-Paketen (%s)" % (i, art)); print("QUARANTAENE:", os.path.basename(p)); continue
            if f and art.startswith("glb"):
                archiv(p, "beschaedigt", "%s: %s" % (i, f)); print("BESCHAEDIGT, nicht angenommen:", os.path.basename(p), "-", f); continue
            gruppen.setdefault(i, []).append((art, p))
    for i, dl in gruppen.items():
        glbs = [x for x in dl if x[0] == "glb"]
        rest = [x for x in dl if x[0] != "glb"]
        pakete_liste = [([g] + (rest if k == 0 else [])) for k, g in enumerate(glbs)] or [rest]
        for teil in pakete_liste:
            msg = annehmen_gruppe(i, teil, P[i], bestand="--bestand" in a)
            print(msg)
            if "--bestand" not in a and not msg.startswith("FEHLER"):
                for _, p in teil:
                    archiv(p, "eingang_angenommen", "angenommen als %s (Kopie liegt in fassungen)" % i)
    index_schreiben(P)
    print("INDEX.md geschrieben")


if __name__ == "__main__":
    main()
