"""AFFINIX Moss & Ember pixel family; Pillow is needed to regenerate.

Every asset is drawn at its native pixel size with the art-bible palette. No
external artwork is used in this family; the character starts from the existing
original multi-pose Chill Boy sheet and is reduced to a shared pixel grid.
"""
from pathlib import Path
from PIL import Image, ImageDraw
from random import Random
P=Path(__file__).resolve().parents[1]/'assets/affinix'; O=P/'moss'; O.mkdir(parents=True, exist_ok=True)
ink='#30463d'; dark='#395e4a'; mid='#4d7455'; leaf='#638b62'; light='#91ad79'; wood='#8a6c4e'; woodhi='#b59569'; sand='#d2c5a0'; warm='#c98269'; cream='#e9dfbf'; slate='#899b8e'
terrains=[('grass','#799970','#87a77a','#668b65'),('autumn','#a99b74','#bca982','#8f8865'),('village','#9a9f7b','#acb08d','#828b6c'),('cave','#677f79','#7e9186','#586f69'),('mountain','#8b9b89','#a1af98','#748b7e'),('sand',sand,'#e4d8b6','#b7a883'),('dirt','#ad9b76','#c3b18a','#988765'),('water','#6e9b9b','#88b0a7','#5d898b'),('stone',slate,'#a5b3a0','#75897e'),('forest_floor','#6c8b65','#7b9b71','#57775a')]
atlas=Image.new('RGBA',(320,160)); lake=Image.new('RGBA',(80,8))
for row,(name,base,hi,lo) in enumerate(terrains):
 for col in range(1,20):
  mask=15 if col>=16 else col
  tile=Image.new('RGBA',(16,16)); px=tile.load()
  for y in range(16):
   for x in range(16):
    u=(x+.5)/16; v=(y+.5)/16
    if (1-u)*(1-v)*bool(mask&1)+u*(1-v)*bool(mask&2)+u*v*bool(mask&4)+(1-u)*v*bool(mask&8)>=.5: px[x,y]=Image.new('RGB',(1,1),base).getpixel((0,0))+(255,)
  # Details are inset so variants never create visible seams.
  d=ImageDraw.Draw(tile); rng=Random(row*127+(col if col>=16 else 0)+41)
  details=Image.new('RGBA',(16,16)); q=ImageDraw.Draw(details)
  for i in range(2):
   x=rng.randrange(3,12); y=rng.randrange(4,12)
   if name in ('grass','autumn','village','mountain','forest_floor'):
    q.line([(x,y),(x+1,y-2)],fill=lo); q.point((x+2,y-1),fill=hi)
   elif name=='water': q.line([(x,y),(x+3,y)],fill=hi)
   else: q.line([(x,y),(x+2,y)],fill=lo); q.point((x+1,y-1),fill=hi)
  details.putalpha(Image.composite(details.getchannel('A'),Image.new('L',(16,16)),tile.getchannel('A')))
  tile.alpha_composite(details); atlas.alpha_composite(tile,(col*16,row*16))
  if row in (5,7):
   sm=Image.new('RGBA',(4,4)); pp=sm.load(); rgb=Image.new('RGB',(1,1),base).getpixel((0,0))
   for y in range(4):
    for x in range(4):
     u=(x+.5)/4;v=(y+.5)/4
     if (1-u)*(1-v)*bool(mask&1)+u*(1-v)*bool(mask&2)+u*v*bool(mask&4)+(1-u)*v*bool(mask&8)>=.5: pp[x,y]=rgb+(255,)
   lake.alpha_composite(sm,(col*4,0 if row==5 else 4))
atlas.save(O/'terrain.png');lake.save(O/'lake_edges.png')

def canvas(size):
 im=Image.new('RGBA',size); return im,ImageDraw.Draw(im)
