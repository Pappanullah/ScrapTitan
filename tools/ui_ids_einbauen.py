# Schreibt die UI-Kennungen aus assets/asphalt_generated/asphalt.luau (nur "ui/...") in AsphaltPbrAssets.UiImages.
# Liest nur die erzeugte Datei, keine Schluessel. Aufruf: python3 -X utf8 tools/ui_ids_einbauen.py
import re
src = open("assets/asphalt_generated/asphalt.luau", encoding="utf-8").read()
ids = {m.group(1): m.group(2) for m in re.finditer(r'\["ui/([^"]+)\.png"\] = "(rbxassetid://\d+)"', src)}
f = "src/shared/config/AsphaltPbrAssets.luau"
t = open(f, encoding="utf-8", newline="").read(); e = "\r\n" if "\r\n" in t else "\n"
a = t.index("	UiImages = ")
b = t.index("}" + e + e + "return", a)
block = "	UiImages = table.freeze({" + e + "".join(f'\t\t["{k}"] = "{v}",{e}' for k, v in sorted(ids.items())) + "\t}) :: { [string]: string },"+ e
t = t[:a] + block + t[b:]
open(f, "w", encoding="utf-8", newline="").write(t)
print(len(ids), "Kennungen")
