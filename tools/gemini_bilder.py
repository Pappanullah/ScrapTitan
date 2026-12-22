#!/usr/bin/env python3
"""Erzeugt die Musterspiel-Bilder automatisch mit der Gemini-Bild-API.

Liest alle Pakete aus docs/ui-neubau/GEMINI/MUSTERSPIEL_ETAPPE_*.md,
setzt Konsistenz-Anker davor und Negativliste dahinter, ruft Gemini auf und
speichert jedes Bild unter dem Dateinamen des Pakets.

Der Schluessel kommt NUR aus der Umgebungsvariable GEMINI_API_KEY und wird nie
ausgegeben oder gespeichert.

Aufruf:
  python3 -X utf8 tools/gemini_bilder.py --liste          (zeigt alle Pakete, kein Aufruf)
  python3 -X utf8 tools/gemini_bilder.py --test           (nur Paket 001)
  python3 -X utf8 tools/gemini_bilder.py                  (alle, ueberspringt fertige)
  python3 -X utf8 tools/gemini_bilder.py --von 18 --bis 27
  python3 -X utf8 tools/gemini_bilder.py --nummern 28,18,19
  python3 -X utf8 tools/gemini_bilder.py --modelle        (zeigt Bildmodelle deines Kontos)
  python3 -X utf8 tools/gemini_bilder.py --textdateien    (schreibt fertige Kopier-Textdateien, kein Schluessel noetig)
"""
import argparse
import base64
import glob
import json
import os
import re
import sys
import time
import urllib.error
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
QUELLE = os.path.join(ROOT, "docs", "ui-neubau", "GEMINI")
ZIEL = os.path.join(ROOT, "docs", "ui-neubau", "04_ergebnisse", "roh", "musterspiel")
BASIS = "https://generativelanguage.googleapis.com/v1beta"
STANDARD_MODELL = "gemini-2.5-flash-image"
ERLAUBT = ["1:1", "2:3", "3:2", "3:4", "4:3", "4:5", "5:4", "9:16", "16:9", "21:9"]


def codebloecke(text):
    return re.findall(r"```\r?\n(.*?)```", text, re.S)


def lade_pakete():
    anker = ""
    negativ = ""
    pakete = []
    for pfad in sorted(glob.glob(os.path.join(QUELLE, "MUSTERSPIEL_ETAPPE_*.md"))):
        text = open(pfad, encoding="utf-8").read()
        if not anker:
            m = re.search(r"## 1\. KONSISTENZ-ANKER.*?```\r?\n(.*?)```", text, re.S)
            if m:
                anker = m.group(1).strip()
            n = re.search(r"## 2\. N1.*?```\r?\n(.*?)```", text, re.S)
            if n:
                negativ = n.group(1).strip()
        teile = re.split(r"^## (\d{3}) (.+)$", text, flags=re.M)
        for i in range(1, len(teile), 3):
            nummer, titel, rumpf = int(teile[i]), teile[i + 1].strip(), teile[i + 2]
            d = re.search(r"\*\*Datei(?:name)?:\*\*\s*`([^`]+)`", rumpf)
            p = re.search(r"\*\*Prompt:\*\*\s*\r?\n```\r?\n(.*?)```", rumpf, re.S)
            if not d or not p:
                continue
            zus = re.search(r"\*\*Zusatz-Negativ:\*\*\s*(.+)", rumpf)
            pakete.append(
                {
                    "nr": nummer,
                    "titel": titel,
                    "datei": d.group(1).strip(),
                    "prompt": p.group(1).strip(),
                    "zusatz": zus.group(1).strip() if zus else "",
                }
            )
    return anker, negativ, pakete


def seitenverhaeltnis(prompt):
    for m in re.finditer(r"(\d+(?:\.\d+)?):(\d+)", prompt[:400]):
        wert = f"{m.group(1)}:{m.group(2)}"
        if wert in ERLAUBT:
            return wert
        if m.group(1) in ("19.5", "21", "32") and m.group(2) in ("9",):
            return "21:9"
    return "16:9"


def anfrage(url, koerper, schluessel):
    daten = json.dumps(koerper).encode("utf-8") if koerper is not None else None
    req = urllib.request.Request(url, data=daten, method="POST" if daten else "GET")
    req.add_header("x-goog-api-key", schluessel)
    if daten:
        req.add_header("Content-Type", "application/json")
    with urllib.request.urlopen(req, timeout=180) as antwort:
        return json.loads(antwort.read().decode("utf-8"))


