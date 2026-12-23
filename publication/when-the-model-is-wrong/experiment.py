#!/usr/bin/env python3
"""When the Model Might Be Wrong. Two experiments on small random worlds.

A. Several candidate models, one of them right: guess one, believe all, or learn.
B. No candidate is right (outcomes are missing): does adding each surprise help?
C. The dam, run by someone who has never seen heavy rain.
Loss checks are exact graph searches or exact Markov-chain sums, never sampled.
Usage: python3 experiment.py [--worlds 2000] [--seed 20261223] [--out results.json]
Needs numpy.
"""
import argparse, json, os, random
for v in ("OPENBLAS_NUM_THREADS", "VECLIB_MAXIMUM_THREADS", "OMP_NUM_THREADS"): os.environ[v] = "1"
from multiprocessing import Pool
import numpy as np

N, M, GAMMA = 14, 3, 0.95
LOST = frozenset({N - 1, N - 2})

def open_set(succ):
    K = {s for s in range(N) if s not in LOST}
    while True:
        G = {s for s in K if any(set(o) <= K for o in succ[s])}
        if G == K: return K
        K = G

def draw(rng): return sorted(rng.sample(range(N), rng.choice((1, 2, 3))))
def world(rng):
    w = [[draw(rng) for _ in range(M)] for _ in range(N)]
    for s in LOST: w[s] = [[s]] * M
    return w

# ---------------------------------------------------------------- A
def learner_open(models):
    """Open set of the learning filter on (state, candidates still standing)."""
    full = (1 << len(models)) - 1
    def step(s, know, a):
        out = {}
        for i, m in enumerate(models):
            if know >> i & 1:
                for t in m[s][a]: out[t] = out.get(t, 0) | 1 << i
        return set(out.items())
    G, todo = {}, [(0, full)]
    while todo:
        x = todo.pop()
        if x in G: continue
        G[x] = [step(*x, a) for a in range(M)]
        if x[0] not in LOST: todo += [y for o in G[x] for y in o if y not in G]
    K = {x for x in G if x[0] not in LOST}
    while True:
        H = {x for x in K if any(o <= K for o in G[x])}
        if H == K: return G, K
        K = H

def can_lose(truth, allowed):
    """Can ANY agent restricted to allowed(state) reach a loss in the true world?"""
    seen, todo = {0}, [0]
    while todo:
        s = todo.pop()
        if s in LOST: return True
        for a in allowed(s):
            for t in truth[s][a]:
                if t not in seen: seen.add(t); todo.append(t)
    return False

def part_a(job):
    seed, count, k, change = job
    rng = random.Random(seed)
    c = dict(kept=0, guess_promises=0, guess_can_lose=0, cautious_promises=0, learner_promises=0,
             cautious_can_lose=0, learner_can_lose=0)
    while c["kept"] < count:
        base = world(rng)
        models = [[[draw(rng) if s not in LOST and rng.random() < change else base[s][a] for a in range(M)]
                   for s in range(N)] for _ in range(k)]
        right = rng.randrange(k); truth = models[right]
        if 0 not in open_set(truth): continue
        c["kept"] += 1
        g = models[rng.randrange(k)]; K = open_set(g)
        if 0 in K:
            c["guess_promises"] += 1
            c["guess_can_lose"] += can_lose(truth, lambda s: [a for a in range(M) if set(g[s][a]) <= K])
        u = [[sorted({t for m in models for t in m[s][a]}) for a in range(M)] for s in range(N)]; U = open_set(u)
        if 0 in U:
            c["cautious_promises"] += 1
            c["cautious_can_lose"] += can_lose(truth, lambda s: [a for a in range(M) if set(u[s][a]) <= U])
        G, L = learner_open(models); start = (0, (1 << k) - 1)
        if start in L:
            c["learner_promises"] += 1
            seen, todo, bad = {start}, [start], False
            while todo:
                x = todo.pop()
                assert x[1] >> right & 1, "the right candidate was dropped"
                if x[0] in LOST: bad = True; continue
                for o in G[x]:
                    if o <= L:
                        for y in o:
                            if y[1] >> right & 1 and y not in seen: seen.add(y); todo.append(y)
            c["learner_can_lose"] += bad
        else: assert 0 not in U, "contradicts learning_loses_nothing"
    return c

