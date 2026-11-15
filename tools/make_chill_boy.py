"""Original AFFINIX character and UI item drawings; requires Pillow.

Character frames are constructed from independently posed limbs, not a rotated
or scaled old sprite. Each view has its own face, hair, hood and backpack.
"""
from PIL import Image, ImageDraw
from pathlib import Path
from math import sin, pi
P=Path(__file__).resolve().parents[1]/'assets/affinix'; P.mkdir(parents=True,exist_ok=True)
S=3
class Pen:
 def __init__(self,w,h): self.im=Image.new('RGBA',(w*S,h*S));self.d=ImageDraw.Draw(self.im)
 def points(self,p): return [(round(x*S),round(y*S)) for x,y in p]
 def poly(self,p,fill,outline=None,width=1):
  self.d.polygon(self.points(p),fill=fill)
  if outline: self.d.line(self.points(p+[p[0]]),fill=outline,width=int(width*S),joint='curve')
 def line(self,p,fill,width=1): self.d.line(self.points(p),fill=fill,width=int(width*S),joint='curve')
 def ellipse(self,box,fill,outline=None,width=1): self.d.ellipse(tuple(round(v*S) for v in box),fill,outline,width=int(width*S))
 def round(self,box,r,fill,outline=None,width=1): self.d.rounded_rectangle(tuple(round(v*S) for v in box),r*S,fill,outline,width=int(width*S))
 def result(self,w,h): return self.im.resize((w,h),Image.Resampling.LANCZOS)