def save(im,name): im.save(O/(name+'.png'))
def polygon(d, pts, fill, out=ink): d.polygon(pts,fill=fill,outline=out)
def tree(name,pine=False,autumn=False,small=False):
 w,h=(40,54) if small else (56,72); im,d=canvas((w,h)); cx=w//2
 scale=w/56
 def coords(points): return [(round(x*scale),round(y*h/72)) for x,y in points]
 foliage=('#a68456','#c4a070','#dfc590') if autumn else (dark,leaf,light)
 polygon(d,coords([(24,47),(33,47),(32,66),(36,68),(36,70),(20,70),(20,68),(24,65)]),wood)
 d.line(coords([(27,49),(27,65),(24,68)]),fill=woodhi,width=1)
 d.line(coords([(32,57),(32,65),(34,68)]),fill='#624d3d')
 if pine:
  polygon(d,coords([(28,2),(19,13),(21,13),(13,24),(17,24),(8,36),(13,36),(5,48),(12,52),(43,52),(51,48),(43,36),(48,36),(39,24),(43,24),(34,13),(37,13)]),foliage[0])
  polygon(d,coords([(28,5),(20,16),(25,14),(15,28),(23,24),(12,42),(18,40),(11,48),(24,46),(28,40)]),foliage[1],foliage[1])
  for pts in [[(20,23),(24,20),(26,20)],[(13,39),(18,35),(22,34)],[(31,32),(37,34),(40,38)],[(17,46),(22,44),(26,44)]]:d.line(coords(pts),fill=foliage[2],width=1)
 else:
  polygon(d,coords([(5,29),(7,22),(12,19),(12,13),(19,10),(22,6),(31,5),(36,8),(43,8),(45,13),(50,16),(50,22),(53,26),(52,36),(47,40),(43,44),(34,44),(29,47),(22,44),(14,44),(10,40),(5,38)]),foliage[0])
  polygon(d,coords([(8,28),(11,22),(17,20),(17,14),(23,12),(26,8),(32,9),(35,12),(42,11),(44,17),(48,19),(48,24),(45,28),(40,27),(37,32),(29,31),(26,35),(20,32),(16,35),(10,33)]),foliage[1],foliage[1])
  for pts in [[(12,26),(15,23),(20,23)],[(22,15),(25,12),(30,12)],[(34,17),(39,15),(42,18)],[(14,33),(18,31),(22,32)],[(30,27),(34,25),(38,27)],[(40,37),(45,35),(47,32)]]:d.line(coords(pts),fill=foliage[2],width=1)
 save(im,name)
tree('tree');tree('tree_small',small=True);tree('pine',pine=True);tree('pine_small',pine=True,small=True);tree('golden_tree',autumn=True)
# Small props share the exact ink and light direction.
im,d=canvas((24,18));polygon(d,[(1,13),(3,7),(9,3),(16,3),(22,8),(22,14),(18,16),(6,16)],slate);polygon(d,[(3,10),(5,6),(10,4),(15,4),(18,7),(14,9)],'#b0bfab','#b0bfab');d.line([(8,13),(14,14),(20,12)],fill='#70877a');save(im,'rock')
im,d=canvas((24,18));polygon(d,[(2,14),(2,9),(5,8),(6,4),(10,5),(12,2),(16,4),(19,4),(20,8),(22,9),(21,15),(16,16),(6,16)],dark);polygon(d,[(4,9),(7,6),(10,7),(13,4),(16,6),(19,6),(20,10),(17,12),(13,10),(10,12),(7,10)],leaf,leaf);d.line([(6,8),(8,7),(10,8)],fill=light);d.rectangle((8,11,9,12),fill=warm);d.rectangle((16,9,17,10),fill=warm);d.point((15,9),fill=cream);save(im,'berry_bush')
im,d=canvas((16,16));d.rectangle((7,8,10,14),fill=cream,outline=ink);polygon(d,[(2,9),(3,6),(6,3),(10,3),(13,5),(14,9)],warm);d.line([(4,7),(6,5),(9,5)],fill='#e2ad8a');d.point((11,7),fill=cream);save(im,'mushroom')
im,d=canvas((16,16));polygon(d,[(2,9),(4,7),(13,9),(14,11),(12,13),(3,11)],wood);d.line([(5,8),(12,10)],fill=woodhi);d.point((3,10),fill=cream);save(im,'fallen_log')
im,d=canvas((16,16));d.line([(8,14),(8,5)],fill=dark);polygon(d,[(8,11),(3,9),(4,6),(8,8)],leaf,dark);polygon(d,[(8,9),(12,5),(14,6),(12,9)],light,dark);d.rectangle((7,3,9,5),fill=cream);save(im,'herb')
im,d=canvas((16,16));polygon(d,[(2,11),(5,8),(8,9),(10,7),(14,10),(11,13),(7,11),(5,13)],'#ad986a',wood);d.line([(4,10),(7,11)],fill=cream);save(im,'leaf_pile')
for i in range(3):
 im,d=canvas((16,20));d.line([(5,19),(4,6+i)],fill=dark);d.line([(9,19),(10,4+i)],fill=leaf);d.line([(12,19),(13,10)],fill=light);d.rectangle((3,4+i,5,7+i),fill=wood);d.rectangle((9,2+i,11,5+i),fill=wood);save(im,'reeds_'+str(i))
for name,c in [('wildflower_cream',cream),('wildflower_pink',warm),('wildflower_blue','#9bbaba'),('grass_tuft',light)]:
 im,d=canvas((16,18));d.line([(8,16),(8,7)],fill=dark);d.line([(8,14),(4,11)],fill=leaf);d.line([(8,13),(12,10)],fill=leaf)
 if name!='grass_tuft':
  d.rectangle((6,5,10,8),fill=c);d.point((8,6),fill=woodhi)
 else:d.line([(4,14),(3,9)],fill=leaf);d.line([(11,15),(13,8)],fill=mid)
 save(im,name)
