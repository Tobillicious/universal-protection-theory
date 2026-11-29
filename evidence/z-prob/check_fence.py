"""Exhaustive finite check of the signed-consent fence, mirroring the B models.

Same semantics as SignedConsentFence.mch / SignedConsentFenceMutant.mch:
beings B = {b1, b2}, levels 0..3, start all at 2, operation Propose(a, sig)
for every a : B -> 0..3 and sig : B -> BOOL. Breadth-first over reachable
states; checks the two invariants after every transition.
Standard library only. Run: python3 check_fence.py
"""
from itertools import product

BEINGS = range(2)
LEVELS = range(4)


def harmful(cur, a, sig, p):
    return a[p] < cur[p] and (not sig[p] or a[p] == 0)


def fenced(cur, a, sig):
    return tuple(cur[p] if harmful(cur, a, sig, p) else a[p] for p in BEINGS)


def unfenced(cur, a, sig):
    return tuple(a)


def invariant(prev, lvl, signed):
    cont = all(not (prev[p] > 0) or lvl[p] > 0 for p in BEINGS)
    auth = all(not (lvl[p] < prev[p]) or signed[p] for p in BEINGS)
    return cont and auth


def explore(step):
    start = ((2, 2), (2, 2), (False, False))
    seen, frontier, edges, violations, example = {start}, [start], 0, 0, None
    proposals = list(product(LEVELS, repeat=2))
    sigs = list(product((False, True), repeat=2))
    while frontier:
        nxt = []
        for (lvl, _prev, _signed) in frontier:
            for a in proposals:
                for sig in sigs:
                    new = (step(lvl, a, sig), lvl, sig)
                    edges += 1
                    if not invariant(new[1], new[0], new[2]):
                        violations += 1
                        example = example or (lvl, a, sig, new[0])
                    if new not in seen:
                        seen.add(new)
                        nxt.append(new)
        frontier = nxt
    return len(seen), edges, violations, example


if __name__ == "__main__":
    for name, step in (("fenced", fenced), ("unfenced mutant", unfenced)):
        states, edges, violations, example = explore(step)
        line = f"{name}: reachable={states}; transitions={edges}; violations={violations}"
        if example:
            lvl, a, sig, out = example
            line += f"; first violation: from {lvl} proposal {a} sigs {sig} -> {out}"
        print(line)
