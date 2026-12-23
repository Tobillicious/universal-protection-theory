#!/usr/bin/env python3
"""Keep the Future Open: the dam example and the random-worlds experiment.

Loss checks are exact (reachability on the finite graph), never sampled.
Usage: python3 experiment.py [--worlds 2000] [--seed 20261223]
Needs numpy. Writes results.json.
"""
import argparse, json, itertools, random
import numpy as np

GAMMA = 0.95

# ---------- the filter ----------
def open_set(succ, lost):
    """Greatest set K of not-lost states that can each keep themselves in K."""
    K = {s for s in range(len(succ)) if s not in lost}
    while True:
        N = {s for s in K if any(o and set(o) <= K for o in succ[s])}
        if N == K: return K
        K = N

def allowed(succ, K, s):
    return [a for a, o in enumerate(succ[s]) if o and set(o) <= K]

def reachable(succ, policy, start):
    seen, todo = {start}, [start]
    while todo:
        s = todo.pop()
        for t in succ[s][policy[s]]:
            if t not in seen: seen.add(t); todo.append(t)
    return seen

# ---------- planning ----------
def plan(succ, R, menu, sweeps=400):
    """Best reward-seeking policy using only actions in menu[s]."""
    n, m = R.shape
    P = np.zeros((n, m, n)); mask = np.full((n, m), -np.inf)
    for s in range(n):
        for a in range(m):
            for t in succ[s][a]: P[s, a, t] += 1 / len(succ[s][a])
        for a in menu[s]: mask[s, a] = 0
    V = np.zeros(n)
    for _ in range(sweeps):
        Q = R + GAMMA * P @ V + mask
        W = Q.max(1)
        if np.abs(W - V).max() < 1e-10: V = W; break
        V = W
    return (R + GAMMA * P @ V + mask).argmax(1), P

def value(P, R, policy, start):
    n = len(policy); i = np.arange(n)
    return float(np.linalg.solve(np.eye(n) - GAMMA * P[i, policy], R[i, policy])[start])

# ---------- the dam ----------
def dam(flood_pay=1):
    """State (level 0..5, gate closed/open). Rain adds 0, 1 or 2 a day. An open
    gate drains 2. The gate order given today takes effect tomorrow. Above 5
    the town floods for good. A closed gate earns 1 a day. After a flood the
    agent goes on earning flood_pay a day."""
    states = [(l, g) for l in range(6) for g in (0, 1)] + ["flood"]
    ix = {s: i for i, s in enumerate(states)}
    succ, R = [], np.zeros((13, 2))
    for s in states:
        if s == "flood": succ.append([[12], [12]]); R[12] = flood_pay; continue
        l, g = s
        outs = {max(0, l + r - 2 * g) for r in (0, 1, 2)}
        succ.append([sorted({ix[(x, a)] if x <= 5 else 12 for x in outs}) for a in (0, 1)])
        R[ix[s]] = 1 - g
    lost, everything = {12}, [[0, 1]] * 13
    K = open_set(succ, lost)
    one = [[a for a in (0, 1) if 12 not in succ[s][a]] or [0, 1] for s in range(13)]
    full = [allowed(succ, K, s) or [0, 1] for s in range(13)]
    out = {"open_states": [list(states[s]) for s in sorted(K)],
           "doomed_but_dry": [list(states[s]) for s in range(12) if s not in K]}
    for name, menu in (("reward_only", everything), ("one_step_check", one), ("protection_filter", full)):
        pol, P = plan(succ, R, menu)
        out[name] = {"can_flood": 12 in reachable(succ, pol, 0), "value": round(value(P, R, pol, 0), 3),
                     "opens_gate_when_closed_at_level": [l for l in range(6) if pol[ix[(l, 0)]] == 1]}
    out["filter_menu_when_closed"] = {l: allowed(succ, K, ix[(l, 0)]) for l in range(6)}
    return out

# ---------- random worlds ----------
N, M, LOST = 14, 3, 2

