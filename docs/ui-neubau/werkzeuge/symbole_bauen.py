# Erzeugt docs/ui-neubau/symbole/*.png (selbst erzeugt mit icon_lib.py). Aufruf: python3 -X utf8 symbole_bauen.py [name ...]
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from icon_lib import *
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'symbole')
GOLD='#F0B323'; GOLDL='#FFE27A'; ORANGE='#F09E26'; RED='#EE4A4E'; GREEN='#3DBB4C'; CYAN='#33AEEA'; PURPLE='#B25CF0'; STEEL='#A9B8CC'; PINK='#F0608A'
WOOD='#B06A2E'; COPPER='#D07A3E'; BONE='#F2EBDD'
I = {}
def reg(f): I[f.__name__] = f; return f
@reg
def muenze():
    ic = Icon().layer(ellipse(50,50,40,40), GOLD, grad=.3, sig=4)
    ic.layer(ellipse(50,50,30,30), '#F7C94A', inset=True, sig=3, grad=.1)
    ic.layer(star(50,52,18,8,5), GOLDL, sig=1.6, grad=.15, bevel=.8)
    ic.gloss(ellipse(36,30,13,6,rot=-35), .75)
    return ic
@reg
def rucksack():
    ic = Icon().layer(line([(34,22),(34,14),(66,14),(66,22)],7), '#2E8F3F', flat=True, bevel=.6)
    ic.layer(rrect(22,24,56,64,17), GREEN, sig=5)
    ic.layer(rrect(22,24,56,30,15), '#2FA244', sig=3.5)
    ic.layer(rrect(32,60,36,22,8), '#57D067', sig=2.5, grad=.2)
    ic.layer(rrect(45,46,10,12,3), GOLD, sig=1.2)
    ic.layer(rrect(16,44,9,32,4), '#238236', sig=1.5).layer(rrect(75,44,9,32,4), '#238236', sig=1.5)
    ic.gloss(ellipse(36,36,10,4,rot=-25), .55)
    return ic
@reg
def zahnrad():
    ic = Icon().layer(star(50,50,44,34,10,rot=-90,soft=1.5), STEEL, sig=4, grad=.3)
    ic.layer(ellipse(50,50,30,30), '#C5D1E2', sig=3, grad=.15, inset=False)
    ic.layer(ellipse(50,50,14,14), '#3A4A66', inset=True, sig=2.5, grad=.05)
    ic.gloss(ellipse(36,32,12,5,rot=-40), .7)
    return ic
@reg
def karte():
    ic = Icon().layer(poly([(10,26),(36,16),(64,26),(90,16),(90,76),(64,86),(36,76),(10,86)],1.2), '#F3DDA0', sig=3, grad=.18)
    ic.layer(poly([(36,16),(64,26),(64,86),(36,76)],.8), '#E8C877', sig=2, grad=.1)
    ic.layer(line([(18,60),(30,50),(44,62),(56,44)],3.4), '#C75B3B', flat=True)
    ic.layer(ellipse(70,40,12,12), RED, sig=3).layer(poly([(60,46),(80,46),(70,66)],.5), RED, sig=2)
    ic.layer(ellipse(70,40,5,5), '#FFF4EA', inset=True, sig=1.2)
    ic.gloss(ellipse(26,32,9,4,rot=-20), .5)
    return ic
@reg
def shop():
    ic = Icon().layer(line([(30,40),(34,20),(66,20),(70,40)],6), '#B03A2E', flat=True, bevel=.5)
    ic.layer(poly([(8,38),(92,38),(80,88),(20,88)],2.5), RED, sig=4.5, grad=.28)
    ic.layer(rrect(6,32,88,14,6), '#FF7B7E', sig=2.4)
    ic.layer(rrect(30,52,8,28,3), '#BF2D32', flat=True, bevel=.4).layer(rrect(46,52,8,28,3), '#BF2D32', flat=True, bevel=.4).layer(rrect(62,52,8,28,3), '#BF2D32', flat=True, bevel=.4)
    ic.gloss(ellipse(24,38,10,3.2,rot=0), .6)
    return ic
@reg
def stern():
    ic = Icon().layer(star(50,54,46,20,5,soft=2.2), GOLD, sig=5.5, grad=.32, bevel=1.1)
    ic.layer(star(50,54,26,11,5,soft=1.4), GOLDL, sig=3, grad=.1, bevel=.7)
    ic.gloss(ellipse(38,34,9,4,rot=-35), .75)
    return ic
