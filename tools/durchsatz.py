#!/usr/bin/env python3
"""Durchsatz aus Git-Log und Maengelliste (keine erfundenen Zahlen).

Aufruf: python3 -X utf8 tools/durchsatz.py [--ab 2026-12-12] [--tagesbericht]
Misst je Tag:
  aktive Stunden   = Summe der Abstaende zwischen aufeinanderfolgenden Commits, solange der Abstand <= 90 Minuten ist
  Commits, davon mit Aenderung unter src/ (Spiel) und nur docs/
  neue Maengel     = M-Nummern, die an diesem Tag zum ersten Mal in docs/qualitaet/maengelliste.md stehen
  erledigt mit B/A = davon Zeilen, die HEUTE Status behoben/erledigt/gemessen/bestanden tragen (nicht "teilweise",
                     nicht "ungeprueft") und deren Beleg Stufe A oder B nennt
Grenzen: Datum einer Nummer = Tag des ersten Auftretens; Stunden sind eine Naeherung (Pausen unter 90 Minuten zaehlen mit).
--tagesbericht schreibt docs/qualitaet/tagesbericht.md (Zahlen statt Prosa).
"""
import collections
import datetime
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def git(*a):
    return subprocess.run(["git", *a], cwd=ROOT, capture_output=True, text=True, encoding="utf-8").stdout


def ok(zeile):
    c = [x.strip() for x in zeile.split("|")]
    status = " ".join(c[5:7]).lower()
    fertig = re.search(r"\b(behoben|erledigt|gemessen|bestanden)\b", status) and not re.search(r"teilweise|ungepr", status)
    beleg = re.search(r"(^|\W)(A|B)(\W|$)", zeile.split("|", 1)[1][-160:].replace("Stufe ", "")) is not None
    return bool(fertig and beleg)


def messen(ab):
    zeiten = collections.defaultdict(list)
    for l in git("log", "--since=" + ab, "--format=%ad", "--date=format:%Y-%m-%d %H:%M").splitlines():
        if l.strip():
            zeiten[l.split()[0]].append(datetime.datetime.strptime(l, "%Y-%m-%d %H:%M"))
    stunden = {}
    for d, ts in zeiten.items():
        ts.sort()
        stunden[d] = sum((b - a).total_seconds() / 3600 for a, b in zip(ts, ts[1:]) if (b - a).total_seconds() <= 5400)
    commits = collections.defaultdict(lambda: [0, 0, 0])
    cur = None
    for l in git("log", "--since=" + ab, "--format=COMMITMARK%ad", "--date=short", "--name-only").splitlines():
        if l.startswith("COMMITMARK"):
            cur = l[10:]
            commits[cur][0] += 1
            commits[cur].append([])
        elif l.strip() and cur:
            commits[cur][-1].append(l.strip())
    tab = {}
    for d, v in commits.items():
        fl = v[3:]
        src = sum(1 for f in fl if any(x.startswith("src/") for x in f))
        doc = sum(1 for f in fl if f and all(x.startswith(("docs/", ".claude/")) for x in f))
        tab[d] = (v[0], src, doc)
    erst = {}
    d = None
    for l in git("log", "--reverse", "--format=COMMITMARK%ad", "--date=short", "-p", "--", "docs/qualitaet/maengelliste.md").splitlines():
        if l.startswith("COMMITMARK"):
            d = l[10:]
        elif l.startswith("+| M-"):
            m = re.match(r"\+\| (M-\d+)", l)
            if m and m.group(1) not in erst:
                erst[m.group(1)] = d
    heute = {}
    for l in open(os.path.join(ROOT, "docs/qualitaet/maengelliste.md"), encoding="utf-8"):
        m = re.match(r"\| (M-\d+)", l)
        if m:
            heute[m.group(1)] = l
    neu = collections.Counter()
    fertig = collections.Counter()
    for k, dt in erst.items():
        neu[dt] += 1
        if k in heute and ok(heute[k]):
            fertig[dt] += 1
    return stunden, tab, neu, fertig, len(heute), sum(1 for l in heute.values() if ok(l))


def main():
    ab = sys.argv[sys.argv.index("--ab") + 1] if "--ab" in sys.argv else "2026-12-12"
    stunden, tab, neu, fertig, gesamt, gut = messen(ab)
    z = ["Tag        aktive_h  Commits  davon_src  nur_docs  neue_Maengel  erledigt_B/A  B/A_pro_h"]
    sh = sc = ss = sf = 0
    for d in sorted(set(tab) | set(neu)):
        h = stunden.get(d, 0.0)
        c, s, dc = tab.get(d, (0, 0, 0))
        z.append("%s %8.1f %8d %10d %9d %13d %13d %10s" % (d, h, c, s, dc, neu.get(d, 0), fertig.get(d, 0), ("%.2f" % (fertig.get(d, 0) / h)) if h > 0.5 else "-"))
        sh += h
        sc += c
        ss += s
        sf += fertig.get(d, 0)
    z.append("Summe ab %s: aktive Stunden %.1f, Commits %d (src %d), erledigt mit B/A %d -> %.2f je Stunde" % (ab, sh, sc, ss, sf, sf / sh if sh else 0))
    z.append("Maengelliste gesamt %d, davon erledigt mit B/A %d" % (gesamt, gut))
    text = "\n".join(z)
    print(text)
    if "--tagesbericht" in sys.argv:
        p = os.path.join(ROOT, "docs", "qualitaet", "tagesbericht.md")
        open(p, "w", encoding="utf-8", newline="\r\n").write("# Tagesbericht Durchsatz (erzeugt von tools/durchsatz.py)\r\n\r\n```\r\n" + text.replace("\n", "\r\n") + "\r\n```\r\n")
        print("geschrieben:", p)


if __name__ == "__main__":
    main()
