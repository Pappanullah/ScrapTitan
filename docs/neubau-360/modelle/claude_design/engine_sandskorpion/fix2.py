import io
s=io.open('part_build.js',encoding='utf8').read()
def rep(a,b,n=1):
    global s
    assert s.count(a)==n,(a,s.count(a))
    s=s.replace(a,b)
# legs: bent, fanned fore and aft, with a ball-like ankle
rep("const LZ = [-2.0, .9, 3.7, 6.2];","const LZ = [-1.6, 1.0, 3.6, 6.0];")
rep("dz = (i - 1.3) * .75 + (rand() - .5) * .12, hip = [s * 5.6, 6.9, z], knee = [s * 9.7, 8.4, z + dz], ank = [s * 10.9, 3.1, z + dz * 1.6], tip = [s * D.legX, 0, z + dz * 1.9]",
    "dz = (i - 1.35) * 1.25 + (rand() - .5) * .12, hip = [s * 5.6, 6.4, z], knee = [s * 10.3, 8.1, z + dz], ank = [s * 9.7, 3.4, z + dz * 1.7], tip = [s * D.legX, 0, z + dz * 2.3]")
rep("limb(hip, knee, 1.3, 1.3, .32)","limb(hip, knee, 1.55, 1.55, .4)")
rep("cyl(.95, .95, 1.55, 9), knee","cyl(1.15, 1.15, 1.75, 9), knee")
rep("limb(knee, ank, 1.15, 1.15, .28, 1.15)","limb(knee, ank, 1.45, 1.45, .36, 1.2)")
rep("horn([ank, mul(add(ank, tip), .5), tip], .78, .2, 7)","horn([ank, add(mul(add(ank, tip), .5), [s * .25, .25, 0]), tip], 1.0, .28, 7)")
# claws: longer hands, big open pincers that read from the front
rep("const sh = [s * 4.2, 6.6, -3.4], el = [s * 8.4, 6.6, -5.5], wr = [s * 7.3, 3.9, -7.4], hc = [s * 7.0, 3.35, -8.5], cr = D.clawR;",
    "const sh = [s * 4.2, 6.6, -3.4], el = [s * 8.7, 7.0, -5.3], wr = [s * 7.5, 4.6, -7.2], hc = [s * 7.0, 4.1, -8.7], cr = D.clawR;")
rep("limb(sh, el, 2.1, 2.1, .5)","limb(sh, el, 2.4, 2.4, .6)")
rep("limb(el, wr, 2.0, 2.0, .5, 1.12)","limb(el, wr, 2.5, 2.5, .6, 1.2)")
rep("sphereish(cr, cr * .95, cr * 1.05, 14, 7)","sphereish(cr, cr * .95, cr * 1.2, 14, 7)")
rep("[m[0] * cr, m[1] * cr * .95, m[2] * cr * 1.05]","[m[0] * cr, m[1] * cr * .95, m[2] * cr * 1.2]")
rep("[s * 8.3, 3.3, -9.9]","[s * 8.4, 4.3, -10.6]")
rep("bez([s * 8.15, 3.35, -9.6], [s * 9.6, 3.2, -11.3], [s * 8.4, 2.7, -13.0], [s * 6.6, 2.4, -12.7], 6), 1.35, .22, 7)",
    "bez([s * 8.1, 4.5, -10.4], [s * 10.8, 5.2, -13.0], [s * 9.0, 4.6, -15.6], [s * 6.2, 3.3, -14.8], 6), 1.7, .24, 7)")
rep("[s * 5.9, 3.0, -9.9]","[s * 5.8, 3.1, -10.6]")
rep("bez([s * 5.9, 3.0, -9.7], [s * 4.5, 2.6, -10.8], [s * 4.5, 2.2, -12.0], [s * 5.9, 2.0, -12.4], 5), 1.02, .2, 7)",
    "bez([s * 5.9, 3.2, -10.4], [s * 3.6, 1.7, -12.0], [s * 3.8, 1.2, -13.9], [s * 5.9, 1.9, -14.6], 5), 1.3, .24, 7)")
# hatch: a smaller, flatter chin plate instead of a drawer
rep("const hz = -9.2, hy = 6.25;","const hz = -9.05, hy = 6.2;")
rep("P('hatch_frame', 'head', C.copper, [0, hy, hz]).add(washer(1.95, 2.5, .6, 15), [0, hy, hz + .05]);",
    "P('hatch_frame', 'head', C.brass, [0, hy, hz]).add(washer(1.5, 1.85, .4, 15), [0, hy, hz]);")
rep("cyl(1.35, 1.05, .5, 14)","cyl(1.05, .85, .4, 14)")
rep("[s * 1.75, hy, hz - .42]).add(bev(1.68, 2.0, .4, .16), [s * .9, hy, hz - .46])","[s * 1.3, hy, hz - .3]).add(bev(1.24, 1.5, .3, .12), [s * .66, hy, hz - .33])")
rep("[s * .45, hy, hz - .75]).add(cyl(.27, .2, .3, 8), [s * .42, hy, hz - .75]","[s * .35, hy, hz - .55]).add(cyl(.22, .17, .24, 8), [s * .32, hy, hz - .55]")
# fat tail, bigger lantern, short exhausts, taller top core
rep("r = 1.75 - i * .12","r = 2.25 - i * .15")
rep("a = [s * 3.4, 12.6, 5.0], b = [s * 4.3, 15.3, 7.3], c = [s * 4.45, 17.6, 7.6];","a = [s * 3.6, 11.8, 5.2], b = [s * 4.5, 13.6, 7.6], c = [s * 4.7, 15.0, 8.1];")
rep("sphereish(1.6, 1.25, 1.6, 12, 3, 0, 1)","sphereish(1.6, 1.7, 1.6, 12, 3, 0, 1)")
io.open('part_build.js','w',encoding='utf8',newline='\n').write(s)
p=io.open('part_spec.js',encoding='utf8').read().replace("orbR: 2.5","orbR: 3.0")
io.open('part_spec.js','w',encoding='utf8',newline='\n').write(p)
