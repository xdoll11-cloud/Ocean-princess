#!/usr/bin/env python3
"""Génère les assets Godot (tileset, sprites, lumière) + les données de carte."""
import os, math
from PIL import Image, ImageDraw

os.makedirs('godot/assets', exist_ok=True)
os.makedirs('godot/scripts', exist_ok=True)
os.makedirs('godot/scenes', exist_ok=True)

# ---------- MAP (réplique exacte du prototype HTML) ----------
MW, MH = 30, 17
MAP = [[1]*(MW) for _ in range(MH)]
def S_(x,y,v): MAP[y][x]=v
for y in range(MH):
    for x in range(MW):
        MAP[y][x]=1 if (x<2 or x>MW-3 or y<2 or y>MH-3) else 0
for p in [[4,3],[9,3],[3,8],[10,8],[3,12],[9,12]]: S_(p[0],p[1],1)
for p in [[5,5],[8,5],[6,10]]: S_(p[0],p[1],2)
for p in [[3,4],[10,11]]: S_(p[0],p[1],3)
for p in [[13,3],[16,7],[12,7],[16,9]]: S_(p[0],p[1],1)
for p in [[13,6],[14,10]]: S_(p[0],p[1],2)
for x in range(18,28):
    S_(x,2,1); S_(x,6, 0 if x in (19,22) else 1)
S_(19,2,0); S_(22,2,0)
for p in [[20,3],[23,3],[26,3]]: S_(p[0],p[1],4)      # fresques
S_(15,2,6)                                            # mur fissuré
S_(14,3,1); S_(16,3,1); S_(15,4,1)                    # alcôve
for y in range(8,14):
    for x in range(12,19):
        if MAP[y][x]==0: MAP[y][x]=5                  # zone noire
for p in [[12,8],[18,13],[15,8]]: S_(p[0],p[1],2)
for y in range(8,14):
    if y!=11: S_(19,y,1)
S_(19,11,7)                                           # porte d'ombre
for x in range(20,28): S_(x,13, 8 if 22<=x<=26 else 1)
for y in range(8,13):
    for x in range(20,28):
        if MAP[y][x] not in (1,7) and MAP[y][x]!=5: S_(x,y, 5 if MAP[y][x]==5 else 0)
for p in [[20,8],[27,8],[20,12],[27,12],[24,9],[24,10],[20,13-1]]: S_(p[0],p[1],1)
S_(20,12,1); S_(27,12,1)
for p in [[21,9],[26,10]]: S_(p[0],p[1],3)
for p in [[22,10],[23,10],[25,10],[22,11],[23,11],[24,11],[25,11]]: S_(p[0],p[1],8)

CHAR={0:'.',1:'#',2:'m',3:'c',4:'F',5:'d',6:'w',7:'D',8:'p'}
# sol en damier : ',' = variante
rows=[]
for y in range(MH):
    r=''
    for x in range(MW):
        v=MAP[y][x]
        ch=CHAR[v]
        if v==0 and (x+y)%2: ch=','
        if v==5 and (x+y)%2: ch=';'    # zone noire variante
        r+=ch
    rows.append(r)
with open('godot/scripts/map_data.gd','w') as f:
    f.write('class_name MapData\n\nconst MW := %d\nconst MH := %d\n\n' % (MW,MH))
    f.write('# . sol · , sol(var) · # mur · m champignon · c cristal · F fresque\n')
    f.write('# d noir · ; noir(var) · D porte d\'ombre · w mur fissuré · p ponton\nconst MAP := [\n')
    for r in rows: f.write('\t"%s",\n' % r)
    f.write(']\n')
print('map_data.gd OK')

# ---------- TILESET (8 tuiles de 32px, 2 rangées) ----------
T=32
img=Image.new('RGBA',(T*8,T*2),(0,0,0,0))
d=ImageDraw.Draw(img)
def rect(x0,y0,x1,y1,c): d.rectangle([x0,y0,x1,y1],fill=c)
def tile(i,j):
    return (i*T, j*T, i*T+T-1, j*T+T-1)
