#!/usr/bin/env python3
"""Wache: beobachtet claude_design\\eingang\\ und startet bei neuen Dateien annehmen.py (Stufe C).
Vordergrund-Programm, KEIN Dauerprozess im Hintergrund. Beenden mit Strg+C oder durch Schliessen des Fensters.
    python3 -X utf8 tools/referenzen/wache.py [Sekunden]   (Standard 10)"""
import os, sys, time, subprocess
R = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
E = os.path.join(R, "docs", "neubau-360", "modelle", "claude_design", "eingang")
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), "annehmen.py")
dt = float(sys.argv[1]) if len(sys.argv) > 1 else 10
print("Wache laeuft, schaut alle %s s in %s. Beenden: Strg+C." % (dt, E))
letzt = None
while True:
    try:
        dat = sorted((f, os.path.getsize(os.path.join(E, f))) for f in os.listdir(E) if os.path.isfile(os.path.join(E, f)))
        if dat and dat == letzt:  # zweimal gleich = Datei fertig geschrieben
            subprocess.run([sys.executable, "-X", "utf8", A])
            dat = None
        letzt = dat
        time.sleep(dt)
    except KeyboardInterrupt:
        print("Wache beendet."); break
