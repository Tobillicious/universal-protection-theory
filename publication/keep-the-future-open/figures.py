import json
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch
r=json.load(open("results.json")); q=r["random"]; d=r["dam"]
INK,MUTE,GRID="#191919","#666666","#e7e7e7"; BLUE,ORANGE,PALE="#257de0","#f47230","#cce3fd"
plt.rcParams.update({"font.family":"DejaVu Sans","font.size":9,"text.color":INK,"axes.labelcolor":MUTE,"xtick.color":MUTE,"ytick.color":INK,"pdf.fonttype":42})
def clean(ax):
    for s in("top","right","left"): ax.spines[s].set_visible(False)
    ax.spines["bottom"].set_color(GRID); ax.tick_params(length=0)
# 1 dam map
fig,ax=plt.subplots(figsize=(6.3,2.5)); opened={tuple(x) for x in d["open_states"]}; menu=d["filter_menu_when_closed"]
for g in(1,0):
    for l in range(6):
        ok=(l,g) in opened
        ax.add_patch(FancyBboxPatch((l+.05,g+.07),.9,.86,boxstyle="round,pad=0,rounding_size=.06",fc=PALE if ok else ORANGE,ec="none"))
        if not ok: t="too late to\nguarantee"
        elif g==0 and menu[str(l)]==[1]: t="must open\ntoday"
        else: t="free\nto choose" if g==0 or l<=3 else "keep\nopen"
        ax.text(l+.5,g+.5,t,ha="center",va="center",fontsize=8,color=INK,weight="normal" if ok else "bold")
ax.set_xlim(0,6); ax.set_ylim(0,2); ax.set_yticks([.5,1.5],["Gate closed","Gate open"]); ax.set_xticks([i+.5 for i in range(6)],range(6))
ax.set_xlabel("Water level this morning (the town floods above 5)")
for s in ax.spines.values(): s.set_visible(False)
ax.tick_params(length=0); fig.tight_layout(); fig.savefig("fig-dam.pdf"); fig.savefig("fig-dam.png",dpi=170)
# 2 bars
names=[("reward_only","Goal only"),("penalty_1","Goal, small penalty for loss (1)"),("one_step_check","Goal, one-step safety check"),("penalty_10","Goal, medium penalty (10)"),("penalty_100","Goal, large penalty (100)"),("protection_filter","Goal, protection filter")]
fig,ax=plt.subplots(figsize=(6.3,2.7)); v=[q["percent_where_loss_is_possible"][k] for k,_ in names]
ax.barh(range(6),v,height=.58,color=[BLUE if k=="protection_filter" else "#a9a8a2" for k,_ in names])
for i,x in enumerate(v): ax.text(x+1,i,f"{x:g}%",va="center",color=INK,fontsize=9,weight="bold" if i==5 else "normal")
ax.set_yticks(range(6),[n for _,n in names]); ax.invert_yaxis(); ax.set_xlim(0,100); ax.set_xticks([0,25,50,75,100]); ax.grid(axis="x",color=GRID,lw=.7); ax.set_axisbelow(True)
ax.set_xlabel("Worlds where a protected loss can happen (% of 2,000)"); clean(ax); fig.tight_layout(); fig.savefig("fig-agents.pdf"); fig.savefig("fig-agents.png",dpi=170)
# 3 coverage line
m=q["filter_with_imperfect_model"]; m2=json.load(open("results-seed7.json"))["random"]["filter_with_imperfect_model"]
x=[100*float(k) for k in m]; y=[a["percent_loss_possible"] for a in m.values()]; y2=[a["percent_loss_possible"] for a in m2.values()]
fig,ax=plt.subplots(figsize=(6.3,2.7)); ax.plot(x,y,color=BLUE,lw=2,marker="o",ms=6,label="First run"); ax.plot(x,y2,color=ORANGE,lw=0,marker="s",ms=5,mfc="none",mew=1.5,label="Repeat run, new worlds")
for i in(1,3,4,5,6): ax.annotate(f"{y[i]:g}%",(x[i],y[i]),xytext=(9,-11),textcoords="offset points",fontsize=8.5)
ax.set_xlabel("Chance that each possible outcome is missing from the filter's model (%)"); ax.set_ylabel("Worlds where loss\ncan happen (%)"); ax.set_ylim(-3,62); ax.set_xlim(-1,43); ax.grid(axis="y",color=GRID,lw=.7); clean(ax); ax.tick_params(axis="y",colors=MUTE); ax.legend(frameon=False,loc="upper left")
fig.tight_layout(); fig.savefig("fig-coverage.pdf"); fig.savefig("fig-coverage.png",dpi=170)
