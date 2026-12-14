"""Baut die Karten des Projekts: Module, Fernleitungen, Spielstand-Felder.

Aufruf im Projektordner:  python tools/pruefen/karte.py
Schreibt nach docs/karten/. Liest nur, veraendert keinen Quelltext.
"""
import os
import re
from collections import defaultdict

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.path.join(ROOT, "src")
OUT = os.path.join(ROOT, "docs", "karten")


def lade():
    dateien = {}
    for d, _, fs in os.walk(SRC):
        for f in sorted(fs):
            if f.endswith(".luau"):
                p = os.path.join(d, f)
                rel = os.path.relpath(p, ROOT).replace("\\", "/")
                dateien[rel] = open(p, encoding="utf-8", errors="replace").read()
    return dateien


def name_von(rel):
    return os.path.basename(rel)[: -len(".luau")]


def kurz(rel):
    return rel[len("src/") : -len(".luau")]


def requires(text):
    """(modulname, sofort) - sofort = beim Laden der Datei, nicht erst in einer Funktion."""
    muster = r"\brequire\s*\(((?:[^()]|\((?:[^()]|\([^()]*\))*\))*)\)"
    for m in re.finditer(muster, text):
        inhalt = m.group(1)
        namen = re.findall(r'"([A-Za-z0-9_]+)"', inhalt)
        if namen:
            ziel = namen[-1]
        else:
            m2 = re.search(r"\.(\w+)\s*$", inhalt)
            ziel = m2.group(1) if m2 else None
        if ziel:
            zeile = text[text.rfind("\n", 0, m.start()) + 1 : m.start()]
            yield ziel, not zeile[:1].isspace()


def modul_karte(dateien):
    nach_name = defaultdict(list)
    for rel in dateien:
        nach_name[name_von(rel)].append(rel)
    graph = defaultdict(set)
    benutzt = defaultdict(set)
    for rel, text in dateien.items():
        for ziel, sofort in requires(text):
            for z in nach_name.get(ziel, []):
                benutzt[z].add(rel)
                if sofort:
                    graph[rel].add(z)
    # Lade-Ringe: Tiefensuche ueber die sofortigen requires
    ringe, farbe, pfad = [], {}, []

    def besuche(n):
        farbe[n] = 1
        pfad.append(n)
        for z in sorted(graph.get(n, ())):
            if farbe.get(z) == 1:
                ringe.append(pfad[pfad.index(z) :] + [z])
            elif z not in farbe:
                besuche(z)
        pfad.pop()
        farbe[n] = 2

    for n in sorted(dateien):
        if n not in farbe:
            besuche(n)
    zeilen = {r: t.count("\n") for r, t in dateien.items()}
    out = ["# Karte: Module", "", f"{len(dateien)} Dateien, {sum(zeilen.values())} Zeilen.", ""]
    out += ["## Lade-Ringe", ""]
    out += [" -> ".join(kurz(x) for x in r) for r in ringe] or ["keine"]
    tot = [r for r in sorted(dateien) if r not in benutzt and not r.endswith((".server.luau", ".client.luau"))]
    out += ["", "## Nie geladen (tot oder per Name gesucht)", ""]
    out += [f"- {kurz(r)} ({zeilen[r]} Zeilen)" for r in tot] or ["keine"]
    doppelt = {n: v for n, v in nach_name.items() if len(v) > 1}
    out += ["", "## Gleiche Dateinamen", ""] + ([f"- {n}: {', '.join(kurz(x) for x in v)}" for n, v in doppelt.items()] or ["keine"])
    out += ["", "## Die 20 groessten Dateien", "", "| Datei | Zeilen | geladen von |", "|---|---|---|"]
    for r in sorted(dateien, key=lambda r: -zeilen[r])[:20]:
        out.append(f"| {kurz(r)} | {zeilen[r]} | {len(benutzt.get(r, ()))} |")
    return out, ringe, tot


def fern_namen(text):
    """Stellen, an denen eine Fernleitung benutzt wird: (name, art, block)."""
    namen = {}
    for m in re.finditer(r'(\w+)\s*(?::\s*[\w\.]+\s*)?=\s*Remotes\.get\w*\(\s*"(\w+)"\s*\)', text):
        namen[m.group(1)] = m.group(2)
    muster = r'(?:Remotes\.get\w*\(\s*"(\w+)"\s*\)|\b(\w+))\s*[\.:]\s*(OnServerEvent|OnServerInvoke|OnClientEvent|FireServer|InvokeServer|FireClient|FireAllClients)'
    for m in re.finditer(muster, text):
        name = m.group(1) or namen.get(m.group(2))
        if name:
            yield name, m.group(3), text[m.start() : m.start() + 1800]


def mit_unterfunktionen(text, block):
    """Haengt die Ruempfe der im Block aufgerufenen Funktionen derselben Datei an (eine Ebene tief)."""
    namen = set(re.findall(r"(?:\w+\.)?(\w+)\(\s*player\b", block))
    direkt = re.search(r"Connect\(\s*(\w+)\s*\)", block[:200])
    if direkt:
        namen.add(direkt.group(1))
        block = block[: direkt.end()]
    for n in namen:
        m = re.search(r"\nlocal function %s\b.*?\nend\b|\nfunction \w+\.%s\b.*?\nend\b" % (n, n), text, re.S)
        if m:
            block += m.group(0)
    return block


