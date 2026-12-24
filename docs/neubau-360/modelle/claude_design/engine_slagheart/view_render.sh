# bash view_render.sh : splice, export, render a fixed front/three-quarter/side/back sheet with Blender
S=$(cygpath -m "${1:-/c/Users/muarr/AppData/Local/Temp/claude/s/741550955834/scratchpad}")/slag
mkdir -p "$S/r1"
python3 -X utf8 splice.py && node export.js "$S/out" | grep -E "FAIL|tris"
sed 's/^frontrichtung = Vector((0, 1, 0))$/frontrichtung = Vector((0, 1, 0)); blick = None/' /c/Dev/Roblox/ScrapTitan/tools/referenzen/glb_render.py > "$S/render_front.py"
"/c/Program Files/Blender Foundation/Blender 5.3/blender.exe" -b --python "$S/render_front.py" -- "$S/out/Boss_SlagHeart.glb" "$S/r1" > "$S/blender.log" 2>&1
ls "$S/r1"
python3 -c "
import sys
from PIL import Image
d=sys.argv[1]
c=Image.new('RGBA',(1536,1536),(235,240,250,255))
for i,f in enumerate(['vorne.png','schraeg.png','seite.png','hinten.png']): c.alpha_composite(Image.open(d+'/'+f).convert('RGBA').resize((768,768)),((i%2)*768,(i//2)*768))
c.convert('RGB').save(d+'/sheet.png')
" "$S/r1"
