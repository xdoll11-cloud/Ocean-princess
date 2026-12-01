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

# ---------- SPRITES entités (24x32 sauf mention) ----------
def new_sprite(w, h):
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    return im, ImageDraw.Draw(im)

# Ancien Fenn (vieillard barbe grise)
fenn, d = new_sprite(24, 32)
d.rectangle([7, 14, 16, 29], fill=(90, 82, 110))            # robe
d.ellipse([6, 2, 17, 14], fill=(219, 190, 160))             # visage
d.polygon([(8, 10), (16, 10), (14, 24), (10, 24)], fill=(228, 226, 230))  # barbe
d.rectangle([6, 2, 17, 4], fill=(120, 110, 140))            # cheveux
d.rectangle([10, 7, 11, 9], fill=(30, 28, 40)); d.rectangle([13, 7, 14, 9], fill=(30, 28, 40))
fenn.save('godot/assets/fenn.png')

# Brak (taupe contremaître + marteau)
brak, d = new_sprite(28, 32)
d.rectangle([6, 12, 21, 30], fill=(122, 82, 52))            # corps
rect_x = 6
d.rectangle([6, 12, 9, 30], fill=(96, 62, 38))
d.ellipse([8, 2, 20, 14], fill=(150, 104, 66))              # tête
d.rectangle([8, 2, 20, 5], fill=(96, 62, 38))
d.rectangle([12, 7, 14, 9], fill=(24, 20, 28)); d.rectangle([17, 7, 19, 9], fill=(24, 20, 28))
d.rectangle([5, 16, 8, 18], fill=(96, 62, 38))              # bras
rect_x = 0
d.rectangle([0, 8, 5, 12], fill=(120, 124, 136))            # manche
rect_x = 0
d.rectangle([0, 6, 3, 14], fill=(180, 150, 90))             # tête du marteau
d.rectangle([3, 14, 9, 19], fill=(168, 132, 74))            # tablier
brak.save('godot/assets/brak.png')

# Pix (champignonne lumineuse cyan)
pix, d = new_sprite(20, 24)
d.rectangle([8, 12, 12, 21], fill=(230, 245, 240))          # pied
d.ellipse([2, 2, 17, 13], fill=(111, 227, 168), outline=(201, 245, 221))  # chapeau
d.rectangle([6, 5, 8, 7], fill=(230, 255, 240)); d.rectangle([11, 4, 13, 6], fill=(230, 255, 240))
d.rectangle([9, 15, 10, 17], fill=(40, 60, 56)); d.rectangle([8, 14, 11, 15], fill=(40, 60, 56))
pix.save('godot/assets/pix.png')

# Rongelot (rat)
r, d = new_sprite(24, 20)
d.ellipse([2, 6, 18, 17], fill=(120, 100, 130))             # corps
d.ellipse([14, 3, 23, 12], fill=(136, 114, 146))            # tête
d.polygon([(17, 2), (19, 2), (18, 6)], fill=(214, 180, 170))
d.polygon([(21, 2), (23, 2), (22, 6)], fill=(214, 180, 170))
d.rectangle([16, 7, 17, 9], fill=(240, 80, 80)); d.rectangle([20, 7, 21, 9], fill=(240, 80, 80))
d.rectangle([0, 8, 4, 12], fill=(160, 140, 150))            # queue
r.save('godot/assets/rongelot.png')

# Crache-Spore (blob violet)
s, d = new_sprite(22, 20)
d.ellipse([2, 4, 19, 18], fill=(178, 102, 204), outline=(120, 70, 140))
d.ellipse([6, 7, 10, 11], fill=(240, 200, 250)); d.ellipse([13, 8, 17, 12], fill=(240, 200, 250))
d.ellipse([8, 12, 14, 17], fill=(150, 84, 172))
s.save('godot/assets/spore.png')

# Mygale de Cristal
m, d = new_sprite(26, 18)
d.ellipse([7, 5, 18, 14], fill=(122, 156, 190))
d.ellipse([9, 7, 13, 11], fill=(190, 224, 246))
d.rectangle([14, 8, 15, 10], fill=(20, 30, 46)); d.rectangle([10, 8, 11, 10], fill=(20, 30, 46))
for k, ox in enumerate([2, 5, 19, 22]):
    d.line([(ox, 5), (ox + (-1 if ox < 13 else 1), 16)], fill=(96, 126, 156), width=2)
m.save('godot/assets/mygale.png')