@reg
def blitz():
    ic = Icon().layer(poly([(60,4),(20,56),(44,56),(34,96),(82,38),(56,38)],2.2), '#FFD23A', sig=3.6, grad=.3)
    ic.layer(poly([(58,18),(34,50),(50,50),(44,76),(68,42),(54,42)],1.0), '#FFF08A', sig=2, grad=.1, bevel=.5)
    ic.gloss(ellipse(50,24,6,3,rot=-60), .7)
    return ic
@reg
def schloss():
    ic = Icon().layer(sub(ellipse(50,40,24,28), ellipse(50,44,14,18)), STEEL, sig=2.5, grad=.3)
    ic.layer(rrect(20,42,60,46,12), GOLD, sig=4.5, grad=.3)
    ic.layer(rrect(26,48,48,12,6), '#FFD76A', sig=1.6, grad=.1, bevel=.6)
    ic.layer(ellipse(50,64,7,7), '#3A2A12', flat=True).layer(poly([(46,66),(54,66),(56,80),(44,80)],.5), '#3A2A12', flat=True)
    ic.gloss(ellipse(32,52,8,3,rot=0), .6)
    return ic
@reg
def geschenk():
    ic = Icon().layer(rrect(16,44,68,44,7), RED, sig=4, grad=.25)
    ic.layer(rrect(10,32,80,18,7), '#FF6468', sig=3, grad=.18)
    ic.layer(rrect(43,32,14,58,2), GOLD, sig=1.8, grad=.2)
    ic.layer(ellipse(34,22,15,11,rot=-20), GOLD, sig=2.5, grad=.2).layer(ellipse(66,22,15,11,rot=20), GOLD, sig=2.5, grad=.2)
    ic.layer(ellipse(34,22,7,4,rot=-20), '#B87A0E', inset=True, sig=1.2, flat=True, alpha=.7).layer(ellipse(66,22,7,4,rot=20), '#B87A0E', inset=True, sig=1.2, flat=True, alpha=.7)
    ic.layer(ellipse(50,30,8,8), '#FFD76A', sig=2, grad=.1)
    ic.gloss(ellipse(26,40,8,3,rot=0), .55)
    return ic
@reg
def pfeil():
    ic = Icon().layer(poly([(50,6),(92,50),(68,50),(68,92),(32,92),(32,50),(8,50)],2.5), GREEN, sig=4.5, grad=.3)
    ic.layer(poly([(50,22),(74,46),(60,46),(60,80),(40,80),(40,46),(26,46)],1.2), '#74E082', sig=2.2, grad=.1, bevel=.6)
    ic.gloss(ellipse(40,30,8,3,rot=-45), .6)
    return ic
@reg
def haken():
    ic = Icon().layer(line([(16,54),(40,78),(86,24)],20), GREEN, sig=4, grad=.3)
    ic.layer(line([(16,52),(40,74),(86,22)],9), '#7BE88A', sig=2, grad=.05, bevel=.5)
    return ic
@reg
def kreuz():
    ic = Icon().layer(line([(20,20),(80,80)],20)+0, RED, sig=3.5, grad=.3)
    ic.layer(np.clip(line([(80,20),(20,80)],20),0,1), RED, sig=3.5, grad=.3)
    return ic
@reg
def herz():
    ic = Icon().layer(heart(50,52,46), RED, sig=5, grad=.3, bevel=1.1)
    ic.gloss(ellipse(33,30,11,5,rot=-40), .8).gloss(ellipse(26,40,2.5,2.5), .6)
    return ic
@reg
def schluessel():
    ic = Icon().layer(sub(ellipse(28,50,24,24), ellipse(28,50,10,10)), GOLD, sig=3, grad=.3)
    ic.layer(rrect(46,44,46,12,4), GOLD, sig=2.2, grad=.25).layer(rrect(72,52,9,18,3), GOLD, sig=1.5).layer(rrect(84,52,8,13,3), GOLD, sig=1.5)
    ic.gloss(ellipse(20,36,8,3,rot=-45), .7)
    return ic
