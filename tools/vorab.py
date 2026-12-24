#!/usr/bin/env python3
"""Vorab-Pruefung auf Dateiebene (Sekunden statt Gate): die billigen Gesetze aus CLAUDE.md.

Aufruf:
  python3 -X utf8 tools/vorab.py              alle .luau unter src/ (und tests/)
  python3 -X utf8 tools/vorab.py --geaendert  nur Dateien, die git als geaendert oder neu meldet
Ausgabe: je Verstoss eine Zeile "GESETZ  Datei:Zeile  Text", am Ende eine Summe. Exit 1 bei Verstoss.
Ersetzt NICHT das Release-Gate (selene, stylua, Lune-Tests), faengt aber die haeufigsten Fehler sofort.
Geprueft: 1 --!strict in Zeile 1 (src), 2 rbxassetid nur in den zwei Whitelist-Dateien (src),
3 Trove-Importpfad, 4 string.format mit einzelnem Prozentzeichen (Naeherung), 5 Glyphen/Emojis im Quelltext,
6 SCHEMA_VERSION == 6, 7 && oder || in .ps1-Dateien unter tools/, 8 Test-Gegner per require (Hinweis), 9 bekannte fremde Figuren-/Spielnamen in src (Kopierschutz-Naeherung, Randidee 120).
"""
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
WHITE = ("src/shared/config/AsphaltPbrAssets.luau", "src/shared/config/AsphaltAudioAssets.luau")
GLYPH = re.compile("[\u2190-\u21ff\u2300-\u23ff\u25a0-\u27bf\u2900-\u297f\u2b00-\u2bff\U0001f000-\U0001faff\ufe0f\u25af]")
FREMD = re.compile(r"\b(pok[eé]mon|pikachu|mario|luigi|zelda|minecraft|creeper|fortnite|sonic|disney|marvel|naruto|transformers|optimus|godzilla|star wars|yoda|lego|among us|roblox\s*adopt|adopt me|brookhaven|jailbreak|blox fruits)\b", re.I)
FMT = re.compile(r"string\.format\(\s*(\"(?:[^\"\\\\]|\\\\.)*\"|'(?:[^'\\\\]|\\\\.)*')")


def dateien(nur_geaendert):
    if nur_geaendert:
        out = subprocess.run(["git", "status", "--porcelain"], cwd=ROOT, capture_output=True, text=True, encoding="utf-8").stdout
        res = []
        for z in out.splitlines():
            p = z[3:].strip().strip('"').replace("\\", "/")
            if " -> " in p:
                p = p.split(" -> ")[1]
            full = os.path.join(ROOT, p)
            if os.path.isdir(full):
                for dp, _, fs in os.walk(full):
                    res += [os.path.relpath(os.path.join(dp, f), ROOT).replace("\\", "/") for f in fs]
            elif os.path.exists(full):
                res.append(p)
        return sorted(set(res))
    res = []
    for sub in ("src", "tests", "tools"):
        for dp, dn, fs in os.walk(os.path.join(ROOT, sub)):
            dn[:] = [d for d in dn if d not in ("node_modules", ".git", "Packages")]
            res += [os.path.relpath(os.path.join(dp, f), ROOT).replace("\\", "/") for f in fs if f.endswith((".luau", ".ps1"))]
    return sorted(res)


def pruefe(rel):
    v = []
    full = os.path.join(ROOT, rel)
    try:
        text = open(full, encoding="utf-8").read()
    except (UnicodeDecodeError, OSError):
        return v
    zeilen = text.splitlines()
    if rel.endswith(".luau"):
        if rel.startswith("src/") and (not zeilen or zeilen[0].strip() != "--!strict"):
            v.append(("1-STRICT", rel, 1, "Zeile 1 ist nicht --!strict"))
        if rel.startswith("src/") and rel not in WHITE:
            for i, z in enumerate(zeilen, 1):
                if "rbxassetid://" in z:
                    v.append(("2-RBXASSETID", rel, i, z.strip()[:90]))
        for i, z in enumerate(zeilen, 1):
            if rel.startswith("src/") and re.search(r"Packages\.Trove|Packages:WaitForChild\(\"Trove\"\)", z) and not z.strip().startswith("--"):
                v.append(("3-TROVE", rel, i, z.strip()[:90]))
            if rel.startswith("src/") and GLYPH.search(z):
                v.append(("5-GLYPHE", rel, i, z.strip()[:90]))
            if rel.startswith("src/") and "SCHEMA_VERSION" in z and rel.endswith("DataService.luau") and re.search(r"SCHEMA_VERSION\s*=\s*\d+", z):
                if not re.search(r"SCHEMA_VERSION\s*=\s*6\b", z):
                    v.append(("6-SCHEMA", rel, i, z.strip()[:90]))
        if rel.startswith("src/"):
            for i, z in enumerate(zeilen, 1):
                m = FREMD.search(z)
                if m and "Roblox" not in m.group(0):
                    v.append(("9-FREMDNAME", rel, i, z.strip()[:90]))
        for m in FMT.finditer(text):
            f = m.group(1)[1:-1]
            verdacht = re.search(r"(?<!%)(?:%%)*% [A-Za-z0-9]", f) is not None  # '50% und' liest Lua als Format '% u'
            rest = re.sub(r"%%|%[-+ #0]*\d*(?:\.\d+)?[sdfxXcioqeEgGaAu]", "", f)
            if "%" in rest or verdacht:
                zeile = text.count("\n", 0, m.start()) + 1
                v.append(("4-FORMAT", rel, zeile, f[:90]))
        if "require(" in text and "EnemyService" in text and "spawnTest" in text and rel.startswith("tests/"):
            v.append(("8-HINWEIS", rel, 1, "Test-Gegner per require erzeugt: zweiter ZoneEnemies-Ordner moeglich"))
    if rel.startswith("tools/") and rel.endswith(".ps1"):
        for i, z in enumerate(zeilen, 1):
            s = z.split("#")[0]
            if re.search(r"(?<![&\"'])&&(?![&])|\|\|", s) and "'" not in s and '"' not in s:
                v.append(("7-POWERSHELL", rel, i, z.strip()[:90]))
    return v


def main():
    nur = "--geaendert" in sys.argv
    fl = dateien(nur)
    alle = []
    for f in fl:
        alle += pruefe(f)
    for g, f, i, t in alle:
        print("%-13s %s:%d  %s" % (g, f, i, t))
    print("Vorab: %d Dateien geprueft, %d Verstoesse%s" % (len(fl), len([a for a in alle if a[0] != "8-HINWEIS"]), " (nur geaenderte)" if nur else ""))
    sys.exit(1 if [a for a in alle if a[0] != "8-HINWEIS"] else 0)


if __name__ == "__main__":
    main()
