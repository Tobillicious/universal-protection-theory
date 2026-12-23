import json
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
r=json.load(open("results.json"))
INK,MUTE,GRID="#191919","#666666","#e7e7e7"; BLUE,ORANGE,GREY="#257de0","#f47230","#a9a8a2"
plt.rcParams.update({"font.family":"DejaVu Sans","font.size":9,"text.color":INK,"axes.labelcolor":MUTE,"xtick.color":INK,"ytick.color":MUTE,"pdf.fonttype":42})
def clean(ax):
    for s in("top","right","left"): ax.spines[s].set_visible(False)
    ax.spines["bottom"].set_color(GRID); ax.tick_params(length=0); ax.grid(axis="y",color=GRID,lw=.7); ax.set_axisbelow(True)
fig,ax=plt.subplots(figsize=(6.3,2.8)); c=r["candidates"]; ks=["2","4","8"]
for j,(key,lab,col) in enumerate((("cautious_promises","Believe every candidate at once",GREY),("learner_promises","Learn: drop candidates the world contradicts",BLUE))):
    for i,k in enumerate(ks):
        v=100*c[k][key]/c[k]["kept"]; x=i+(j-.5)*.36
        ax.bar(x,v,width=.32,color=col,label=lab if i==0 else None); ax.text(x,v+1.5,f"{v:.0f}%",ha="center",fontsize=8.5)
ax.set_xticks(range(3)); ax.set_xticklabels([k+" candidate models" for k in ks]); ax.set_ylim(0,125); ax.set_yticks([0,25,50,75,100]); ax.set_ylabel("Worlds where safety\ncan be promised (%)"); clean(ax); ax.legend(frameon=False,loc="upper right",ncol=2,fontsize=8)
fig.tight_layout(); fig.savefig("fig-candidates.pdf"); fig.savefig("fig-candidates.png",dpi=170)
fig,ax=plt.subplots(figsize=(6.3,2.3)); d=r["dam_percent_flooded_by_day"]
names=[("never_learns","Never learns"),("learns_this_spot","Learns: \u201cit can happen here\u201d"),("learns_everywhere","Learns: \u201cit can happen anywhere\u201d")]
for i,(k,_) in enumerate(names):
    for j,(h,col) in enumerate((("5",BLUE),("8",ORANGE))):
        v=d[h][k]["1000"]; y=i+(j-.5)*.36; ax.barh(y,v,height=.32,color=col,label=f"Floods above level {h}" if i==0 else None); ax.text(v+1,y,f"{v:.0f}%",va="center",fontsize=8.5)
ax.set_yticks(range(3)); ax.set_yticklabels([n for _,n in names],color=INK); ax.invert_yaxis(); ax.set_xlim(0,112); ax.set_xticks([0,25,50,75,100]); ax.set_xlabel("Chance the town has flooded by day 1,000 (%)"); clean(ax); ax.grid(axis="y",visible=False); ax.grid(axis="x",color=GRID,lw=.7); ax.legend(frameon=False,loc="lower right",fontsize=8)
fig.tight_layout(); fig.savefig("fig-dam-learning.pdf"); fig.savefig("fig-dam-learning.png",dpi=170)