# Coffre (scellé)
c, d = new_sprite(24, 20)
d.rectangle([2, 8, 21, 18], fill=(110, 74, 42), outline=(70, 46, 26))
d.rectangle([2, 4, 21, 9], fill=(134, 90, 50), outline=(70, 46, 26))
d.rectangle([10, 8, 13, 13], fill=(220, 186, 92))           # serrure
d.rectangle([11, 4, 12, 8], fill=(242, 140, 90))            # sceau ambré
c.save('godot/assets/chest.png')

# Autel de Flamme (brasero)
a, d = new_sprite(24, 26)
d.polygon([(6, 18), (18, 18), (14, 25), (10, 25)], fill=(96, 90, 110))
d.rectangle([4, 16, 20, 19], fill=(120, 112, 132))
d.polygon([(12, 2), (17, 12), (12, 16), (7, 12)], fill=(242, 140, 51))
d.polygon([(12, 5), (15, 11), (12, 14), (9, 11)], fill=(255, 214, 120))
a.save('godot/assets/autel.png')

# Panneau en bois
sg, d = new_sprite(24, 24)
d.rectangle([10, 14, 13, 23], fill=(96, 70, 44))
d.rectangle([3, 3, 21, 14], fill=(134, 98, 58), outline=(70, 50, 30))
d.rectangle([6, 6, 18, 8], fill=(70, 50, 30))
d.rectangle([6, 10, 15, 12], fill=(70, 50, 30))
sg.save('godot/assets/sign.png')

# Le Gardien Éteint (grande statue-golem, lanterne de poitrine morte) 32x44
g, d = new_sprite(32, 44)
d.rectangle([8, 14, 24, 40], fill=(52, 46, 66), outline=(34, 30, 46))      # torse pierre
d.rectangle([4, 18, 10, 34], fill=(46, 40, 58), outline=(34, 30, 46))      # bras G
d.rectangle([22, 18, 28, 34], fill=(46, 40, 58), outline=(34, 30, 46))     # bras D
d.rectangle([11, 38, 15, 43], fill=(40, 35, 52))
d.rectangle([17, 38, 21, 43], fill=(40, 35, 52))
d.rectangle([10, 2, 22, 16], fill=(58, 52, 74), outline=(34, 30, 46))      # tête
d.rectangle([13, 7, 15, 9], fill=(16, 14, 24)); d.rectangle([19, 7, 21, 9], fill=(16, 14, 24))
d.ellipse([12, 22, 20, 30], fill=(38, 34, 48))                              # lanterne morte
d.rectangle([15, 25, 17, 28], fill=(70, 64, 84))                            # braise éteinte
d.line([(10, 16), (16, 20), (22, 16)], fill=(88, 80, 104), width=1)         # fissure
for k, (mx, my) in enumerate([(9, 33), (23, 21), (14, 40)]):
    d.rectangle([mx, my, mx + 2, my + 1], fill=(80, 120, 96))               # mousse
g.save('godot/assets/gardien.png')

# Le Plongeon (bateau-lanterne rond, lanterne éteinte) 44x30
p, d = new_sprite(44, 30)
d.rectangle([6, 14, 38, 22], fill=(122, 95, 64), outline=(80, 60, 38))      # coque
d.rectangle([4, 18, 40, 24], fill=(96, 72, 46), outline=(80, 60, 38))       # fond
d.rectangle([14, 8, 30, 16], fill=(140, 108, 72), outline=(80, 60, 38))     # cabine
d.rectangle([19, 10, 24, 14], fill=(50, 70, 84))                            # hublot
d.rectangle([10, 5, 13, 12], fill=(90, 70, 46))                             # mât lanterne
d.rectangle([8, 3, 15, 7], fill=(70, 64, 84), outline=(50, 46, 60))         # lanterne éteinte
d.rectangle([11, 4, 12, 6], fill=(60, 56, 70))
d.line([(2, 22), (6, 26)], fill=(96, 72, 46), width=2)
p.save('godot/assets/plongeon.png')

# MALDUC, le Canard des Profondeurs (canard noir méchant, mini-boss) 30x24
md, d = new_sprite(30, 24)
d.ellipse([4, 8, 24, 20], fill=(24, 22, 34), outline=(12, 10, 20))        # corps noir
d.ellipse([18, 2, 28, 10], fill=(24, 22, 34), outline=(12, 10, 20))       # tête
d.polygon([(26, 4), (30, 6), (26, 8)], fill=(140, 60, 60))                # bec sombre
d.rectangle([21, 3, 23, 5], fill=(220, 60, 60))                           # œil rouge
d.rectangle([8, 11, 12, 14], fill=(60, 40, 90))                           # miasme violet
d.rectangle([14, 13, 18, 16], fill=(60, 40, 90))
d.polygon([(0, 12), (5, 14), (0, 16)], fill=(36, 32, 50))                 # queue
d.rectangle([10, 20, 13, 23], fill=(242, 158, 60)); d.rectangle([16, 20, 19, 23], fill=(242, 158, 60))
md.save('godot/assets/malded.png')