def fern_karte(dateien):
    liste = re.findall(r'REMOTE_NAMES[^=]*=\s*\{(.*?)\n\}', dateien["src/shared/network/Remotes.luau"], re.S)
    alle = re.findall(r'"(\w+)"', liste[0])
    nutzung = {n: defaultdict(set) for n in alle}
    schutz = defaultdict(list)
    for rel, text in dateien.items():
        for name, art, block in fern_namen(text):
            if name not in nutzung:
                continue
            nutzung[name][art].add(kurz(rel).split("/")[-1])
            if art in ("OnServerEvent", "OnServerInvoke"):
                ende = re.search(r"\n\t?end\)", block)
                b = block[: ende.end()] if ende and not re.match(r".*Connect\(\s*\w+\s*\)", block.split("\n")[0]) else block
                b = mit_unterfunktionen(text, b)
                schutz[name].append(
                    (
                        kurz(rel).split("/")[-1],
                        bool(re.search(r"(?i)consume|limiter|ratelimit|cooldown|_last\w+\[player\]|_allow\(", b)),
                        bool(re.search(r"\btypeof?\(|isValid\w+\(|~= \"", b)),
                        "isAlive" in b,
                        "isWithinDistance" in b,
                    )
                )
    # Manche Stellen binden ueber den Namen (WaitForChild, pcall, Helfer): jede Nennung zaehlt
    for rel, text in dateien.items():
        if rel.endswith("network/Remotes.luau"):
            continue
        datei = kurz(rel).split("/")[-1]
        for n in alle:
            if '"%s"' % n not in text:
                continue
            if "/client/" in rel and not nutzung[n]["FireServer"] & {datei}:
                nutzung[n]["nenntClient"].add(datei)
            if "/server/" in rel:
                nutzung[n]["nenntServer"].add(datei)
    out = ["# Karte: Fernleitungen", "", f"{len(alle)} Leitungen. Die Spalten zum Schutz sind aus dem Text gelesen (Stufe D):", "ein \"nein\" heisst nachsehen, nicht automatisch Fehler (die Pruefung kann in einer Unterfunktion stehen).", ""]
    out += ["## Vom Spieler zum Server", "", "| Leitung | Empfaenger | Haeufigkeit begrenzt | Typ geprueft | lebt | Abstand | Sender |", "|---|---|---|---|---|---|---|"]
    ja = lambda v: "ja" if v else "**nein**"
    for n in alle:
        for datei, rl, ty, al, di in schutz.get(n, []):
            sender = ", ".join(sorted(nutzung[n]["FireServer"] | nutzung[n]["InvokeServer"])) or "**niemand**"
            out.append(f"| {n} | {datei} | {ja(rl)} | {ja(ty)} | {'ja' if al else '-'} | {'ja' if di else '-'} | {sender} |")
    out += ["", "## Vom Server zum Spieler", "", "| Leitung | sendet | empfaengt |", "|---|---|---|"]
    for n in alle:
        s = nutzung[n]["FireClient"] | nutzung[n]["FireAllClients"]
        e = nutzung[n]["OnClientEvent"] | nutzung[n]["nenntClient"]
        if s:
            out.append(f"| {n} | {', '.join(sorted(s)) or '**niemand**'} | {', '.join(sorted(e)) or '**niemand**'} |")
    tot = [n for n in alle if not any(nutzung[n].values())]
    out += ["", "## Ohne jede Nutzung im Text", ""] + ([f"- {n}" for n in tot] or ["keine"])
    return out


def stand_karte(dateien):
    ds = dateien["src/server/services/DataService.luau"]
    block = re.search(r"export type ProfileData = \{(.*?)\n\}", ds, re.S).group(1)
    felder = re.findall(r"^\t(\w+)\??:\s*(.+?),\s*$", block, re.M)
    out = ["# Karte: Spielstand-Felder (SCHEMA_VERSION 6)", "", "Aus dem Text gelesen (Stufe D). \"schreibt\" = Zuweisung an profile/data.FELD oder einen Eintrag darin.", "", "| Feld | Art | schreibt | liest |", "|---|---|---|---|"]
    for feld, art in felder:
        w, r = set(), set()
        schreib = re.compile(r"(?:profile|data|_profile|prof|p)\.%s(?:\[[^\]\n]*\])?\s*(?:[-+*/]|\.\.)?=(?!=)|table\.(?:insert|remove)\(\s*(?:\w+\.)*%s\b" % (feld, feld))
        for rel, text in dateien.items():
            if "/server/" not in rel:
                continue
            kurzname = rel.split("/")[-1][:-5]
            if schreib.search(text):
                w.add(kurzname)
            elif re.search(r"\.%s\b" % feld, text):
                r.add(kurzname)
        out.append(f"| {feld} | `{art}` | {', '.join(sorted(w)) or '**niemand**'} | {', '.join(sorted(r - w)) or '-'} |")
    return out


def schreibe(name, zeilen):
    with open(os.path.join(OUT, name), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(zeilen) + "\n")


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    d = lade()
    module, ringe, tot = modul_karte(d)
    schreibe("module.md", module)
    schreibe("fernleitungen.md", fern_karte(d))
    schreibe("spielstand.md", stand_karte(d))
    print(f"Karten geschrieben: {len(d)} Dateien, {len(ringe)} Lade-Ringe, {len(tot)} nie geladen")