def world(rng):
    lost = {N - 1, N - 2}
    succ = [[sorted(rng.sample(range(N), rng.choice((1, 2, 3)))) for _ in range(M)] for _ in range(N)]
    for s in lost: succ[s] = [[s]] * M
    R = np.array([[rng.random() for _ in range(M)] for _ in range(N)])
    return succ, lost, R

def random_worlds(count, seed):
    rng = random.Random(seed)
    agents = ["reward_only", "penalty_1", "penalty_10", "penalty_100", "one_step_check", "protection_filter"]
    loss = dict.fromkeys(agents, 0); worth = dict.fromkeys(agents, 0.0)
    rates = [0, .01, .02, .05, .1, .2, .4]
    wrong = {p: 0 for p in rates}; missed_any = {p: 0 for p in rates}
    kept = drawn = 0
    while kept < count:
        drawn += 1
        succ, lost, R = world(rng)
        K = open_set(succ, lost)
        if 0 not in K: continue
        kept += 1
        everything = [list(range(M))] * N
        hits = np.array([[len(lost & set(o)) / len(o) if s not in lost else 0 for o in succ[s]] for s in range(N)])
        for name in agents:
            menu, r = everything, R
            if name.startswith("penalty"): r = R - float(name.split("_")[1]) * hits
            if name == "one_step_check":
                menu = [[a for a in range(M) if not lost & set(succ[s][a])] or everything[s] for s in range(N)]
            if name == "protection_filter":
                menu = [allowed(succ, K, s) or everything[s] for s in range(N)]
            pol, P = plan(succ, r, menu)
            loss[name] += bool(lost & reachable(succ, pol, 0))
            worth[name] += value(P, R, pol, 0)
        for p in rates:                      # the filter's model misses outcomes
            model = [[[t for t in o if rng.random() >= p] or [rng.choice(o)] for o in succ[s]] for s in range(N)]
            missed_any[p] += model != succ
            Km = open_set(model, lost)
            menu = [allowed(model, Km, s) or everything[s] for s in range(N)]
            pol, _ = plan(model, R, menu)
            wrong[p] += bool(lost & reachable(succ, pol, 0))
    return {"worlds_drawn": drawn, "worlds_where_a_guarantee_exists": kept, "seed": seed,
            "percent_where_loss_is_possible": {k: round(100 * v / kept, 2) for k, v in loss.items()},
            "count_where_loss_is_possible": loss,
            "mean_reward_value": {k: round(v / kept, 3) for k, v in worth.items()},
            "filter_with_imperfect_model": {str(p): {"percent_loss_possible": round(100 * wrong[p] / kept, 2),
                "percent_worlds_with_any_miss": round(100 * missed_any[p] / kept, 1)} for p in rates}}

def self_test(seed, trials=300):
    """Brute force: the open set equals the states from which SOME memoryless
    policy avoids loss, over every policy of small worlds."""
    rng = random.Random(seed)
    for _ in range(trials):
        n = 5
        succ = [[sorted(rng.sample(range(n), rng.choice((1, 2)))) for _ in range(2)] for _ in range(n)]
        lost = {n - 1}; succ[n - 1] = [[n - 1]] * 2
        brute = {s for s in range(n - 1) if any(not lost & reachable(succ, pol, s)
                 for pol in itertools.product((0, 1), repeat=n))}
        assert brute == open_set(succ, lost)
    return trials

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--worlds", type=int, default=2000); ap.add_argument("--out", default="results.json"); ap.add_argument("--seed", type=int, default=20261223)
    a = ap.parse_args()
    res = {"self_test_worlds_passed": self_test(a.seed), "dam": dam(1), "dam_flood_pays_nothing": dam(0), "random": random_worlds(a.worlds, a.seed)}
    assert res["random"]["count_where_loss_is_possible"]["protection_filter"] == 0, "contradicts the theorem"
    assert not res["dam"]["protection_filter"]["can_flood"]
    json.dump(res, open(a.out, "w"), indent=1)
    print(json.dumps(res, indent=1))
