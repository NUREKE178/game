"""Optional image checks; run with Pillow installed. Not a visual-playtest."""
from PIL import Image, ImageChops
from pathlib import Path
root = Path(__file__).resolve().parents[2] / 'assets' / 'affinix'
sheet = Image.open(root / 'chill_boy_illustrated.png').convert('RGBA')
assert sheet.size == (768, 3584)
for state in range(7):
    for direction in range(4):
        frames = [sheet.crop((i*96, (state*4+direction)*128, (i+1)*96,
                              (state*4+direction+1)*128)) for i in range(8)]
        assert all(frame.getbbox() for frame in frames)
        assert any(ImageChops.difference(frames[0], f).getbbox() for f in frames[1:])
for item in ['wood','stone','branch','berry','mushroom','fish','axe','pickaxe','rod','lantern']:
    img = Image.open(root / f'item_{item}.png').convert('RGBA')
    assert img.size == (64,64) and img.getchannel('A').getextrema()[0] == 0
pixel_sheet = Image.open(root / 'moss/chill_boy.png').convert('RGBA')
assert pixel_sheet.size == (256, 1204)
assert set(pixel_sheet.getchannel('A').tobytes()) <= {0, 255}
for state in range(7):
    for direction in range(4):
        frames = [pixel_sheet.crop((i*32, (state*4+direction)*43, (i+1)*32,
                                    (state*4+direction+1)*43)) for i in range(8)]
        assert all(frame.getbbox() for frame in frames)
        assert any(ImageChops.difference(frames[0], f).getbbox() for f in frames[1:])
for path in (root / 'moss').glob('item_*.png'):
    im = Image.open(path).convert('RGBA')
    assert im.size == (32, 32) and set(im.getchannel('A').tobytes()) <= {0, 255}
print('Character state frames and item artwork: dimensions, transparency and variation OK.')
