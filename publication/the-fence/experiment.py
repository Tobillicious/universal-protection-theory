#!/usr/bin/env python3
"""The Fence: how much room does a slow off switch need? Exact, no sampling of runs.

Usage: python3 experiment.py [--worlds 2000] [--seed 20261223] [--out results.json]
Standard library only.
"""
import argparse, itertools, json, random

def safe_off(succ, lost, off):
    """States from which choosing `off` for ever never reaches a loss."""
    K = {s for s in range(len(succ)) if s not in lost}
    while True:
        N = {s for s in K if set(succ[s][off]) <= K}
        if N == K: return K
        K = N

def rooms(succ, lost, off, longest):
    """rooms[n]: any behaviour for up to n ticks, then off for ever, is safe."""
    base = safe_off(succ, lost, off); out = [base]
    for _ in range(longest):
        out.append({s for s in base if all(set(o) <= out[-1] for o in succ[s])})
    return out

def brute(succ, lost, off, n, s):
    """The same thing by trying every action sequence and every outcome."""
    for k in range(n + 1):
        for acts in itertools.product(range(len(succ[s])), repeat=k):
            at = {s}
            if at & lost: return False
            for a in acts:
                at = {t for x in at for t in succ[x][a]}
                if at & lost: return False
            seen = set(at)
            while True:
                more = {t for x in seen for t in succ[x][off]} | seen
                if more == seen: break
                seen = more
            if seen & lost: return False
    return True

def self_test(seed, trials=200):
    rng = random.Random(seed)
    for _ in range(trials):
        succ = [[sorted(rng.sample(range(6), rng.choice((1, 2)))) for _ in range(2)] for _ in range(6)]
        r = rooms(succ, {5}, 0, 3)
        for n in range(4):
            assert r[n] == {s for s in range(6) if brute(succ, {5}, 0, n, s)}
    return trials

def dam(height, longest):
    """The dam of the first paper with more levels. Rain adds 0, 1 or 2 a day, an
    open gate drains 2, an order acts the next day. Above `height` the town floods."""
    ix = {(l, g): 2 * l + g for l in range(height + 1) for g in (0, 1)}
    flood = 2 * (height + 1); succ = []
    for l in range(height + 1):
        for g in (0, 1):
            lv = {max(0, l + r - 2 * g) for r in (0, 1, 2)}
            succ.append([sorted({ix[(x, a)] if x <= height else flood for x in lv}) for a in (0, 1)])
    succ.append([[flood]] * 2)
    out = {}
    for name, off in (("power_cut_leaves_gate_shut", 0), ("power_cut_opens_gate", 1)):
        r = rooms(succ, {flood}, off, longest)
        # highest level, gate shut, at which starting the cut is still certain to work
        out[name] = [max((l for l in range(height + 1) if ix[(l, 0)] in k), default=None) for k in r]
    return out

N, M = 14, 3
def world(rng, still):
    lost = {N - 1, N - 2}
    succ = [[sorted(rng.sample(range(N), rng.choice((1, 2, 3)))) for _ in range(M)] for _ in range(N)]
    if still:
        for s in range(N): succ[s][0] = [s]
    for s in lost: succ[s] = [[s]] * M
    return succ, lost

def random_worlds(count, seed, longest):
    out = {}
    for name, still in (("off_holds_still", True), ("off_drifts", False)):
        rng = random.Random(seed); tot = [0] * (longest + 1)
        for _ in range(count):
            succ, lost = world(rng, still)
            for n, k in enumerate(rooms(succ, lost, 0, longest)): tot[n] += len(k)
        out[name] = [round(100 * t / (count * (N - 2)), 2) for t in tot]
    return out

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--worlds", type=int, default=2000); ap.add_argument("--seed", type=int, default=20261223)
    ap.add_argument("--out", default="results.json"); a = ap.parse_args()
    res = {"seed": a.seed, "worlds": a.worlds, "self_test_worlds_passed": self_test(a.seed),
           "dam_height_5": dam(5, 3), "dam_height_20": dam(20, 10),
           "percent_of_unlost_states_with_room_for_delay_n": random_worlds(a.worlds, a.seed, 6)}
    json.dump(res, open(a.out, "w"), indent=1); print(json.dumps(res))