# ---------- PARTIE 2 : L'ABÎME LUMINEUX (carte 30x17 sous-marine) ----------
MW2, MH2 = 30, 17
MAP2 = [['#'] * MW2 for _ in range(MH2)]
for y in range(MH2):
    for x in range(MW2):
        MAP2[y][x] = '#' if (x < 2 or x > 27 or y < 2 or y > 14) else '.'
# ruines (solides)
for p in [(7,4),(8,4),(15,4),(16,4),(7,12),(8,12),(15,12),(16,12),(12,8)]:
    MAP2[p[1]][p[0]] = 'r'
# corail (solide)
for p in [(4,3),(5,3),(25,3),(4,13),(26,12),(11,10),(20,6)]:
    MAP2[p[1]][p[0]] = 'c'
# kelp lumineux (marchable)
for p in [(6,7),(6,9),(12,6),(13,11),(18,7),(19,10),(22,4),(9,13)]:
    MAP2[p[1]][p[0]] = 'k'
# méduses (marchable, lumière)
for p in [(9,5),(17,13),(13,8),(25,5),(21,10)]:
    MAP2[p[1]][p[0]] = 'j'
# sanctuaire de Marée-Basse (est) — anneau avec entrée à (21,8)
for y in range(5,12):
    for x in range(21,28):
        MAP2[y][x] = '#'
MAP2[8][21] = '.'
MAP2[8][24] = ','
# sable en damier
rows2 = []
for y in range(MH2):
    r = ''
    for x in range(MW2):
        ch = MAP2[y][x]
        if ch == '.' and (x + y) % 2:
            ch = ','
        r += ch
    rows2.append(r)
with open('godot/scripts/map2_data.gd', 'w') as f:
    f.write('class_name MapData2\n\nconst MW := %d\nconst MH := %d\n\n' % (MW2, MH2))
    f.write("# . sable · , sable(var) · # mur rocheux · r ruine · c corail · k kelp · j m\u00e9duse\nconst MAP := [\n")
    for r in rows2:
        f.write('\t"%s",\n' % r)
    f.write(']\n')
print('map2_data.gd OK')

# ---------- TILESET 2 (sous-marin, 8 tuiles 32px, 2 rangées) ----------
img2 = Image.new('RGBA', (T * 8, T * 2), (0, 0, 0, 0))
d = ImageDraw.Draw(img2)
def tile2(i, j):
    return (i * T, j * T, i * T + T - 1, j * T + T - 1)
# 0-1 sable (bleu sombre + points)
for i, (base, spot) in enumerate([((24, 34, 52), (34, 46, 66)), ((20, 30, 47), (30, 42, 62))]):
    rect(*(tile2(i, 0)), base)
    for k in range(7):
        x = (i * T + (k * 11) % 27, (k * 9) % 27)
        rect(x[0], x[1], x[0] + 2, x[1] + 1, spot)
# 2-3 mur rocheux
for i in (2, 3):
    rect(*(tile2(i, 0)), (10, 14, 26))
    rect(i * T, 0, i * T + T - 1, 5, (26, 34, 54))
    for k in range(4):
        rect(i * T + 2 + k * 8, 8 + (k % 2) * 10, i * T + 8 + k * 8, 14 + (k % 2) * 10, (16, 22, 38))
# 4 kelp lumineux
rect(*(tile2(4, 0)), (24, 34, 52))
d.arc([4*T+10, 4, 4*T+22, 26], 60, 250, fill=(84, 210, 190), width=3)
d.arc([4*T+14, 8, 4*T+24, 28], 200, 320, fill=(120, 240, 214), width=2)
# 5 méduse
rect(*(tile2(5, 0)), (24, 34, 52))
d.ellipse([5*T+10, 6, 5*T+22, 14], fill=(120, 200, 255), outline=(190, 235, 255))
d.line([(5*T+13, 14), (5*T+12, 24)], fill=(150, 215, 255), width=1)
d.line([(5*T+17, 14), (5*T+18, 25)], fill=(150, 215, 255), width=1)
d.line([(5*T+20, 13), (5*T+22, 22)], fill=(150, 215, 255), width=1)
# 6 ruine (pierre noyée)
rect(*(tile2(6, 0)), (30, 40, 58))
rect(6*T+6, 6, 6*T+26, 12, (44, 56, 78))
rect(6*T+6, 12, 6*T+10, 26, (44, 56, 78))
rect(6*T+22, 12, 6*T+26, 26, (44, 56, 78))
# 7 corail
rect(*(tile2(7, 0)), (20, 30, 47))
d.polygon([(7*T+16, 6), (7*T+22, 20), (7*T+16, 26), (7*T+10, 20)], fill=(232, 96, 120), outline=(255, 150, 170))
d.polygon([(7*T+7, 14), (7*T+12, 22), (7*T+7, 26)], fill=(200, 76, 104))
d.polygon([(7*T+25, 14), (7*T+20, 22), (7*T+25, 26)], fill=(200, 76, 104))
img2.save('godot/assets/tileset2.png')
print('tileset2.png OK')

