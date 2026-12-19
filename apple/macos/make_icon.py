"""Draw an original, restrained 1802-board icon for HB 1802 Lab."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import sys
out=Path(sys.argv[1])/"HB1802Lab.iconset"; out.mkdir(parents=True,exist_ok=True)
im=Image.new("RGBA",(1024,1024))
d=ImageDraw.Draw(im)
d.rounded_rectangle((72,72,952,952),radius=190,fill="#243F40")
d.rounded_rectangle((150,150,874,874),radius=120,fill="#E5DFCA",outline="#B1B09C",width=8)
# Chip in an understated green board with contacts.
d.rounded_rectangle((210,235,814,789),radius=42,fill="#456861")
for y in range(315,721,62):
    d.rounded_rectangle((245,y,332,y+20),radius=5,fill="#D5B979")
    d.rounded_rectangle((692,y,779,y+20),radius=5,fill="#D5B979")
d.rounded_rectangle((310,277,714,747),radius=35,fill="#1B292B",outline="#55716D",width=8)
d.ellipse((470,290,554,370),fill="#456861")
font=ImageFont.truetype("/System/Library/Fonts/Supplemental/Courier New Bold.ttf",105)
d.text((512,477),"1802",font=font,anchor="mm",fill="#E4E1CE")
small=ImageFont.truetype("/System/Library/Fonts/Supplemental/Courier New Bold.ttf",70)
d.text((512,601),"HB",font=small,anchor="mm",fill="#A6C792")
for size in (16,32,128,256,512):
    for scale in (1,2):
        suffix="" if scale==1 else "@2x"
        im.resize((size*scale,size*scale),Image.Resampling.LANCZOS).save(out/f"icon_{size}x{size}{suffix}.png")
im.save(Path(sys.argv[1])/"HB-1802-Lab-1024.png")