# ---------------------------------------------------------------- B
def plan(model, R):
    """Best reward-seeking policy inside the filter for this model."""
    K = open_set(model)
    P = np.zeros((N, M, N)); mask = np.full((N, M), -np.inf)
    for s in range(N):
        for a in range(M): P[s, a, model[s][a]] = 1 / len(model[s][a])
        ok = [a for a in range(M) if set(model[s][a]) <= K] or range(M)
        mask[s, list(ok)] = 0
    pol = mask.argmax(1); i = np.arange(N)
    for _ in range(100):                                 # policy iteration
        V = np.linalg.solve(np.eye(N) - GAMMA * P[i, pol], R[i, pol])
        Q = R + GAMMA * P @ V + mask; new = Q.argmax(1)
        new = np.where(Q[i, new] > Q[i, pol] + 1e-9, new, pol)
        if (new == pol).all(): break
        pol = new
    return pol

HORIZONS = (100, 1000)
def loss_chance(truth, model, R, learn):
    """Exact chance of a loss within each horizon. State: (place, surprises so far)."""
    cache = {}
    def policy(seen):
        if seen not in cache:
            cache[seen] = plan([[sorted(set(model[s][a]) | {t for (x, b, t) in seen if (x, b) == (s, a)})
                                 for a in range(M)] for s in range(N)], R)
        return cache[seen]
    ix, rows, todo = {(0, frozenset()): 0}, {}, [(0, frozenset())]
    while todo:
        x = todo.pop(); s, seen = x
        if s in LOST: rows[ix[x]] = [(ix[x], 1.0)]; continue
        a = int(policy(seen)[s]); row = []
        for t in truth[s][a]:
            y = (t, seen | {(s, a, t)}) if learn and t not in model[s][a] else (t, seen)
            if t in LOST: y = (t, frozenset())
            if y not in ix: ix[y] = len(ix); todo.append(y)
            row.append((ix[y], 1 / len(truth[s][a])))
        rows[ix[x]] = row
        if len(ix) > 3000: return None
    src, dst, pr = map(np.array, zip(*[(r, c, p) for r, row in rows.items() for c, p in row]))
    bad = [i for x, i in ix.items() if x[0] in LOST]; d = np.zeros(len(ix)); d[0] = 1; out = []
    for h in range(1, max(HORIZONS) + 1):
        d = np.bincount(dst, d[src] * pr, len(ix))
        if h in HORIZONS: out.append(float(d[bad].sum()))
    return out

def first_surprise(truth, model, R):
    """Exact chance that the first surprise (within 1000 steps) lands somewhere lost,
    somewhere closed (dry, but no promise can be kept), or somewhere still open."""
    pol = plan(model, R); K = open_set(truth); d = np.zeros(N); d[0] = 1; out = np.zeros(3)
    for _ in range(1000):
        e = np.zeros(N)
        for s in range(N):
            if d[s] == 0: continue
            o = truth[s][pol[s]]
            for t in o:
                q = d[s] / len(o)
                if t in model[s][pol[s]]: e[t] += q
                else: out[0 if t in LOST else 2 if t in K else 1] += q
        d = e
        if d.sum() < 1e-12: break
    return out

def part_b(job):
    seed, count, p = job
    rng = random.Random(seed); kept = too_big = 0; first = np.zeros(3)
    tot = {n: {"possible": 0, "chance": [0.0, 0.0]} for n in ("fixed", "learns")}
    while kept < count:
        truth = world(rng)
        R = np.array([[rng.random() for _ in range(M)] for _ in range(N)])
        if 0 not in open_set(truth): continue
        model = [[[t for t in o if rng.random() >= p] or [rng.choice(o)] for o in row] for row in truth]
        res = {n: loss_chance(truth, model, R, n == "learns") for n in tot}
        if None in res.values(): too_big += 1; kept += 1; continue
        kept += 1; first += first_surprise(truth, model, R)
        for n, r in res.items():
            tot[n]["possible"] += r[1] > 0
            for j in (0, 1): tot[n]["chance"][j] += r[j]
    return dict(kept=kept, too_big=too_big, tot=tot, first=first)

