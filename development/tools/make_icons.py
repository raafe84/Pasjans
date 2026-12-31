"""Original geometric Pasjans icon; Pillow only needed to regenerate."""
from PIL import Image,ImageDraw
from pathlib import Path
out=Path(__file__).resolve().parents[1]/"assets"; out.mkdir(exist_ok=True)
im=Image.new("RGBA",(512,512),(0,0,0,0)); d=ImageDraw.Draw(im)
d.rounded_rectangle((36,36,476,476),radius=100,fill="#103b34",outline="#579184",width=9)
# Layered cards with conventional geometric suit marks, no third-party art.
for angle,xy,col in [(17,(100,102),"#d7e8d9"),(-12,(208,103),"#fff8e6")]:
    card=Image.new("RGBA",(210,292),(0,0,0,0)); q=ImageDraw.Draw(card)
    q.rounded_rectangle((5,5,205,287),radius=22,fill=col,outline="#aab7a9",width=5)
    if angle>0:q.polygon([(105,64),(153,139),(105,214),(57,139)],fill="#b62d3e")
    else:
        q.polygon([(105,58),(160,130),(156,161),(133,178),(105,164),(77,178),(54,161),(50,130)],fill="#183c36")
        q.polygon([(105,146),(86,218),(124,218)],fill="#183c36")
    rotated=card.rotate(angle,resample=Image.Resampling.BICUBIC,expand=True);im.alpha_composite(rotated,xy)
content=im.resize((416,416),Image.Resampling.LANCZOS)
im=Image.new("RGBA",(512,512),(0,0,0,0)); im.alpha_composite(content,(48,48))
for name,size in [("tile_icon",176),("mini",80),("app_pane",84),("icon",84)]:im.resize((size,size),Image.Resampling.LANCZOS).save(out/(name+".png"))
