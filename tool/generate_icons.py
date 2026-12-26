"""Regenerate EXIT RUSH launcher icons (fresh clones lack PNG binaries).
Run: python tool/generate_icons.py   (needs Pillow: pip install pillow)
"""
from PIL import Image, ImageDraw
import os
ROOT = os.path.join(os.path.dirname(__file__), '..', 'android', 'app', 'src', 'main', 'res')
def icon(size, transparent=False):
    img = Image.new('RGBA', (size, size), (0,0,0,0) if transparent else (7,29,28,255))
    d = ImageDraw.Draw(img)
    s = (size*0.72/1024) if transparent else size/1024
    o = size*0.14 if transparent else 0
    P = lambda x,y: (o+x*s, o+y*s)
    green, pink = (66,255,155,255), (255,77,145,255)
    d.line([P(220,800),P(220,560),P(480,560),P(480,330),P(760,330)], fill=green, width=max(2,int(38*s)), joint='curve')
    d.polygon([P(760,255),P(880,330),P(760,405)], fill=green)
    d.line([P(300,860),P(620,860),P(620,640)], fill=pink, width=max(2,int(30*s)), joint='curve')
    d.polygon([P(565,640),P(620,545),P(675,640)], fill=pink)
    d.ellipse([P(150,130),P(330,350)], fill=pink)
    return img
for den, size in [('mdpi',48),('hdpi',72),('xhdpi',96),('xxhdpi',144),('xxxhdpi',192)]:
    folder = os.path.join(ROOT, f'mipmap-{den}'); os.makedirs(folder, exist_ok=True)
    icon(size).convert('RGB').save(os.path.join(folder,'ic_launcher.png'))
    icon(int(size*2.25), True).save(os.path.join(folder,'ic_launcher_foreground.png'))
print('icons regenerated')
