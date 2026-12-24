#!/usr/bin/env python3
"""Stapel-Werkzeug fuer Claude-Design-Modelle (5 bis 10 Modelle in einem Rutsch), mit Trockenlauf.

Aufruf (alle Pfade relativ zum Repo):
  python3 -X utf8 tools/referenzen/stapel.py --ids LavaSlug,SnowGolem            Trockenlauf (Standard, aendert nichts)
  python3 -X utf8 tools/referenzen/stapel.py --gruene                            alle Modelle mit gruener Messung
  ... --vorbereiten    erzeugt fehlende ausgabe\\<Id>_roblox.glb (weisse Vertexfarben); nie ueberschreiben
  ... --kopieren       kopiert <Id>_roblox.glb nach assets\\blender\\exports\\claude_design (nur nach Ja des Users!)
  ... --rig            schreibt src/shared/config/EnemyClips/<Id>.luau (Abspiel-Daten, nur gruene Modelle)
  ... --luau <Datei>   schreibt das Studio-Skript (bb_stapel.luau mit eurer Liste) zum Ausfuehren per execute_luau

Der Trockenlauf druckt je Modell: Messung gruen?, weisse Fassung da?, Kopie da?, Ziel, und am Ende den Satz,
den der User fuer den Upload schreiben muss. Hochladen selbst macht Claude ueber Open Cloud, nie dieses Skript.
Es werden keine Schluessel gelesen und nichts hochgeladen.
"""
import glob
import importlib.util
import os
import re
import shutil
import sys

HIER = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HIER))


def laden(name):
    sp = importlib.util.spec_from_file_location(name, os.path.join(HIER, name + ".py"))
    m = importlib.util.module_from_spec(sp)
    sp.loader.exec_module(m)
    return m


A = laden("annehmen")
LM = laden("lauf_messen")
GV = laden("glb_vertexfarben_weiss")
EXPORT = os.path.join(ROOT, "assets", "blender", "exports", "claude_design")


def kandidaten():
    res = []
    for p in sorted(glob.glob(os.path.join(A.D["ausgabe"], "*_spielnamen.glb"))):
        res.append(os.path.basename(p)[: -len("_spielnamen.glb")])
    return res


def zeile(i, P):
    pk = P.get(i)
    if not pk or not pk["ziel"]:
        return None
    q = os.path.join(A.D["ausgabe"], i + "_spielnamen.glb")
    if not os.path.exists(q):
        return None
    w = os.path.join(A.D["ausgabe"], i + "_roblox.glb")
    k = os.path.join(EXPORT, i + "_roblox.glb")
    r = LM.messen(q, pk["typ"], pk["ziel"])
    return {"id": i, "ziel": pk["ziel"], "gruen": r["gruen"], "generisch": len(r["generisch"]),
            "weiss": os.path.exists(w), "kopie": os.path.exists(k), "q": q, "w": w, "k": k, "typ": pk["typ"]}


def main():
    a = sys.argv[1:]
    P = A.pakete()
    if "--gruene" in a:
        ids = [i for i in kandidaten() if (zeile(i, P) or {}).get("gruen")]
    elif "--ids" in a:
        ids = [x for x in a[a.index("--ids") + 1].split(",") if x]
    else:
        raise SystemExit(__doc__)
    if len(ids) > 10:
        raise SystemExit("Stapel hoechstens 10 Modelle, bekommen: %d" % len(ids))
    zs = []
    for i in ids:
        z = zeile(i, P)
        if z is None:
            print("UEBERSPRUNGEN (kein Paket, kein Ziel oder keine Spielnamen-GLB):", i)
            continue
        zs.append(z)
    print("%-14s %-7s %-7s %-6s %-6s %s" % ("Id", "Typ", "gruen", "weiss", "Kopie", "Ziel B x H x T"))
    for z in zs:
        print("%-14s %-7s %-7s %-6s %-6s %s%s" % (z["id"], z["typ"], "ja" if z["gruen"] else "NEIN", "ja" if z["weiss"] else "nein", "ja" if z["kopie"] else "nein", z["ziel"], "" if z["gruen"] else "  (generische Namen: %d)" % z["generisch"]))
    rot = [z["id"] for z in zs if not z["gruen"]]
    if "--vorbereiten" in a:
        for z in zs:
            if z["weiss"]:
                continue
            GV.weiss(z["q"], z["w"])
            z["weiss"] = True
            print("weisse Fassung erzeugt:", z["w"])
    if "--kopieren" in a:
        os.makedirs(EXPORT, exist_ok=True)
        for z in zs:
            if z["weiss"] and not z["kopie"]:
                shutil.copy2(z["w"], z["k"])
                z["kopie"] = True
                print("kopiert:", z["k"])
    if "--rig" in a:
        CL = laden("glb_clips")
        for z in zs:
            if z["gruen"] and z["weiss"]:
                ziel = os.path.join(ROOT, "src", "shared", "config", "EnemyClips", z["id"] + ".luau")
                n, b = CL.rigluau(z["w"], ziel)
                print("Rig geschrieben (%d Teile, %d Zeichen): %s" % (n, b, ziel))
    if "--luau" in a:
        ziel = a[a.index("--luau") + 1]
        t = open(os.path.join(HIER, "bb_stapel.luau"), encoding="utf-8").read()
        liste = "\n".join('\t{ id = "%s", target = Vector3.new(%s, %s, %s) },' % (z["id"], *z["ziel"]) for z in zs if z["gruen"])
        neu = re.sub(r"(-- STAPEL-ANFANG\n).*?(-- STAPEL-ENDE)", lambda m: m.group(1) + "local STAPEL: { { id: string, target: Vector3 } } = {\n" + liste + "\n}\n" + m.group(2), t, flags=re.S)
        open(ziel, "w", encoding="utf-8", newline="\n").write(neu)
        print("Studio-Skript geschrieben:", ziel)
    bereit = [z for z in zs if z["gruen"]]
    print()
    if rot:
        print("NICHT im Stapel (Messung rot, erst Korrektur): " + ", ".join(rot))
    if bereit:
        print("Satz fuer den User (Upload gilt nur fuer die genannten Dateien):")
        print("  Upload jetzt " + ", ".join(z["id"] + "_roblox.glb" for z in bereit))
        print("Dann: je Datei POST /assets/v1/assets (Open Cloud), Operation abfragen, insert_asset als <Id>_import, bb_stapel.luau ausfuehren, Fotos.")
    if not any(x in a for x in ("--vorbereiten", "--kopieren", "--luau", "--rig")):
        print("(Trockenlauf: nichts veraendert)")


if __name__ == "__main__":
    main()