def bild_erzeugen(modell, text, verhaeltnis, schluessel):
    koerper = {
        "contents": [{"parts": [{"text": text}]}],
        "generationConfig": {
            "responseModalities": ["IMAGE"],
            "imageConfig": {"aspectRatio": verhaeltnis},
        },
    }
    antwort = anfrage(f"{BASIS}/models/{modell}:generateContent", koerper, schluessel)
    for kandidat in antwort.get("candidates", []):
        for teil in kandidat.get("content", {}).get("parts", []):
            roh = teil.get("inlineData") or teil.get("inline_data")
            if roh:
                return base64.b64decode(roh["data"])
    grund = json.dumps(antwort.get("promptFeedback", antwort), ensure_ascii=False)[:300]
    raise RuntimeError("Kein Bild erhalten: " + grund)


WICHTIG = [28, 18, 19, 20, 21, 23, 24, 26, 27, 25, 14, 15, 16, 17, 1, 2, 4, 6, 8, 30]


def schreibe_textdateien(anker, negativ, pakete):
    ordner = os.path.join(QUELLE, "zum_kopieren")
    os.makedirs(ordner, exist_ok=True)
    for alt in glob.glob(os.path.join(ordner, "*.txt")):
        os.remove(alt)
    zeilen = []
    for p in sorted(pakete, key=lambda q: (q["nr"] not in WICHTIG, WICHTIG.index(q["nr"]) if q["nr"] in WICHTIG else q["nr"])):
        stufe = "A" if p["nr"] in WICHTIG else "B"
        rang = f"{WICHTIG.index(p['nr']) + 1:02d}" if p["nr"] in WICHTIG else f"{p['nr']:03d}"
        name = f"{stufe}{rang}_Paket{p['nr']:03d}_speichern_als_{p['datei'].replace('.png', '')}.txt"
        text = (
            "Create ONE finished image. Follow this style guide exactly.\n\n" + anker
            + "\n\nIMAGE TO CREATE:\n" + p["prompt"] + "\n\n" + negativ
            + (" Also avoid: " + p["zusatz"] if p["zusatz"] else "") + "\n"
        )
        with open(os.path.join(ordner, name), "w", encoding="utf-8", newline="\r\n") as f:
            f.write(text)
        zeilen.append(f"[ ] {name}   ->   Bild speichern als  {p['datei']}")
    start = (
        "START HIER (so einfach wie moeglich)\r\n"
        "====================================\r\n\r\n"
        "1. Oeffne im Browser  gemini.google.com  (Du bist mit Deinem Google-Konto angemeldet).\r\n"
        "2. Klicke links oben auf 'Neuer Chat'. Waehle bei der Eingabe 'Bild erstellen' (oder 'Create image'),\r\n"
        "   falls es angeboten wird. Nimm das beste Modell (Nano Banana Pro, wenn da).\r\n"
        "3. Oeffne die Datei mit A01 am Anfang (Doppelklick, geht mit Editor).\r\n"
        "4. Tastatur: Strg+A (alles markieren), dann Strg+C (kopieren).\r\n"
        "5. Gehe zu Gemini, klicke in das Eingabefeld, Strg+V (einfuegen), ENTER.\r\n"
        "6. Warte, bis das Bild da ist. Rechtsklick auf das Bild > 'Bild speichern unter'.\r\n"
        "7. Speichere es in den Ordner  docs\\ui-neubau\\04_ergebnisse\\roh\\musterspiel\r\n"
        "   und gib ihm GENAU den Namen, der hinter 'speichern_als_' im Dateinamen steht (mit .png am Ende).\r\n"
        "8. Wiederhole mit A02, A03 ... Mache bei JEDEM Bild einen NEUEN Chat (Neuer Chat), sonst vermischt Gemini die Bilder.\r\n"
        "9. Wenn Du keine Lust mehr hast: Schreib mir 'Bilder sind fertig'. Es muessen NICHT alle sein.\r\n"
        "   A-Dateien zuerst (die 20 wichtigsten), B-Dateien nur wenn Du Zeit hast.\r\n\r\n"
        "Wenn das Bild schlecht ist: im selben Chat auf Deutsch sagen, was falsch ist (zum Beispiel\r\n"
        "'Der Text ist falsch geschrieben, bitte genau SCRAP TITAN') und neu erzeugen lassen. Nicht mehr als 2 Versuche.\r\n\r\n"
        "LISTE (hake selbst ab):\r\n" + "\r\n".join(zeilen) + "\r\n"
    )
    with open(os.path.join(ordner, "00_START_HIER.txt"), "w", encoding="utf-8", newline="") as f:
        f.write(start)
    print(f"{len(pakete)} Textdateien in {ordner}")
    return 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--liste", action="store_true")
    ap.add_argument("--test", action="store_true")
    ap.add_argument("--modelle", action="store_true")
    ap.add_argument("--textdateien", action="store_true")
    ap.add_argument("--von", type=int, default=0)
    ap.add_argument("--bis", type=int, default=9999)
    ap.add_argument("--nummern", default="")
    ap.add_argument("--modell", default=STANDARD_MODELL)
    ap.add_argument("--pause", type=float, default=8.0)
    ap.add_argument("--neu", action="store_true", help="vorhandene Bilder ueberschreiben")
    a = ap.parse_args()

    anker, negativ, pakete = lade_pakete()
    if a.nummern:
        wahl = {int(x) for x in a.nummern.split(",") if x.strip()}
        pakete = [p for p in pakete if p["nr"] in wahl]
        pakete.sort(key=lambda p: [int(x) for x in a.nummern.split(",") if x.strip()].index(p["nr"]))
    else:
        pakete = [p for p in pakete if a.von <= p["nr"] <= a.bis]
    if a.test:
        pakete = [p for p in pakete if p["nr"] == 1][:1]

    if a.textdateien:
        return schreibe_textdateien(anker, negativ, pakete)

    if a.liste:
        print(f"{len(pakete)} Pakete gefunden, Anker {len(anker.split())} Woerter.")
        for p in pakete:
            fertig = os.path.exists(os.path.join(ZIEL, p["datei"]))
            print(f"{p['nr']:03d}  {'FERTIG ' if fertig else 'offen  '} {p['datei']}  ({seitenverhaeltnis(p['prompt'])})")
        return 0

    schluessel = os.environ.get("GEMINI_API_KEY", "").strip()
    if not schluessel:
        print("FEHLER: GEMINI_API_KEY ist nicht gesetzt. Siehe docs/ui-neubau/GEMINI/ANLEITUNG_IDIOTENSICHER.md, Schritt 3.")
        return 2

    if a.modelle:
        antwort = anfrage(f"{BASIS}/models?pageSize=200", None, schluessel)
        for m in antwort.get("models", []):
            name = m.get("name", "").replace("models/", "")
            if "image" in name or "imagen" in name:
                print(name)
        return 0

    os.makedirs(ZIEL, exist_ok=True)
    gut, schlecht = 0, []
    for p in pakete:
        ziel = os.path.join(ZIEL, p["datei"])
        if os.path.exists(ziel) and not a.neu:
            print(f"{p['nr']:03d} schon da, uebersprungen")
            continue
        text = (
            "Create ONE finished image. Follow this style guide exactly.\n\n"
            + anker
            + "\n\nIMAGE TO CREATE:\n"
            + p["prompt"]
            + "\n\n"
            + negativ
            + (" Also avoid: " + p["zusatz"] if p["zusatz"] else "")
        )
        verh = seitenverhaeltnis(p["prompt"])
        for versuch in range(1, 4):
            try:
                png = bild_erzeugen(a.modell, text, verh, schluessel)
                with open(ziel, "wb") as f:
                    f.write(png)
                print(f"{p['nr']:03d} OK  {p['datei']}  ({len(png) // 1024} KB)")
                gut += 1
                break
            except urllib.error.HTTPError as e:
                fehler = e.read().decode("utf-8", "replace")[:200].replace(schluessel, "***")
                if e.code == 429 and versuch < 3:
                    print(f"{p['nr']:03d} Gemini will eine Pause (429), warte 60 Sekunden ...")
                    time.sleep(60)
                    continue
                print(f"{p['nr']:03d} FEHLER {e.code}: {fehler}")
                schlecht.append(p["nr"])
                if e.code in (400, 401, 403, 404):
                    break
                break
            except Exception as e:  # noqa: BLE001
                print(f"{p['nr']:03d} FEHLER: {str(e).replace(schluessel, '***')[:200]}")
                schlecht.append(p["nr"])
                break
        time.sleep(a.pause)
    print(f"\nFertig: {gut} neue Bilder, {len(schlecht)} Fehler {schlecht if schlecht else ''}")
    print("Bilder liegen in: " + ZIEL)
    return 0 if not schlecht else 1


if __name__ == "__main__":
    sys.exit(main())
