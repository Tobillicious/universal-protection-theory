"""Vital-relay fence profile: exact finite models. Integer ticks, Fractions for the timed bound.

No hardware is opened or simulated from seeds. Every parameter is synthetic. The point is which
design choices carry the cessation property, shown by exhaustive search plus single-choice mutants.
"""
from collections import deque
from fractions import Fraction as F
import json, sys

sys.dont_write_bytecode = True

# ---------------------------------------------------------------- main model
L, W, D, E = 4, 2, 2, 2          # age limit, arm window, relay drop-out, residual energy (ticks)
H = 16                           # horizon
TIGHT = L + W + D + E - 6        # exact discrete worst lag: 3 sequencing ticks (issue, grant, retire) + 3 tick edges
BT = L + W + D + E               # claimed discrete cessation bound after the barrier tick


def explore(mut=frozenset(), consume=False):
    # state: t, r, up, boot, clk, outs, granted, armed, cnt, fault, resid, issued, losses, consumed
    s0 = (0, None, True, 0, 0, frozenset(), frozenset(), None, D, None, 0, 0, 0, frozenset())
    seen = {s0}; q = deque([s0])
    sup = None; violations = []; on_before_retire = late_accept_after_retire = False
    while q:
        s = q.popleft()
        t, r, up, boot, clk, outs, granted, armed, cnt, fault, resid, issued, losses, consumed = s
        if t == H: continue
        acts = [('noop', None)]
        if up and issued < 3 and len(outs) < 2: acts.append(('issue', None))
        for x in sorted(outs):
            if x not in granted and (r is None or 'grant_after_retire' in mut): acts.append(('grant', x))
            acts.append(('deliver', x))                 # forged if not granted; replayable forever
        for x in sorted(granted - outs): acts.append(('deliver', x))   # receipts from an earlier boot
        if r is None: acts.append(('retire', None))
        if up and losses < 1: acts.append(('power_loss', None))
        if not up: acts.append(('power_restore', None))
        if fault is None: acts += [('stuck0', None), ('stuck1', None)]
        for name, x in acts:
            n_r, n_up, n_boot, n_clk, n_outs, n_gr = r, up, boot, clk, outs, granted
            n_arm, n_fault, n_iss, n_loss, n_cons = armed, fault, issued, losses, consumed
            accepted = False
            if name == 'issue': n_outs = outs | {(boot, clk)}; n_iss = issued + 1
            elif name == 'grant': n_gr = granted | {x}
            elif name == 'retire': n_r = t
            elif name == 'deliver':
                table = outs if 'no_table_check' not in mut else outs | granted
                fresh = (0 <= clk - x[1] < L) if 'no_age' not in mut else True
                if 'unsigned_age' in mut: fresh = clk - x[1] < L
                final = x in granted or 'accept_unfinalized' in mut
                if 'boot_bind' in mut and x[0] != boot: final = False
                if up and x in table and final and fresh and x not in consumed:
                    n_arm = clk + W; accepted = True
                    if consume: n_cons = consumed | {x}
            elif name == 'power_loss':
                n_up = False; n_arm = None; n_loss = losses + 1
                if 'persist_table' not in mut: n_outs = frozenset()
            elif name == 'power_restore': n_up = True; n_boot = boot + 1; n_clk = 0
            elif name in ('stuck0', 'stuck1'): n_fault = name
            # advance one tick: AC-coupled drive passes only edges
            toggle = n_up and n_arm is not None and n_clk < n_arm and n_fault is None
            n_cnt = 0 if toggle else min(D, cnt + 1)
            closed = n_cnt < D or ('dc_coupled' in mut and n_fault == 'stuck1')
            n_res = E if closed else (resid if 'backpower' in mut and resid > 0 else max(0, resid - 1))
            on = closed or n_res > 0
            if on and n_r is None: on_before_retire = True
            if accepted and n_r is not None and n_r < t: late_accept_after_retire = True
            if on and n_r is not None:
                lag = t - n_r
                sup = lag if sup is None or lag > sup else sup
                if lag >= BT: violations.append(name)
            ns = (t + 1, n_r, n_up, n_boot, n_clk + 1 if n_up else n_clk, n_outs, n_gr, n_arm, n_cnt,
                  n_fault, n_res, n_iss, n_loss, n_cons)
            if ns not in seen: seen.add(ns); q.append(ns)
    return {'states': len(seen), 'sup_on_lag_after_barrier': sup, 'bound_BT': BT,
            'violation': bool(violations), 'on_before_retire_reachable': on_before_retire,
            'late_pre_barrier_accept_after_retire': late_accept_after_retire}


MUTANTS = {
    'dc_coupled': 'drive is DC-coupled: a stuck-high pin holds the relay',
    'no_age': 'fence controller skips the challenge-age check',
    'accept_unfinalized': 'fence controller accepts a receipt without controller finality',
    'grant_after_retire': 'controller issues old-generation grants after the barrier',
    'backpower': 'a leak path keeps the holder powered after the relay opens (P_leak >= P_min)',
    'persist_table+unsigned_age': 'challenge table survives power loss while the clock restarts at 0',
}