@reg
def truhe():
    ic = Icon().layer(rrect(10,46,80,42,8), WOOD, sig=4, grad=.28)
    ic.layer(poly([(10,50),(14,36),(26,24),(50,18),(74,24),(86,36),(90,50)],3), '#C97B38', sig=4, grad=.25)
    ic.layer(rrect(20,46,10,42,2), GOLD, sig=1.2, flat=True, bevel=.5).layer(rrect(70,46,10,42,2), GOLD, sig=1.2, flat=True, bevel=.5)
    ic.layer(rrect(8,46,84,8,3), '#FFD05A', sig=1.6, grad=.2)
    ic.layer(rrect(41,48,18,20,5), GOLD, sig=2.4).layer(ellipse(50,57,3.5,3.5), '#3A2A12', flat=True)
    ic.gloss(ellipse(30,30,12,3.5,rot=-12), .55)
    return ic
@reg
def titan():
    ic = Icon().layer(line([(50,24),(50,10)],4), '#6C7A90', flat=True, bevel=.5).layer(ellipse(50,10,6,6), RED, sig=2)
    ic.layer(rrect(14,22,72,64,26), COPPER, sig=6, grad=.32)
    ic.layer(rrect(20,28,60,26,12), '#E39A5C', sig=3, grad=.12, bevel=.6)
    for cx in (34,66):
        ic.layer(ellipse(cx,52,15,15), '#F4F1E8', sig=3, grad=.05).layer(ellipse(cx,52,9.5,9.5), '#FFD23A', sig=2, grad=.1).layer(ellipse(cx,52,4.5,4.5), '#2A1A0A', flat=True)
        ic.gloss(ellipse(cx-4,47,3,2), .85)
    ic.layer(rrect(36,72,28,6,3), '#7A3E1A', flat=True, bevel=.4)
    for p in ((22,32),(78,32),(22,76),(78,76)): ic.layer(ellipse(*p,3,3), '#B0BECF', sig=1)
    ic.gloss(ellipse(30,30,10,3.4,rot=-15), .5)
    return ic
@reg
def schaedel():
    ic = Icon().layer(ellipse(50,42,36,32), BONE, sig=5, grad=.1)
    ic.layer(rrect(32,60,36,24,7), '#E4DAC6', sig=2.5, grad=.08)
    ic.layer(ellipse(36,46,10,12), '#2A1B24', inset=True, flat=True).layer(ellipse(64,46,10,12), '#2A1B24', inset=True, flat=True)
    ic.layer(ellipse(36,46,4.5,5), RED, flat=True).layer(ellipse(64,46,4.5,5), RED, flat=True)
    ic.layer(poly([(50,56),(45,66),(55,66)],.5), '#2A1B24', flat=True)
    for x in (40,47,53,60): ic.layer(rrect(x-1,72,2.4,11,1), '#8A7C68', flat=True, bevel=.3)
    ic.gloss(ellipse(34,28,10,4,rot=-30), .6)
    return ic
@reg
def wecker():
    ic = Icon().layer(ellipse(26,20,12,9,rot=-35), GOLD, sig=2).layer(ellipse(74,20,12,9,rot=35), GOLD, sig=2)
    ic.layer(ellipse(50,56,38,38), CYAN, sig=5, grad=.3)
    ic.layer(ellipse(50,56,29,29), '#F8FBFF', sig=3, grad=.04, inset=True)
    ic.layer(line([(50,56),(50,38)],4), '#222233', flat=True).layer(line([(50,56),(62,62)],4), '#222233', flat=True).layer(ellipse(50,56,3,3), RED, flat=True)
    ic.layer(rrect(22,88,10,8,3), '#1F7CB3', flat=True).layer(rrect(68,88,10,8,3), '#1F7CB3', flat=True)
    ic.gloss(ellipse(34,36,9,3.4,rot=-40), .75)
    return ic
@reg
def fahne():
    ic = Icon().layer(rrect(18,8,8,86,4), STEEL, sig=1.6, grad=.25)
    ic.layer(poly([(26,14),(54,10),(84,20),(70,34),(84,48),(54,40),(26,46)],2.5), RED, sig=3.6, grad=.28)
    ic.layer(ellipse(22,8,6,6), GOLD, sig=1.6)
    ic.gloss(ellipse(44,19,12,3,rot=-8), .5)
    return ic