# ---------- SPRITES PARTIE 2 ----------
# Princesse Thalassa (endormie/réveillée) 24x32
th, d = new_sprite(24, 32)
d.rectangle([6, 14, 18, 30], fill=(70, 160, 170), outline=(46, 110, 120))   # robe marée
d.rectangle([6, 14, 9, 30], fill=(52, 124, 134))
d.ellipse([6, 2, 18, 14], fill=(226, 238, 236))                             # visage pâle
d.rectangle([5, 1, 19, 6], fill=(120, 226, 214))                            # chevelure turquoise
d.rectangle([6, 5, 8, 12], fill=(120, 226, 214)); d.rectangle([16, 5, 18, 12], fill=(120, 226, 214))
d.ellipse([15, 8, 17, 10], fill=(70, 160, 190))                             # diadème
d.rectangle([20, 18, 23, 25], fill=(190, 240, 250), outline=(140, 210, 220))  # perle
th.save('godot/assets/thalassa.png')

# Anguille des Ruines 26x20
eel, d = new_sprite(26, 20)
d.arc([0, 4, 26, 28], 200, 330, fill=(60, 130, 140), width=4)
d.ellipse([18, 4, 25, 11], fill=(74, 150, 160), outline=(40, 90, 100))
d.rectangle([20, 6, 22, 8], fill=(250, 220, 90))
d.rectangle([16, 10, 18, 12], fill=(120, 240, 214))                          # décharge
eel.save('godot/assets/anguile.png')

# Rôdeur-Corail 24x26
ro, d = new_sprite(24, 26)
d.ellipse([5, 10, 19, 22], fill=(200, 76, 104), outline=(140, 50, 74))
d.polygon([(9, 4), (12, 12), (6, 12)], fill=(232, 96, 120))
d.polygon([(15, 4), (18, 12), (12, 12)], fill=(232, 96, 120))
d.rectangle([11, 12, 13, 14], fill=(255, 170, 190)); d.rectangle([15, 11, 17, 13], fill=(255, 170, 190))
d.rectangle([7, 21, 10, 25], fill=(140, 50, 74)); d.rectangle([14, 21, 17, 25], fill=(140, 50, 74))
ro.save('godot/assets/rodeur.png')

# ---------- EFFETS : brume, vignette, poussière ----------
# brume douce 256
F = 256
fog = Image.new('RGBA', (F, F), (0, 0, 0, 0))
fpx = fog.load()
for y in range(F):
    for x in range(F):
        r = math.hypot(x - F/2, y - F/2) / (F/2)
        a = max(0.0, 1.0 - r) ** 2.4
        fpx[x, y] = (150, 190, 230, int(255 * a * 0.55))
fog.save('godot/assets/fog.png')

# vignette 512 (bords sombres)
V = 512
vin = Image.new('RGBA', (V, V), (0, 0, 0, 0))
vpx = vin.load()
for y in range(V):
    for x in range(V):
        r = math.hypot(x - V/2, y - V/2) / (V/2)
        a = 0.0 if r < 0.62 else min(0.55, (r - 0.62) / 0.38) * 0.55
        vpx[x, y] = (4, 5, 12, int(255 * a))
vin.save('godot/assets/vignette.png')

# point de poussière lumineuse 4x4
du = Image.new('RGBA', (4, 4), (0, 0, 0, 0))
dp = du.load()
for y in range(4):
    for x in range(4):
        rr = math.hypot(x - 1.5, y - 1.5) / 2.1
        a = max(0.0, 1.0 - rr)
        dp[x, y] = (255, 240, 200, int(255 * a))
du.save('godot/assets/dust.png')

print('sprites & effets P2 OK')

print('sprites entités OK')
