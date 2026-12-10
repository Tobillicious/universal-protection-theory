"""Exact integer temporal-observability replay of the frozen Lean source."""
from pathlib import Path
import ast
import re
from itertools import combinations

source = Path(__file__).resolve().parents[1] / "PhysicalBridges" / "FrozenBCRDEvents.lean"
s = source.read_text()
def table(name):
    m = re.search(r"def " + name + r" : Matrix6 := ofRows (\[.*?\])\s*\n\s*def", s, re.S)
    assert m, name
    a = ast.literal_eval(m.group(1))
    assert len(a) == 6 and all(len(row) == 6 for row in a)
    return a

W, P, Z = (table(n) for n in ("wUpdate", "jointParity", "relationZero"))
def mul(A, B):
    return [[sum(A[i][k]*B[k][j] for k in range(6))
             for j in range(6)] for i in range(6)]
def transpose(A):
    return list(map(list, zip(*A)))
def evolve(A):
    return mul(mul(W, A), transpose(W))
def read(A):
    return tuple(sum(mul(A, O)[i][i] for i in range(6)) for O in (P, Z))
def basis(i):
    return [[int(a == b == i) for b in range(6)] for a in range(6)]
def history(A):
    return read(A), read(evolve(A))
states = [basis(i) for i in range(6)]
assert all(evolve(evolve(A)) == A for A in states)
histories = [history(A) for A in states]
assert len(set(map(read, states))) == 4
assert len(set(histories)) == 6
assert all(histories[i] != histories[j] for i,j in combinations(range(6), 2))
for k in range(2):
    assert len({(h[0][k], h[1][k]) for h in histories}) == 4
# All stages follow by involution. Replay both phases explicitly.
assert len(set(history(evolve(A)) for A in states)) == 6
for label, h in zip(("L0", "L1", "M0", "M1", "R0", "R1"), histories):
    print(label, h)
print("15/15 basis pairs distinguished by both fixed probes over both W phases")
print("Snapshot and each individual probe: four signatures, not six")