@reg
def edelstein():
    ic = Icon().layer(poly([(22,18),(78,18),(94,40),(50,92),(6,40)],2), CYAN, sig=4, grad=.3)
    ic.layer(poly([(22,18),(50,18),(36,40),(6,40)],.5), '#7BD8FF', sig=1.4, grad=.1, bevel=.5)
    ic.layer(poly([(50,18),(78,18),(94,40),(64,40)],.5), '#4CC0F4', sig=1.4, grad=.1, bevel=.5)
    ic.layer(poly([(36,40),(64,40),(50,92)],.5), '#1D86C4', sig=1.4, grad=.1, bevel=.5)
    ic.gloss(poly([(28,22),(38,22),(30,32),(22,32)]), .75)
    return ic
@reg
def mutter():
    pts = [(50+40*np.cos(np.radians(60*k-90)), 50+40*np.sin(np.radians(60*k-90))) for k in range(6)]
    ic = Icon().layer(poly(pts,2.5), STEEL, sig=4, grad=.3)
    pts2 = [(50+30*np.cos(np.radians(60*k-90)), 50+30*np.sin(np.radians(60*k-90))) for k in range(6)]
    ic.layer(poly(pts2,1.5), '#C9D5E6', sig=2, grad=.1, bevel=.6)
    ic.layer(ellipse(50,50,15,15), '#3A4A66', inset=True, flat=False, sig=2.2, grad=.05)
    ic.gloss(ellipse(36,32,10,3.4,rot=-35), .7)
    return ic
@reg
def drohne():
    ic = Icon()
    for cx in (20,80): ic.layer(ellipse(cx,26,17,5), '#8FA0B5', sig=1.5, alpha=.9).layer(rrect(cx-2,26,4,18,2), '#5C6B81', flat=True)
    ic.layer(ellipse(50,56,32,24), PURPLE, sig=5, grad=.3)
    ic.layer(ellipse(50,58,15,12), '#F6EFFF', sig=2.4, grad=.05).layer(ellipse(50,58,7,7), CYAN, flat=True)
    ic.layer(rrect(36,80,28,6,3), '#5C6B81', flat=True)
    ic.gloss(ellipse(36,46,10,3.6,rot=-25), .6)
    return ic
@reg
def funke():
    ic = Icon().layer(star(50,50,46,13,4,rot=-90,soft=1.6), '#FFF4A8', sig=3.8, grad=.2, bevel=.9)
    ic.layer(ellipse(50,50,11,11), '#FFFFFF', sig=2, grad=0)
    return ic
@reg
def beutel():
    ic = Icon().layer(ellipse(50,64,38,30), '#C58B4A', sig=6, grad=.3)
    ic.layer(poly([(37,34),(63,34),(68,50),(32,50)],5), '#B07638', sig=3, grad=.2)
    ic.layer(ellipse(50,32,19,8), '#8B5A28', sig=2.2)
    ic.layer(rrect(33,44,34,8,4), GOLD, sig=2, grad=.3)
    ic.layer(star(50,66,13,5.5,5), GOLDL, sig=1.4, flat=True)
    ic.layer(line([(42,26),(36,14)],6), STEEL, sig=1.5).layer(line([(58,26),(66,12)],6), '#B06A2E', sig=1.5)
    ic.gloss(ellipse(33,60,7,3,rot=-60), .55)
    return ic
@reg
def lupe():
    ic = Icon().layer(line([(62,62),(88,88)],13), '#8B5A28', sig=2.5)
    ic.layer(sub(ellipse(40,40,32,32), ellipse(40,40,22,22)), GOLD, sig=3.2, grad=.3)
    ic.layer(ellipse(40,40,22,22), '#BFEFFF', alpha=.55, flat=True)
    ic.gloss(ellipse(30,30,8,3,rot=-45), .85)
    return ic
@reg
def hammer():
    ic = Icon().layer(line([(30,82),(64,38)],12), '#B06A2E', sig=2.5)
    ic.layer(rrect(36,14,52,26,7), STEEL, sig=3.5, grad=.3)
    ic.layer(rrect(36,14,14,26,5), '#8091A8', sig=1.5, bevel=.5)
    ic.gloss(ellipse(62,22,12,3,rot=0), .6)
    return ic
if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    names = sys.argv[1:] or list(I)
    for n in names:
        I[n]().render().save(os.path.join(OUT, f'{n}.png')); print('ok', n)