# Frame-by-frame native-pixel conversion, retaining all 224 separately drawn poses.
src=Image.open(P/'chill_boy_illustrated.png').convert('RGBA'); dst=Image.new('RGBA',(256,1204))
palette=[ink,dark,mid,leaf,light,wood,woodhi,cream,'#536a6b','#3d5556','#ede4d0','#e8b997','#bd876c','#513b30','#80604b','#a48861','#b99a70']
colors=[tuple(bytes.fromhex(c[1:])) for c in palette]
for row in range(28):
 for f in range(8):
  im=src.crop((f*96,row*128,(f+1)*96,(row+1)*128)).resize((32,43),Image.Resampling.NEAREST)
  data=[]
  for r,g,b,a in zip(*[iter(im.tobytes())]*4):
   if a<128:data.append((0,0,0,0));continue
   best=min(colors,key=lambda q:(r-q[0])**2+(g-q[1])**2+(b-q[2])**2)
   data.append((*best,255))
  im.putdata(data); dst.alpha_composite(im,(f*32,row*43))
dst.save(O/'chill_boy.png')
print('Created Moss & Ember native-pixel family')
# Inventory art uses the same ink and palette at 32px, not vector-sized smooth art.
for srcfile in sorted(P.glob('item_*.png')):
 im=Image.open(srcfile).convert('RGBA').resize((32,32),Image.Resampling.NEAREST)
 pixels=[]
 for r,g,b,a in zip(*[iter(im.tobytes())]*4):
  if a<128:pixels.append((0,0,0,0));continue
  best=min(colors,key=lambda q:(r-q[0])**2+(g-q[1])**2+(b-q[2])**2)
  pixels.append((*best,255))
 im.putdata(pixels); im.save(O/srcfile.name)
# A single composed title backdrop built from the in-game family at native pixel scale.
# It is a scene illustration, not a screenshot or a representation of gameplay.
back=Image.new('RGBA',(640,360),'#799970'); d=ImageDraw.Draw(back)
d.polygon([(0,218),(95,206),(161,219),(224,210),(299,194),(370,205),(437,225),(521,212),(640,224),(640,259),(520,246),(438,258),(365,239),(303,227),(224,243),(166,253),(91,239),(0,251)],fill='#ad9b76')
d.polygon([(410,44),(455,31),(521,34),(573,48),(606,72),(622,100),(610,123),(585,137),(540,145),(489,143),(451,131),(420,113),(405,89)],fill=sand)
d.polygon([(418,53),(459,41),(518,43),(567,57),(596,77),(610,98),(599,116),(578,128),(538,135),(490,133),(454,121),(430,105),(417,86)],fill='#6e9b9b')
for x,y in [(451,73),(498,56),(548,90),(477,108),(560,119),(438,96),(584,96)]: d.line([(x,y),(x+11,y)],fill='#88b0a7',width=1)
# Rows of ground markers form soft paths and meadow patches, rather than noise.
for x,y in [(168,267),(191,285),(318,256),(373,283),(397,177),(458,161),(342,96),(245,159),(130,175),(583,181),(610,268),(471,278)]:
 back.alpha_composite(Image.open(O/'grass_tuft.png'),(x,y))
# Ordered by ground y for natural occlusion.
placements=[('pine',8,76),('tree',39,95),('tree_small',68,70),('pine_small',101,91),
 ('tree',222,46),('pine',269,65),('tree_small',303,92),('pine_small',340,61),
 ('tree',562,28),('pine_small',601,45),('tree_small',582,79),
 ('tree_small',18,168),('pine_small',44,179),('tree',601,158),('tree_small',566,179),
 ('berry_bush',390,159),('rock',404,154),('fallen_log',358,151),('mushroom',336,151),
 ('reeds_0',435,111),('reeds_1',449,116),('reeds_2',583,112),
 ('wildflower_cream',521,176),('wildflower_pink',534,179),('wildflower_cream',540,174),
 ('tree',7,259),('pine_small',47,283),('tree_small',76,264),('pine_small',101,305),
 ('tree',236,284),('tree_small',269,276),('pine',309,298),('tree_small',393,293),
 ('tree',536,266),('pine_small',577,280),('tree_small',605,255)]
for name,x,y in sorted(placements,key=lambda p:p[2]+Image.open(O/(p[0]+'.png')).height):
 back.alpha_composite(Image.open(O/(name+'.png')),(x,y))
back.convert('RGB').save(O/'title.png')
print('Created coordinated pixel inventory and title scene')