OUT='#293b33'; DEEP='#344c3c'; HOOD='#557459'; SHADE='#45634b'; HILITE='#769277'; PANTS='#56676d'; PANTSD='#3b5056'; SKIN='#e8b997'; SKIN_D='#bd876c'; HAIR='#513b30'; HIGHLIGHT='#80604b'; CREAM='#efe6ce'; BAG='#a48861'
STATES=['idle','walk','run','gather','chop','fish','interact']; frames=8; W,H=96,128
sheet=Image.new('RGBA',(W*frames,H*len(STATES)*4))
for si,state in enumerate(STATES):
 for direction in range(4):
  for frame in range(frames):
   p=Pen(W,H); phase=2*pi*frame/frames
   stride=(sin(phase)*(7 if state=='walk' else 11 if state=='run' else 0))
   bob=(0.8*(1+sin(phase)) if state=='idle' else 1.2*abs(sin(phase)) if state in ('walk','run') else 0)
   lean=(3 if state=='run' else 2 if state in ('gather','chop','interact') and frame in (2,3,4) else 0)
   if direction == 2: lean = -lean
   reach=sin(pi*frame/7) if state in ('gather','chop','interact') else 0
   if state=='fish':reach=0.4+0.12*sin(phase)
   side=direction in (2,3); faceleft=direction==2
   # Physically separate legs and independently planted shoes.
   if not side:
    for x,step in [(37,stride),(52,-stride)]:
     foot=117-max(0,step)*.32
     p.poly([(x-6,78+bob),(x+6,78+bob),(x+5+step*.35,foot-5),(x-6+step*.35,foot-5)],PANTS,OUT,1.5)
     p.line([(x-3,87+bob),(x-1+step*.35,foot-9)],PANTSD,1)
     p.round((x-8+step*.35,foot-7,x+7+step*.35,foot+2),3,CREAM,OUT,1)
     p.line([(x-6+step*.35,foot-1),(x+5+step*.35,foot-1)],'#9a9b8e',1)
   else:
    for x,step,col in [(43,-stride,PANTSD),(51,stride,PANTS)]:
     foot=117-max(0,step)*.35; shift=step*.65
     p.poly([(x-6,78+bob),(x+5,78+bob),(x+5+shift,foot-5),(x-5+shift,foot-5)],col,OUT,1.5)
     toe=-4 if faceleft else 4
     p.round((x-7+shift+toe,foot-7,x+8+shift+toe,foot+2),3,CREAM,OUT,1)
     p.line([(x-5+shift+toe,foot-1),(x+6+shift+toe,foot-1)],'#9a9b8e',1)
   # The backpack sits behind the body, visible on the back and side.
   if side:
    bx=57 if faceleft else 22
    p.round((bx,48+bob,bx+17,76+bob),5,BAG,OUT,2)
    p.round((bx+3,59+bob,bx+14,72+bob),3,'#ba9d73',OUT,1)
   # Hood and oversized body, shaded with seams and pockets.
   p.round((26+lean,37+bob,70+lean,63+bob),12,DEEP,OUT,2)
   p.poly([(30+lean,49+bob),(22+lean,54+bob),(24+lean,79+bob),(29+lean,88+bob),(66+lean,88+bob),(72+lean,79+bob),(73+lean,55+bob),(65+lean,49+bob)],HOOD,OUT,2)
   p.poly([(27+lean,76+bob),(31+lean,84+bob),(65+lean,84+bob),(69+lean,76+bob),(67+lean,88+bob),(29+lean,88+bob)],SHADE)
   p.line([(29+lean,83+bob),(67+lean,83+bob)],HILITE,1)
   if direction==1:
    p.round((34+lean,53+bob,62+lean,81+bob),6,BAG,OUT,2)
    p.round((38+lean,64+bob,58+lean,78+bob),3,'#b99a70',OUT,1)
    p.line([(40+lean,66+bob),(56+lean,66+bob)],'#e0cda4',1)
   elif direction==0:
    p.line([(33+lean,50+bob),(36+lean,70+bob)],BAG,3);p.line([(63+lean,50+bob),(60+lean,70+bob)],BAG,3)
    p.line([(43+lean,53+bob),(43+lean,64+bob)],CREAM,1);p.line([(52+lean,53+bob),(52+lean,64+bob)],CREAM,1)
    p.poly([(38+lean,71+bob),(57+lean,71+bob),(60+lean,80+bob),(35+lean,80+bob)],SHADE,OUT,1)
   else:
    bx=59 if faceleft else 32
    p.line([(bx+lean,52+bob),(bx+lean,74+bob)],BAG,3)
   # Arms swing opposite the legs; action arm reaches toward an object.
   swing=stride*.5
   left_end=(25+lean-swing,75+bob+swing*.35)
   right_end=(71+lean+swing,75+bob-swing*.35)
   if state in ('gather','chop','fish','interact'):
    if direction==2:left_end=(19+lean-9*reach,70+bob-14*reach)
    else:right_end=(76+lean+8*reach,70+bob-14*reach)
   for shoulder,end in [((28+lean,56+bob),left_end),((68+lean,56+bob),right_end)]:
    p.line([shoulder,((shoulder[0]+end[0])/2,(shoulder[1]+end[1])/2+2),end],OUT,9)
    p.line([shoulder,((shoulder[0]+end[0])/2,(shoulder[1]+end[1])/2+2),end],HOOD,6)
    p.ellipse((end[0]-3,end[1]-2,end[0]+3,end[1]+4),SKIN,OUT,1)
   hand=left_end if direction==2 else right_end
   if state=='chop':
    tip=max(4,min(92,hand[0]+(-8 if faceleft else 8)))
    p.line([(hand[0],hand[1]),(tip,hand[1]-15)],'#91734e',3)
    p.poly([(max(2,tip-4),hand[1]-19),(min(94,tip+4),hand[1]-18),(min(94,tip+3),hand[1]-12)],'#b6c7b7',OUT,1)
   if state=='fish':
    tip=max(3,min(92,hand[0]+(-9 if faceleft else 9)))
    p.line([(hand[0],hand[1]),(tip,hand[1]-23)],'#b08d62',2)
    p.line([(tip,hand[1]-23),(max(2,min(94,tip+(-2 if faceleft else 2))),hand[1]-1)],'#dedfc7',1)
   # Neck and unique directional heads at identical proportions.
   p.round((42+lean,37+bob,54+lean,48+bob),4,SKIN,OUT,1)
   p.ellipse((28+lean,12+bob,68+lean,51+bob),HAIR,OUT,2)
   if direction==0:
    p.round((33+lean,22+bob,63+lean,48+bob),9,SKIN,OUT,1)
    p.ellipse((36+lean,29+bob,41+lean,34+bob),OUT);p.ellipse((55+lean,29+bob,60+lean,34+bob),OUT)
    p.ellipse((37+lean,29+bob,39+lean,31+bob),CREAM);p.ellipse((56+lean,29+bob,58+lean,31+bob),CREAM)
    p.line([(45+lean,41+bob),(48+lean,42+bob),(51+lean,41+bob)],SKIN_D,1)
    p.poly([(30+lean,29+bob),(29+lean,19+bob),(36+lean,12+bob),(43+lean,14+bob),(51+lean,10+bob),(59+lean,14+bob),(67+lean,20+bob),(64+lean,27+bob),(57+lean,22+bob),(53+lean,18+bob),(47+lean,24+bob),(39+lean,22+bob)],HAIR,OUT,1)
   elif direction==1:
    p.ellipse((30+lean,13+bob,66+lean,47+bob),HAIR,OUT,1)
    p.line([(36+lean,25+bob),(39+lean,37+bob),(48+lean,42+bob)],HIGHLIGHT,2)
   else:
    if faceleft:
     p.round((31+lean,23+bob,59+lean,48+bob),8,SKIN,OUT,1)
     p.ellipse((34+lean,30+bob,38+lean,34+bob),OUT)
     p.poly([(29+lean,29+bob),(30+lean,19+bob),(39+lean,13+bob),(52+lean,13+bob),(65+lean,21+bob),(62+lean,40+bob),(55+lean,43+bob),(54+lean,26+bob),(46+lean,20+bob),(39+lean,27+bob)],HAIR,OUT,1)
    else:
     p.round((37+lean,23+bob,65+lean,48+bob),8,SKIN,OUT,1)
     p.ellipse((58+lean,30+bob,62+lean,34+bob),OUT)
     p.poly([(67+lean,29+bob),(66+lean,19+bob),(57+lean,13+bob),(44+lean,13+bob),(31+lean,21+bob),(34+lean,40+bob),(41+lean,43+bob),(42+lean,26+bob),(50+lean,20+bob),(57+lean,27+bob)],HAIR,OUT,1)
   p.line([(35+lean,19+bob),(42+lean,15+bob),(50+lean,16+bob)],HIGHLIGHT,2)
   p.poly([(37+lean,15+bob),(40+lean,8+bob),(44+lean,14+bob),(49+lean,8+bob),(54+lean,15+bob)],HAIR,OUT,1)
   image=p.result(W,H)
   sheet.alpha_composite(image,(frame*W,(si*4+direction)*H))
   if si==0 and frame==0:image.save(P/('chill_'+['front','back','left','right'][direction]+'.png'))