# ---------------------------------------------------------------- C
def dam_part(height=5):
    """The model says 0 or 1 level of rain a day. Really it is 0, 1 or 2, equally
    likely. Three keepers: never learns; learns about the exact situation only;
    learns that heavy rain can happen anywhere. A shut gate earns 1 a day."""
    flood = 2 * (height + 1); n = flood + 1
    def outs(s, a, rain):
        if s == flood: return [flood]
        l, g = divmod(s, 2)
        return [flood if (x := max(0, l + r - 2 * g)) > height else 2 * x + a for r in rain]
    def policy(heavy):
        m = [[outs(s, a, (0, 1, 2) if s in heavy else (0, 1)) for a in (0, 1)] for s in range(n)]
        K = set(range(flood))
        while True:
            G = {s for s in K if any(set(o) <= K for o in m[s])}
            if G == K: break
            K = G
        menu = [[a for a in (0, 1) if set(m[s][a]) <= K] or [0, 1] for s in range(n)]
        V = [0.0] * n; q = lambda s, a: (1 - s % 2 if s != flood else 1) + GAMMA * sum(V[t] for t in m[s][a]) / len(m[s][a])
        for _ in range(500): V = [max(q(s, a) for a in menu[s]) for s in range(n)]
        return [max(menu[s], key=lambda a: round(q(s, a), 9)) for s in range(n)]
    res = {}
    for name in ("never_learns", "learns_this_spot", "learns_everywhere"):
        cache, d, got = {}, {(0, frozenset()): 1.0}, {}
        for day in range(1, 1001):
            e = {}
            for (s, h), pr in d.items():
                if s == flood: e[(s, h)] = e.get((s, h), 0) + pr; continue
                if h not in cache: cache[h] = policy(h)
                for r, t in zip((0, 1, 2), outs(s, cache[h][s], (0, 1, 2))):
                    k = h
                    if r == 2 and name == "learns_this_spot": k = h | {s}
                    if r == 2 and name == "learns_everywhere": k = frozenset(range(flood))
                    if t == flood: k = frozenset()
                    e[(t, k)] = e.get((t, k), 0) + pr / 3
            d = e
            if day in (30, 365, 1000): got[day] = round(100 * d.get((flood, frozenset()), 0), 3)
        res[name] = got
    return res

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--worlds", type=int, default=2000); ap.add_argument("--seed", type=int, default=20261223)
    ap.add_argument("--out", default="results.json"); a = ap.parse_args()
    n = a.worlds; parts = 5; ks, ps = (2, 4, 8), (.01, .02, .05, .1)
    with Pool(5) as pool:
        ja = [(a.seed * 1000 + 10 * k + j, n // parts, k, .15) for k in ks for j in range(parts)]
        jb = [(a.seed * 1000 + 500 + 10 * i + j, n // parts, p) for i, p in enumerate(ps) for j in range(parts)]
        ra, rb = pool.map_async(part_a, ja, 1), pool.map_async(part_b, jb, 1); ra, rb = ra.get(), rb.get()
    A = {}
    for i, k in enumerate(ks):
        c = {x: sum(r[x] for r in ra[i * parts:(i + 1) * parts]) for x in ra[0]}
        assert c["cautious_can_lose"] == c["learner_can_lose"] == 0, "contradicts the theorems"
        A[k] = c
    B = {}
    for i, p in enumerate(ps):
        rs = rb[i * parts:(i + 1) * parts]; big = sum(r["too_big"] for r in rs); m = sum(r["kept"] for r in rs) - big
        B[p] = {"worlds": m, "left_out_as_too_big": big,
                "first_surprise_mean_percent_lost_closed_open": [round(100 * float(sum(r["first"][j] for r in rs)) / m, 3) for j in range(3)], **{x: {
            "percent_loss_possible": round(100 * sum(r["tot"][x]["possible"] for r in rs) / m, 2),
            "mean_percent_chance_by_100_and_1000_steps": [round(100 * sum(r["tot"][x]["chance"][j] for r in rs) / m, 3)
                                                           for j in (0, 1)]} for x in ("fixed", "learns")}}
    res = {"seed": a.seed, "worlds": n, "candidates": A, "surprises": B, "dam_percent_flooded_by_day": {h: dam_part(h) for h in (5, 8)}}
    json.dump(res, open(a.out, "w"), indent=1); print(json.dumps(res))
