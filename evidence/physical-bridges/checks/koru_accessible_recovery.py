"""Finite diagnostics for KoruAccessibleRecovery. Not a Lean kernel replay."""
from itertools import product, permutations

bits = (0, 1)
views = list(product(bits, repeat=2))
cases = 0
for relation in product(bits, repeat=4):
    def link(a, c):
        return relation[2*a+c]
    for obs in views:
        for relevant in views:
            fiber = all(obs[a] != obs[b] or link(a,c) == link(b,c)
                        for a,b,c in product(bits, repeat=3) if relevant[c])
            readable = all(any(all(read[obs[a]] == link(a,c) for a in bits)
                               for read in views) for c in bits if relevant[c])
            assert fiber == readable
            for a,b,c in product(bits, repeat=3):
                if readable and relevant[c] and link(a,c) != link(b,c):
                    assert obs[a] != obs[b]
            cases += 1
states = list(product(bits, repeat=2))
perms = 0
for image in permutations(states):
    U = dict(zip(states, image))
    assert all((a == b) == (U[a] == U[b])
               for a,b in product(states, repeat=2))
    assert any(a != b and U[a][0] == U[b][0]
               for a,b in product(states, repeat=2))
    perms += 1
assert [(0,b)[1] for b in bits] == [0,1]
print(f"{cases} exhaustive two-node relation/observation/relevance cases passed")
print(f"{perms} four-state permutations preserve global equality web but lose a local distinction")
print("Restricted code positive control passed")
