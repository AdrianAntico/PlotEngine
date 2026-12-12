"""Check foreground pixels in actual native text rectangles (not model opacity)."""
from pathlib import Path
import argparse,json,math
from PIL import Image
p=argparse.ArgumentParser();p.add_argument("--image",type=Path,required=True);p.add_argument("--glyphs",type=Path,required=True);p.add_argument("--output",type=Path,required=True);a=p.parse_args();im=Image.open(a.image).convert("RGB");rows=[]
for g in json.loads(a.glyphs.read_text()):
 color=g["color"].lstrip("#");ink=tuple(int(color[i:i+2],16)for i in (0,2,4));r=g["rect"]
 box=(max(0,math.floor(r["x"])),max(0,math.floor(r["y"])),min(im.width,math.ceil(r["x"]+r["width"])),min(im.height,math.ceil(r["y"]+r["height"])))
 crop=im.crop(box) if box[2]>box[0] and box[3]>box[1] else None;near=sum(max(abs(v-k)for v,k in zip(pixel,ink))<=65 for pixel in (crop.getdata() if crop else []));rows.append(dict(text=g["text"],rect=r,near_foreground_pixels=near,pass_visible=near>0))
a.output.write_text(json.dumps(dict(image=a.image.name,glyphs=rows,scope="Actual raster foreground presence in supplied-value labels; not general accessibility qualification"),indent=2));bad=[r for r in rows if not r["pass_visible"]]
print("Native raster glyphs",len(rows),"visible",len(rows)-len(bad),"missing",len(bad));raise SystemExit(bool(bad))