def main_model():
    base = explore()
    cons = explore(consume=True)
    assert not base['violation'] and base['sup_on_lag_after_barrier'] == TIGHT
    assert base['on_before_retire_reachable'] and base['late_pre_barrier_accept_after_retire']
    assert cons['sup_on_lag_after_barrier'] == base['sup_on_lag_after_barrier']
    muts = {}
    for k, why in MUTANTS.items():
        m = explore(frozenset(k.split('+')))
        assert m['violation'], k
        muts[k] = {'meaning': why, 'violation': True, 'states': m['states']}
    # A table that survives a clock restart is unsafe even with a signed age check: the restarted clock
    # climbs back to an old issue value and the stale challenge looks fresh. Binding the boot nonce repairs it.
    persist_only = explore(frozenset({'persist_table'}))
    assert persist_only['violation']
    persist_bound = explore(frozenset({'persist_table', 'boot_bind'}))
    assert not persist_bound['violation'] and persist_bound['sup_on_lag_after_barrier'] == TIGHT
    return {'parameters_ticks': {'L': L, 'W': W, 'D': D, 'E': E, 'horizon': H, 'tight_discrete_lag': TIGHT},
            'profile': base, 'profile_with_once_only_consumption': cons,
            'consumption_changes_sup': False, 'mutants_all_violate': muts,
            'persist_table_with_signed_age_check': {'violation': True,
                'note': 'restarted clock re-reaches an old issue value; 0<=age does not prevent it'},
            'persist_table_with_boot_nonce': {'violation': False, 'sup': persist_bound['sup_on_lag_after_barrier']}}


# ---------------------------------------------------------------- 2oo2 series channels, single runaway fault
def two_channel(channels, runaway):
    """Accepts can occur only on ticks a < r + L (pre-barrier challenges age out). Runaway channels toggle forever."""
    s0 = (0, None, (None,) * channels, (D,) * channels, 0)
    seen = {s0}; q = deque([s0]); bad = False
    while q:
        t, r, arm, cnt, res = q.popleft()
        if t == H: continue
        opts = [('noop', r)]
        if r is None: opts.append(('retire', t))
        if r is None or t < r + L: opts.append(('accept', r))
        for name, nr in opts:
            narm = tuple(t + W for _ in arm) if name == 'accept' else arm
            ncnt = tuple(0 if (i in runaway or (narm[i] is not None and t < narm[i])) else min(D, cnt[i] + 1)
                         for i in range(channels))
            closed = all(c < D for c in ncnt)
            nres = E if closed else max(0, res - 1)
            if (closed or nres > 0) and nr is not None and t - nr >= BT: bad = True
            ns = (t + 1, nr, narm, ncnt, nres)
            if ns not in seen: seen.add(ns); q.append(ns)
    return {'channels': channels, 'runaway': sorted(runaway), 'violation': bad, 'states': len(seen)}


def series():
    rows = [two_channel(1, set()), two_channel(1, {0}), two_channel(2, set()), two_channel(2, {0}),
            two_channel(2, {0, 1})]
    v = [x['violation'] for x in rows]
    assert v == [False, True, False, False, True], v
    return {'rows': rows, 'reading': '1oo1 fails on one runaway channel; 2oo2 series contacts survive any single '
                                     'runaway; a common-cause runaway in both is outside the single-fault hypothesis'}


# ---------------------------------------------------------------- durable effects: fencing tokens at the store
def storage(write_before_ack=False):
    """Old writer has two token-1 writes in flight, deliverable any time. New owner advances the floor, then writes."""
    s0 = (frozenset({'o1', 'o2'}), 1, False, False, ())     # in-flight, floor, floor_acked, new_written, accepted
    seen = {s0}; q = deque([s0]); bad = False
    while q:
        fl, floor, ack, nw, acc = q.popleft()
        succ = []
        for w in sorted(fl):
            a = acc + ((w, 1),) if 1 >= floor else acc
            succ.append((fl - {w}, floor, ack, nw, a))
        if floor == 1: succ.append((fl, 2, True, nw, acc))
        if not nw and (ack or write_before_ack): succ.append((fl, floor, ack, True, acc + (('n1', 2),)))
        for s in succ:
            toks = [k for _, k in s[4]]
            if any(toks[i] == 2 and toks[j] == 1 for i in range(len(toks)) for j in range(i + 1, len(toks))):
                bad = True
            if s not in seen: seen.add(s); q.append(s)
    return {'write_before_floor_ack': write_before_ack, 'old_write_after_new_write': bad, 'states': len(seen)}


def store():
    ok, mut = storage(False), storage(True)
    assert not ok['old_write_after_new_write'] and mut['old_write_after_new_write']
    return {'profile': ok, 'mutant': mut}


# ---------------------------------------------------------------- the continuous-time bound
def timed():
    Lc, Wc, rho, Dh, Em, Pmin, Pleak, Qx = F(2), F(10), F(1, 100), F(1, 4), F(100), F(10), F(2), F(3, 4)
    B = (Lc + Wc) / (1 - rho) + Dh + Em / (Pmin - Pleak) + Qx
    # adversarial grid: issue u<=0, FC clock rate in [1-rho,1+rho], replay unlimited (no consumption)
    worst = None
    for a in (1 - rho, F(1), 1 + rho):
        for u in (F(-2), F(-1), F(0)):
            n = 0
            while True:
                v = u + n * F(1, 99)
                if a * (v - u) >= Lc: break
                n += 1
            last = v - F(1, 99)
            c = last + Wc / (1 - rho) + Dh + Em / (Pmin - Pleak) + Qx
            worst = c if worst is None or c > worst else worst
    assert worst < B
    return {'B_VRF': str(B), 'grid_worst': str(worst), 'formula': '(L+W)/(1-rho) + D_hold + E_max/(P_min-P_leak) + Q_ext',
            'synthetic_not_measured': True}


if __name__ == '__main__':
    out = {'main': main_model(), 'series_2oo2': series(), 'storage_fencing': store(), 'timed': timed(),
           'hardware_operations_attempted': False, 'completion': False}
    print(json.dumps(out, sort_keys=True, indent=2))
