O=/c/Users/muarr/AppData/Local/Temp/claude/s/857822332014/scratchpad
W=C:/Users/muarr/AppData/Local/Temp/claude/s/857822332014/scratchpad
python3 -X utf8 patch.py && node export.js $O/out | grep -E "FAIL|tris"
sed 's/^frontrichtung = Vector((0, 1, 0))$/frontrichtung = Vector((0, 1, 0)); blick = None/' /c/Dev/Roblox/ScrapTitan/tools/referenzen/glb_render.py > $O/render_front.py
"/c/Program Files/Blender Foundation/Blender 5.3/blender.exe" -b --python $W/render_front.py -- $W/out/Boss_MagmaSmith.glb $W/r1 > /dev/null 2>&1
cd $O/r1 && python3 -c "
from PIL import Image
c=Image.new('RGBA',(1536,1536),(235,240,250,255))
for i,f in enumerate(['vorne.png','schraeg.png','seite.png','hinten.png']): c.alpha_composite(Image.open(f).convert('RGBA'),((i%2)*768,(i//2)*768))
c.convert('RGB').save('sheet.png')
"