sheet.save(P/'chill_boy_illustrated.png')
print('Wrote original 96×128 character frames')
# Illustrated inventory icons share an outline, warm highlight and transparent background.
icons=['wood','stone','branch','leaves','berry','mushroom','herb','fish','crystal','mineral','meal','axe','pickaxe','rod','lantern','backpack']
for name in icons:
 p=Pen(64,64);o='#35453a';cream='#e9dfc8';brown='#927352';lite='#cfaa78';green='#678766';red='#d77970'
 if name=='wood':
  p.round((10,25,54,43),6,brown,o,2);p.ellipse((8,25,24,43),lite,o,2);p.ellipse((12,29,20,39),'#a9865c');p.line([(25,30),(49,30)],lite,2);p.line([(27,38),(45,38)],'#6c573d',2)
 elif name=='stone':
  p.poly([(9,42),(14,25),(28,17),(45,23),(55,38),(48,48),(21,49)],'#97a7a1',o,2);p.poly([(15,39),(23,26),(33,22),(44,27),(47,34),(31,33)],'#bbc8bd');p.line([(25,42),(43,42)],'#6e847e',2)
 elif name=='branch':
  p.line([(14,48),(47,16)],o,9);p.line([(14,48),(47,16)],brown,6);p.line([(29,33),(23,23)],brown,4);p.ellipse((20,18,25,25),green,o,1)
 elif name=='leaves':
  p.ellipse((10,20,37,45),'#77976e',o,2);p.ellipse((27,15,54,40),'#9bb68a',o,2);p.line([(16,41),(43,22)],'#536f54',2)
 elif name=='berry':
  p.line([(31,27),(35,15)],green,4);p.ellipse((15,27,35,47),red,o,2);p.ellipse((29,25,50,46),'#bc6663',o,2);p.ellipse((20,30,25,35),'#f4b0a3');p.ellipse((34,29,39,34),'#e8a395');p.poly([(31,25),(23,19),(29,18),(35,22),(39,17),(42,19),(39,26)],green,o,1)
 elif name=='mushroom':
  p.round((27,29,39,50),4,cream,o,2);p.poly([(12,31),(15,23),(23,16),(31,14),(42,17),(49,24),(52,31),(47,35),(18,35)],'#c47e69',o,2);p.ellipse((22,21,27,25),cream);p.ellipse((37,20,42,24),cream)
 elif name=='herb':
  p.line([(31,51),(32,19)],'#526f53',3);p.ellipse((13,22,31,38),green,o,1);p.ellipse((31,18,50,34),'#91af80',o,1);p.ellipse((27,12,37,22),cream,o,1)
 elif name=='fish':
  p.poly([(14,31),(6,21),(7,43),(15,35)],'#719ca1',o,2);p.ellipse((13,20,54,44),'#88b2b1',o,2);p.poly([(27,22),(33,15),(39,22)],'#6d9497',o,1);p.line([(29,24),(25,31),(29,40)],'#547e82',2);p.ellipse((44,26,48,30),o)
 elif name in ('crystal','mineral'):
  c='#9cc1c9' if name=='crystal' else '#a7a297';p.poly([(14,47),(19,23),(30,13),(47,22),(52,45),(37,51)],c,o,2);p.poly([(19,24),(30,15),(31,38),(16,44)],'#d8e4d9');p.line([(31,16),(31,38),(47,23)],'#769da0',2)
 elif name=='meal':
  p.ellipse((10,31,54,50),'#9d7958',o,2);p.poly([(11,31),(53,31),(48,44),(16,44)],brown,o,2);p.ellipse((11,25,53,38),'#edcc91',o,2);p.ellipse((20,26,27,31),green);p.ellipse((37,28,43,32),red)
 elif name in ('axe','pickaxe','rod'):
  p.line([(18,51),(44,17)],o,8);p.line([(18,51),(44,17)],brown,5)
  if name=='axe':p.poly([(37,17),(47,10),(54,13),(51,25),(41,28),(36,23)],'#b5c9c0',o,2)
  elif name=='pickaxe':p.poly([(30,20),(41,13),(52,13),(57,20),(48,18),(42,21),(37,26)],'#a9beb4',o,2)
  else:p.line([(44,17),(52,11),(54,36)],'#e0d7be',1);p.ellipse((52,35,56,39),red,o,1)
 elif name=='lantern':
  p.round((19,18,45,51),5,brown,o,2);p.round((24,24,40,44),3,'#f0cc7d',o,1);p.ellipse((28,27,36,39),'#fff0b4');p.line([(24,17),(26,11),(38,11),(40,17)],o,3)
 else:
  p.round((15,16,49,51),8,BAG,o,2);p.round((19,31,45,48),5,'#c3a377',o,2);p.line([(23,21),(41,21)],cream,2);p.line([(30,35),(34,35)],cream,2)
 p.result(64,64).save(P/('item_'+name+'.png'))
print('Wrote illustrated item icons')