# 0 sol / 1 sol variante
for i,(base,spot) in enumerate([((42,33,55),(52,42,68)),((37,29,49),(47,38,62))]):
    rect(*(tile(i,0)),base)
    for k in range(6):
        x=(i*T+ (k*13)%28, (k*7)%28)
        rect(x[0],x[1],x[0]+2,x[1]+1,spot)
# 2 mur + 3 mur variante (haut clair)
for i in (2,3):
    rect(*(tile(i,0)),(23,18,38))
    rect(i*T,0,i*T+T-1,5,(58,47,82))
    for k in range(4):
        rect(i*T+3+k*8,8+(k%2)*10,i*T+7+k*8,14+(k%2)*10,(30,24,46))
# 4 champignon (sol + champignon lumineux)
rect(*(tile(4,0)),(42,33,55))
rect(4*T+13,18,4*T+19,26,(201,245,221))
d.ellipse([4*T+6,6,4*T+26,18],fill=(111,227,168),outline=(201,245,221))
rect(4*T+14,9,4*T+18,13,(230,255,240))
# 5 cristal ambre
rect(*(tile(5,0)),(37,29,49))
d.polygon([(5*T+16,4),(5*T+25,26),(5*T+7,26)],fill=(242,140,90),outline=(255,200,150))
# 6 fresque
rect(*(tile(6,0)),(201,168,106))
rect(6*T+8,8,6*T+24,24,(42,33,55))
rect(6*T+12,12,6*T+20,20,(201,168,106))
# 7 sol noir
rect(*(tile(7,0)),(18,14,28))
# rangée 2 : 0 porte d'ombre · 1 mur fissuré · 2 ponton · 3 noir variante
x0=0*T; rect(*(tile(0,1)),(42,33,55))
rect(x0+6,0,x0+26,31,(143,111,232))
rect(x0+9,12,x0+23,15,(255,255,255))
x0=1*T; rect(*(tile(1,1)),(74,58,102))
d.line([(x0+5,4),(x0+16,16),(x0+10,28)],fill=(88,71,116),width=2)
d.line([(x0+16,16),(x0+26,10)],fill=(88,71,116),width=2)
x0=2*T; rect(*(tile(2,1)),(90,70,48))
for k in range(4): rect(x0+2+k*8,4,x0+8+k*8,12,(122,95,64))
for k in range(4): rect(x0+2+k*8,16,x0+8+k*8,24,(122,95,64))
x0=3*T; rect(*(tile(3,1)),(18,14,28))
img.save('godot/assets/tileset.png')
print('tileset.png OK')

# ---------- LUCE (24x32) ----------
luce=Image.new('RGBA',(24,32),(0,0,0,0))
d=ImageDraw.Draw(luce)
d.rectangle([5,12,18,29],fill=(201,162,39))          # manteau
d.rectangle([5,12,8,29],fill=(160,126,28))
d.ellipse([5,2,18,15],fill=(232,185,140))            # visage
d.arc([5,-2,18,13],180,360,fill=(242,237,226))       # capuche/bandana
d.rectangle([7,0,16,4],fill=(42,47,58))
d.rectangle([15,13,17,15],fill=(242,140,51))         # cicatrice orange
d.rectangle([19,20,23,26],fill=(242,182,60))         # lanterne
d.rectangle([20,22,22,24],fill=(255,248,200))
luce.save('godot/assets/luce.png')
print('luce.png OK')

# ---------- texture de lumière radiale 512 ----------
L=512
lit=Image.new('RGBA',(L,L),(0,0,0,0))
px=lit.load()
for y in range(L):
    for x in range(L):
        r=math.hypot(x-L/2,y-L/2)/(L/2)
        a=max(0.0,1.0-r)
        px[x,y]=(255,255,255,int(255*(a**1.6)))
lit.save('godot/assets/light_radial.png')
print('light_radial.png OK')
