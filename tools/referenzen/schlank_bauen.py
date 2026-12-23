#!/usr/bin/env python3
# Baut aus einem Paket-PROMPT.md (v2, voll) die schlanke Fassung PROMPT_schlank.md (nur GLB, Clips, Selbsttest).
# Original bleibt unveraendert. Aufruf: python3 -X utf8 tools/referenzen/schlank_bauen.py <PaketOrdner> [...]
import re, sys, os

V3 = """=====================================================================
V3 OVERRIDES  (win over everything else; lean job: the ONLY goal is a correct GLB plus manifest for a Roblox game)
=====================================================================
L1. SCOPE. Build the character, its rig and its 10 clips, the GLB and manifest export, the Spec check panel and a plain viewer (orbit, state buttons, wireframe, silhouette). Do NOT build audio, particle systems, damage numbers, arenas, skies, fuzz tests, personality sliders, roster views or boss mode. Spend the effort on shape quality, part naming, pivots and clips.
L2. TOLERANCE. Bounding box within 2 percent of TARGET SIZE on every axis (ignore any "5 percent" elsewhere).
L3. CLIP NAMES, EXACTLY: idle, walk, alert, attack, attack2, hit, stun, death, respawn, victory. Only idle and walk loop; all others play once. attack: windup exactly as in the brief, then an action marker, then recovery. Write windup_s, action_s, recovery_s per clip into the manifest "animations" array.
L4. PART TABLE FIRST. Before any code, print a table of ALL parts: snake_case name, parent, dominant colour hex (six uppercase digits, taken from the reference image), glow yes/no, triangle estimate. Use meaningful names (shell_dome, lava_vein_L, smoke_pipe_R), never generic ones such as base_or_stem or top_shell_or_petals. Then build exactly that table; the extras of every mesh node carry {part, colour, glow}; root extras carry {id, unit: "1 = 1 stud", front: "-Z", type}.
L5. SELF-TEST BEFORE YOU ANSWER. Re-parse the exported GLB bytes and show PASS/FAIL: unique node names equal to the table, parent tree, 10 clips with loop flags, extras on every part, glow only on the glow parts, COLOR_0 on every mesh, baseColorFactor white, ground at Y 0, front -Z, bounding box within 2 percent, triangle total within the budget. Fix every FAIL yourself and re-export before you give the final answer.
L6. SILHOUETTE. At 96 px height the front view must still show the defining shape and the eyes; remove or merge any detail that disappears at that size.
L7. FINAL REPORT in at most 15 lines: counts, PASS/FAIL list, three biggest deviations from the reference, six honest weaknesses.

"""

def teile(txt):
    z = txt.split("\n")
    ix = [i for i, l in enumerate(z) if re.match(r"^={20,}$", l)]
    # Abschnitte: Kopf (== Titel ==) Paare
    sek, i = [], 0
    k = 0
    starts = []
    for a in range(len(ix) - 2):
        if ix[a + 2] == ix[a] + 2 and ix[a + 1] == ix[a] + 1 + 0:
            pass
    # einfach: Titelzeile = Zeile nach einer ====-Zeile, gefolgt von ====-Zeile
    for a in ix:
        if a + 2 < len(z) and re.match(r"^={20,}$", z[a + 2]) and not re.match(r"^={20,}$", z[a + 1]):
            starts.append(a)
    out = []
    for n, s in enumerate(starts):
        e = starts[n + 1] if n + 1 < len(starts) else len(z)
        out.append((z[s + 1].strip(), z[s:e]))
    kopf = z[: starts[0]]
    return kopf, out

def schlank(txt):
    kopf, sek = teile(txt)
    res = list(kopf)
    for titel, zeilen in sek:
        t = titel
        if t.startswith(("4. VFX", "5. AUDIO", "6. INTERFACE")):
            continue
        if t.startswith("CHARACTER BRIEF TEMPLATE"):
            continue
        if t.startswith("3. RIG"):
            zeilen = [l for l in zeilen if not l.startswith("Add a \"Randomise") and not l.startswith("Export: bake")]
            zeilen.append("Export: bake the 10 clips named in V3 L3 at 30 fps as node transform tracks.")
        if t.startswith("9. QUALITY"):
            zeilen = [l for l in zeilen if not re.match(r"^(5|6|7)\. ", l)]
        if t.startswith("10. FINAL"):
            zeilen = [l for l in zeilen if not l.startswith("BONUS")]
        if t.startswith("0. CHARACTER BRIEF"):
            res.extend(V3.split("\n"))
        res.extend(zeilen)
    r = "\n".join(res).replace("within 5 percent", "within 2 percent").replace("attack1, attack2", "attack, attack2")
    return r

for d in sys.argv[1:]:
    p = os.path.join(d, "PROMPT.md")
    t = open(p, encoding="utf-8", newline="").read().replace("\r\n", "\n")
    s = schlank(t)
    open(os.path.join(d, "PROMPT_schlank.md"), "w", encoding="utf-8", newline="\r\n").write(s.replace("\n", "\r\n"))
    print(d, "voll", len(t), "schlank", len(s), "Anteil %.0f%%" % (100 * len(s) / len(t)))
