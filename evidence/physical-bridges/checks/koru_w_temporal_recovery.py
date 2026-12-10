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

# Equal-trace, nonnegative diagonal mixtures with identical probe history.
def add(A, B):
    return [[A[i][j] + B[i][j] for j in range(6)] for i in range(6)]
middle, right = add(states[2], states[3]), add(states[4], states[5])
assert middle != right and history(middle) == history(right) == ((0, 1), (0, 1))

# Find before build: two additional diagonal readouts from existing source
# operators, H1² and H2². Exact determinant for reconstruction of diagonal
# populations only; no claim of physical joint measurement or full tomography.
H1, H2 = table("h1"), table("h2")
def diag(A):
    return [A[i][i] for i in range(6)]
Q1, Q2 = mul(H1, H1), mul(H2, H2)
assert all(A[i][j] == 0 for A in (Q1, Q2) for i in range(6)
           for j in range(6) if i != j)
rows = [[1]*6, diag(P), diag(Z), diag(mul(mul(transpose(W), P), W)),
        diag(Q1), diag(Q2)]
def determinant(A):
    if len(A) == 1:
        return A[0][0]
    return sum((-1)**j * x * determinant([row[:j] + row[j+1:] for row in A[1:]])
               for j, x in enumerate(A[0]))
assert determinant(rows) == 40
print("Mixed-state collision verified; augmented diagonal recovery determinant = 40")
