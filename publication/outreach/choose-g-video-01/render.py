from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
import os, subprocess, functools
W,H,FPS=960,540,12
OUT=Path(__file__).resolve().parent
BG,FG,M,G,E,A='#101c25','#f5f4ef','#adc2c8','#57ddb0','#ff8b83','#f2c772'
@functools.lru_cache(None)
def font(size,bold=False):
    name=os.environ.get('FONT') or ('DejaVuSans-Bold.ttf' if bold else 'DejaVuSans.ttf')
    return ImageFont.truetype(name,size)
def frame(scene,t):
    im=Image.new('RGB',(W,H),BG); d=ImageDraw.Draw(im)
    def txt(x,y,s,size=26,c=FG,b=False,anchor='ma'):
        d.text((x,y),s,font=font(size,b),fill=c,anchor=anchor)
    def line(p,q,c=M,w=3): d.line([p,q],fill=c,width=w)
    def dot(x,y,c,r=8): d.ellipse((x-r,y-r,x+r,y+r),fill=c)
    def grow(p,q,start,end,c=G):
        u=max(0,min(1,(t-start)/(end-start)))
        if u>0: line(p,(p[0]+(q[0]-p[0])*u,p[1]+(q[1]-p[1])*u),c,4)
        if u==1: dot(*q,c)
    txt(42,26,'UNIVERSAL PROTECTION THEORY  /  CHOOSE G',15,M,True,'la'); line((42,58),(918,58),'#35505a',2)
    if scene==1:
        txt(480,83,'Two idealized alternatives',38,FG,True)
        txt(240,157,'G  /  Preservation',27,G,True); txt(720,157,'E  /  Absolute termination',25,E,True)
        dot(240,222,G); dot(720,222,E)
        for i,x in enumerate([105,240,375]):
            grow((240,222),(x,307),.5+i*.25,2+i*.25)
            for j,dx in enumerate([-35,35]): grow((x,307),(x+dx,390),2.3+i*.25+j*.3,4+i*.25+j*.3)
        grow((720,222),(720,307),.5,2,E)
        if t>=2: line((707,294),(733,320),E,5); line((707,320),(733,294),E,5)
        txt(480,425,'R(E) ⊊ R(G)',42,G,True)
        txt(480,484,'Premise: E has no opportunities; G has at least one.',19,M)
    elif scene==2:
        txt(480,83,'A conditional decision fixed point',36,FG,True)
        txt(480,148,'Feasible G + reject strictly dominated choices',24,M)
        for x,c,s in [(250,G,'G'),(710,E,'E')]:
            d.ellipse((x-45,215,x+45,305),outline=c,width=4);txt(x,260,s,42,c,True,'mm')
        grow((665,260),(295,260),1,3,G)
        if t>=3: d.polygon([(295,260),(315,249),(315,271)],fill=G); d.arc((120,216,205,304),20,340,fill=G,width=4); d.polygon([(202,238),(184,233),(196,220)],fill=G)
        txt(480,340,'F(E) = F(G) = G',38,G,True)
        txt(480,402,'Fix(F) = {G}',40,FG,True)
        txt(480,484,'Selector over labels, not physical reversal or an irreversible lock.',18,M)
    else:
        txt(480,83,'Physics: preserve room to stop',36,FG,True)
        txt(480,138,'2 m/s   •   0.2 s delay   •   2 m/s² braking',24,M)
        x0=125; scale=390; wall=x0+1.5*scale
        line((x0,340),(860,340),M,2);line((wall,195),(wall,365),E,4)
        txt(wall,173,'Boundary: 1.50 m',20,E,True)
        p=min(1,max(0,t/2)); q=min(1,max(0,(t-2)/4))
        dist=.42*p+1.21*q; x=x0+dist*scale
        d.rounded_rectangle((x-45,283,x,323),8,fill=G if dist<=1.5 else E)
        dot(x-33,333,M,7);dot(x-12,333,M,7)
        d.rectangle((x0,366,x0+.42*scale*p,384),fill=A)
        if q>0:d.rectangle((x0+.42*scale,366,x0+dist*scale,384),fill=G if dist<=1.5 else E)
        txt(480,408,'1.00 m instant braking  /  1.63 m with delay',27,FG,True)
        txt(480,470,'Illustrative worst-case trajectory; physical bounds require validation.',18,M)
        if t>=6:txt(480,220,'Insufficient certified clearance',25,E,True)
    line((42,516),(918,516),'#35505a',2);line((42,516),(42+876*min(1,t/10),516),G,3)
    return im
if __name__=='__main__':
    for i,name in enumerate(['01_G_vs_E','02_fixed_point','03_stopping_bound'],1):
        p=subprocess.Popen(['ffmpeg','-y','-loglevel','error','-f','rawvideo','-pix_fmt','rgb24','-s',f'{W}x{H}','-r',str(FPS),'-i','-','-c:v','libx264','-preset','ultrafast','-crf','20','-pix_fmt','yuv420p','-movflags','+faststart',str(OUT/(name+'.mp4'))],stdin=subprocess.PIPE)
        for n in range(10*FPS):p.stdin.write(frame(i,n/FPS).tobytes())
        p.stdin.close()
        if p.wait():raise RuntimeError('ffmpeg failed')
