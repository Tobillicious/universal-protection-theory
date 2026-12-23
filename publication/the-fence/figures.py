import json
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
r=json.load(open("results.json")); r2=json.load(open("results-seed7.json"))
INK,MUTE,GRID="#191919","#666666","#e7e7e7"; BLUE,ORANGE="#257de0","#f47230"
plt.rcParams.update({"font.family":"DejaVu Sans","font.size":9,"text.color":INK,"axes.labelcolor":MUTE,"xtick.color":MUTE,"ytick.color":MUTE,"pdf.fonttype":42})
def clean(ax):
    for s in("top","right","left"): ax.spines[s].set_visible(False)
    ax.spines["bottom"].set_color(GRID); ax.tick_params(length=0); ax.grid(axis="y",color=GRID,lw=.7); ax.set_axisbelow(True)
fig,(a,b)=plt.subplots(1,2,figsize=(6.5,2.7))
y=[v for v in r["dam_height_20"]["power_cut_opens_gate"] if v is not None]
a.bar(range(len(y)),y,color=BLUE,width=.62)
for i,v in enumerate(y): a.text(i,v+.5,str(v),ha="center",fontsize=8)
a.set_xticks(range(len(y))); a.set_ylim(0,21); a.set_xlabel("Days the fence takes to act"); a.set_ylabel("Highest water level at which\nthe cut is still sure to work"); a.set_title("A dam 20 levels high",fontsize=9,loc="left"); clean(a)
k="percent_of_unlost_states_with_room_for_delay_n"
y=r[k]["off_holds_still"][:5]; z=r2[k]["off_holds_still"][:5]
b.plot(range(5),y,color=BLUE,lw=2,marker="o",ms=6,label="First run"); b.plot(range(5),z,color=ORANGE,lw=0,marker="s",ms=5,mfc="none",mew=1.5,label="Repeat, new worlds")
for i,v in enumerate(y): b.annotate(f"{v:.1f}%",(i,v),xytext=(7,5),textcoords="offset points",fontsize=8)
b.set_xticks(range(5)); b.set_ylim(-4,114); b.set_xlim(-.3,4.7); b.set_xlabel("Steps the fence takes to act"); b.set_ylabel("States where the cut\nis sure to work (%)"); b.set_title("2,000 random worlds",fontsize=9,loc="left"); clean(b); b.legend(frameon=False,loc="upper right",fontsize=8)
fig.tight_layout(); fig.savefig("fig-room.pdf"); fig.savefig("fig-room.png",dpi=170)
