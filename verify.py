#!/usr/bin/env python3
"""
Standalone verification of the *context-dependent exchange* improvement to the
700-dimensional C_7 zero-error lower-bound certificate.

What this verifier does (standard library only; it imports no upstream or
search code):

 1. Reads the *fixed* upstream construction from --upstream (default ./upstream):
    construction.json (slots, per-pattern j/q, label codes per k),
    base_c7.json (the 5-dimensional base family), certificate.txt (old M, d).
    It also reads the candidate *exchange certificate* exchanges.json and the
    claimed improved cardinality.txt.

 2. Rebuilds the 5-dimensional base family and its per-coordinate flags directly
    from base_c7.json, forms the s* automorphism, and for every exchange entry
    [gain, axis, prefix, RM, ADD] independently:
      - checks RM is present in the axis fibre of that prefix and ADD is new;
      - checks the 1-for-1 swap keeps the fibre independent (each ADD is
        non-confusable with the kept fibre) and ADD words are pairwise separated;
      - checks the modified prefixes of each (k, axis) are pairwise separated;
      - recomputes the q-gain by parity/convolution of the per-family flag
        statistics and requires it to equal the stored gain (and the key total).

 3. Re-implements the profile recursion (pgao / phet / S3b / K4a terminal code)
    from scratch and reproduces the *old* integer M exactly from construction.json
    (calibration against certificate.txt), then applies the exchange gains to the
    pattern q's and to the amended J15 (used as both H and V in P15A8) and
    recomputes the *new* M, comparing it with cardinality.txt.

Nothing here trusts the search integers: gains and M are recomputed.
"""
import argparse, json, os, sys, math, itertools, time
from decimal import Decimal, getcontext

getcontext().prec = 80

# ----------------------------------------------------------------------------
# Fixed upstream base-gadget anchors (not provided by the search).
#   Jp     : Tandon's / Gao's 10-dim J+ = (j, q=count outside X0)      [verify.py]
#   J15    : the 15-dim flat J15 codebook = (j, q)                     [verify.py]
#   X10, G15X_X, G15h_X : auxiliary codebook (j,q) of the base gadgets  [symbase]
# These are properties of the fixed construction; the exchanges never change
# gadget shapes, only pattern q's.  They reproduce certificate.txt exactly.
# ----------------------------------------------------------------------------
JP = (134753, 27512)
J15 = (49496015, 12843063)
X10 = (134689, 28980)
G15X_X = (49430863, 14088465)
G15H_X = (49433743, 14047245)


# ----------------------------- small algebra --------------------------------
def prof(a, t, s, o, h, v):
    assert min(a, t, s, o, h, v) >= 0 and t <= a and o + h + v == s, (a, t, s, o, h, v)
    return (a, t, s, o, h, v)


def psig(p):
    a, t, s, o, h, v = p
    return (a, t, s, o, v, h)


def pgao(L, R):
    a1, t1, s1, o1, h1, v1 = L
    a2, t2, s2, o2, h2, v2 = R
    return prof((a1 - t1) * (a2 - t2) + t1 * s2 + s1 * t2,
                t1 * o2 + o1 * t2, s1 * s2,
                o1 * o2 + (h1 + v1) * (h2 + v2),
                h1 * o2 + o1 * v2, v1 * o2 + o1 * h2)


def phet(L, R, J0, JH, JV):
    aL, tL, sL, oL, hL, vL = L
    aR, tR, sR, oR, hR, vR = R
    j0, o0, h0, v0 = J0
    jH, qH = JH
    jV, qV = JV
    return prof((aL - tL) * (aR - tR) + tL * sR + sL * tR,
                tL * oR + oL * tR,
                j0 * oR + jH * hR + jV * vR,
                o0 * oR + qH * hR + qV * vR,
                h0 * oR + (jV - qV) * vR,
                v0 * oR + (jH - qH) * hR)


def aux(g):
    return (g[2], g[3], g[4], g[5])


def split_top(s):
    out, d, cur = [], 0, ''
    for ch in s:
        if ch in '<[(':
            d += 1
        if ch in '>])':
            d -= 1
        if ch == ',' and d == 0:
            out.append(cur)
            cur = ''
        else:
            cur += ch
    out.append(cur)
    return out


def norm_pat(nm):
    if nm.startswith('S<'):
        a, b, p = split_top(nm[2:-1])
        return 'N<%s,%s>' % (norm_pat(p), b)
    if nm.startswith('N<'):
        q, c = split_top(nm[2:-1])
        return 'N<%s,%s>' % (norm_pat(q), c)
    return nm


# ----------------------------- terminal data --------------------------------
S3B = {
    'B': ['BBB', 'BHA', 'NAV', 'NDH', 'NVD', 'ABH', 'AHN', 'AHD', 'DBV', 'DVN',
          'DVD', 'HND', 'HDN', 'HDD', 'VNA', 'VAB', 'VDA'],
    'N': ['BVD', 'NNN', 'NVA', 'ANH', 'ADH', 'AHN', 'DNV', 'DDH', 'DHN', 'HVD'],
    'A': ['NBA', 'NAN', 'ABB', 'AAV', 'AHA'],
    'D': ['NBD', 'NDN', 'DBB', 'DAV', 'DHA'],
    'O': [],
    'H': ['NNH', 'NHN', 'HNN', 'HVV'],
    'V': ['NNV', 'NVN', 'VNN', 'VVV'],
}
K4A = ['BBBB', 'BNVB', 'BAHB', 'BDVB', 'BHNB', 'BHDB', 'BVAB', 'NBBV', 'NNVH',
       'NAVH', 'NDHH', 'NHNH', 'NHAH', 'NVDV', 'ABBV', 'ANHH', 'AAVH', 'ADHH',
       'AHAH', 'AVNH', 'AVDH', 'DBBH', 'DNVV', 'DAVV', 'DDHV', 'DHNV', 'DHAV',
       'DVDV', 'HBBA', 'HNVD', 'HAHD', 'HAVN', 'HDHN', 'HDVD', 'HHNN', 'HHND',
       'HHAN', 'HHDD', 'HVAD', 'HVDN', 'VBBN', 'VBBD', 'VNVN', 'VNVA', 'VAHA',
       'VDVA', 'VHDA', 'VVNA', 'VVAA']
LAB = 'BNADOHV'


def Phi(p):
    a, t, s, o, h, v = p
    return (a - t, o, v, h, t, t, t)


def rule(R, vs):
    return tuple(sum(math.prod(v[LAB.index(c)] for c, v in zip(w, vs)) for w in R[l])
                 for l in LAB)


def code(K, vs):
    return sum(math.prod(v[LAB.index(c)] for c, v in zip(w, vs)) for w in K)


def topM(p0, p1, p2):
    return code(K4A, [rule(S3B, [Phi(p0), Phi(p1), Phi(p2)])] * 4)


class Built:
    """BASEDATA plus the profile recursion (re-implementation of the upstream
    prof.py semantics) using only the derived base constants."""
    def __init__(self):
        assert G5PROFILE is not None, 'call build_base() before Built()'
        self.gad, self.gm, self.pat, self.pm = self._basedata()

    def _basedata(self):
        # real G5 profile from the physical families
        p5 = G5PROFILE
        G5 = p5; sG5 = psig(p5)
        G10 = pgao(p5, p5); G10A = pgao(sG5, p5); G10D = pgao(p5, sG5)
        G15X = pgao(G10, p5); G15AX = pgao(G10A, p5); G15DX = pgao(G10D, sG5)
        G15h = phet(G10, p5, aux(G10), JP, JP)
        G15Ah = phet(G10A, p5, aux(G10A), JP, X10)
        G15Dh = phet(G10D, sG5, aux(G10D), X10, JP)
        gad = {'G5': G5, 'G10': G10, 'G10A': G10A, 'G10D': G10D, 'G15X': G15X,
               'G15AX': G15AX, 'G15DX': G15DX, 'G15h': G15h, 'G15Ah': G15Ah,
               'G15Dh': G15Dh}
        for k in list(gad):
            gad['s' + k] = psig(gad[k])
        gm = {'G5': 1, 'G10': 2, 'G10A': 2, 'G10D': 2, 'G15X': 3, 'G15AX': 3,
              'G15DX': 3, 'G15h': 3, 'G15Ah': 3, 'G15Dh': 3}
        gm.update({'s' + k: v for k, v in list(gm.items())})
        pat = {'P10': (G10, aux(G10), JP, JP),
               'P10A': (G10A, aux(G10A), JP, X10),
               'P10D': (G10D, aux(G10D), X10, JP),
               'P15X': (G15X, aux(G15h), J15, J15),
               'P15A8': (G15AX, aux(G15Ah), J15, J15),
               'P15Ah': (G15AX, aux(G15Ah), J15, G15X_X),
               'P15A5': (G15AX, aux(G15Ah), J15, G15H_X),
               'P15D': (G15DX, aux(G15Dh), G15H_X, J15)}
        pm = {'P10': 2, 'P10A': 2, 'P10D': 2, 'P15X': 3, 'P15A8': 3,
              'P15Ah': 3, 'P15A5': 3, 'P15D': 3}
        self.reg = {'GAD': gad, 'GM': gm, 'PAT': pat, 'PM': pm}
        return gad, gm, pat, pm

    def apply_j15(self, gain):
        """Amend every PAT codebook whose (j,q) equals J15 (used by P15A8 etc.),
        bumping q by gain on the H and/or V side. Returns the amended PAT dict."""
        newpat = {}
        for k, (L, J0, JH, JV) in self.pat.items():
            nH = (JH[0], JH[1] + gain) if tuple(JH) == J15 else JH
            nV = (JV[0], JV[1] + gain) if tuple(JV) == J15 else JV
            newpat[k] = (L, J0, nH, nV)
        return newpat

    def gdim(self, nm):
        if nm in self.gm:
            return self.gm[nm]
        if nm.startswith('s('):
            return self.gdim(nm[2:-1])
        if nm.startswith('Gao('):
            a, b = split_top(nm[4:-1])
            return self.gdim(a) + self.gdim(b)
        dep = 0
        for i, ch in enumerate(nm):
            if ch == '[':
                dep += 1
            if ch == ']':
                dep -= 1
                if dep == 0:
                    break
        return self.pdim(nm[2:i]) + self.gdim(nm[i + 2:-1])

    def pdim(self, nm):
        nm = norm_pat(nm)
        if nm in self.pm:
            return self.pm[nm]
        q, c = split_top(nm[2:-1])
        return self.pdim(q) + self.gdim(c)

    def world(self, JQ, pat):
        return _World(JQ, self, pat)


class _World:
    def __init__(self, JQ, B, pat):
        self.JQ = {norm_pat(k): v for k, v in JQ.items()}
        self.B = B
        self.pat = pat
        self.pc = {}
        self.gc = {}

    def gp(self, nm):
        if nm in self.gc:
            return self.gc[nm]
        B = self.B
        if nm in B.gad:
            r = B.gad[nm]
        elif nm.startswith('s('):
            r = psig(self.gp(nm[2:-1]))
        elif nm.startswith('Gao('):
            a, b = split_top(nm[4:-1])
            r = pgao(self.gp(a), self.gp(b))
        elif nm.startswith('H['):
            dep = 0
            for i, ch in enumerate(nm):
                if ch == '[':
                    dep += 1
                if ch == ']':
                    dep -= 1
                    if dep == 0:
                        break
            Lp, J0, JH, JV = self.pp(nm[2:i])
            r = phet(Lp, self.gp(nm[i + 2:-1]), J0, JH, JV)
        else:
            raise KeyError(nm)
        self.gc[nm] = r
        return r

    def pp(self, nm):
        nm = norm_pat(nm)
        if nm in self.pc:
            return self.pc[nm]
        if nm in self.pat:
            r = self.pat[nm]
        else:
            q, c = split_top(nm[2:-1])
            Q = self.pp(q)
            C = self.gp(c)
            Lp = pgao(Q[0], C)
            J0 = phet(Q[0], C, Q[1], Q[2], Q[3])
            jq = self.JQ[nm]
            r = (Lp, (J0[2], J0[3], J0[4], J0[5]), jq, jq)
        self.pc[nm] = r
        return r


# ----------------------------- physical layer -------------------------------
N5 = 7 ** 5
_OFFS = list(itertools.product((-1, 0, 1), repeat=5))
_SEP = {frozenset(p) for p in ('BO', 'BH', 'BV', 'NA', 'ND', 'NO', 'NH', 'NV',
                               'AD', 'AH', 'DV')}


def _dec(c):
    return tuple((c // 7 ** j) % 7 for j in range(5))


def _enc(w):
    return sum((x % 7) * 7 ** j for j, x in enumerate(w))


CO = [_dec(i) for i in range(N5)]


def _dilate(S):
    m = [False] * N5
    for s in S:
        cs = CO[s]
        for o in _OFFS:
            m[_enc(tuple((cs[i] + o[i]) % 7 for i in range(5)))] = True
    return m


def confusable(a, b):
    ca, cb = CO[a], CO[b]
    return all(((ca[i] - cb[i]) % 7) in (0, 1, 6) for i in range(5))


def gap(u, v):
    return any(frozenset((a, b)) in _SEP for a, b in zip(u, v))


G5PROFILE = None  # filled by build_base()


class Base:
    pass


def build_base(data):
    """Derive the five G5 families, family sizes, per-coordinate flags and the
    s* permutation purely from base_c7.json."""
    global G5PROFILE
    I = set(data['I0'])
    X = set(data['X'])
    Rc = {a for a, _ in map(tuple, data['private_pairs'])}
    PH = set(data['PH']); PV = set(data['PV'])
    B = I - Rc
    NH = _dilate(PH); NV = _dilate(PV)
    X0 = {x for x in X if not NH[x] and not NV[x]}
    XH = {x for x in X if NH[x] and not NV[x]}
    XV = {x for x in X if NV[x] and not NH[x]}
    assert not any(NH[x] and NV[x] for x in X), 'X split is not a partition'
    FAM = {'B': B, 'N': X0, 'A': XV, 'D': XH, 'O': Rc, 'H': PH, 'V': PV}
    G5PROFILE = (len(I), len(Rc), len(X), len(X0), len(XH), len(XV))
    NX0 = _dilate(X0); NXH = _dilate(XH); NXV = _dilate(XV)
    baseflag = [(1 if NX0[c] else 0) + (2 if (NXH[c] or NXV[c]) else 0)
                for c in range(N5)]

    def sstar(c):
        x = CO[c]
        return _enc((x[0], (2 - x[2]) % 7, x[4], x[1], (2 - x[3]) % 7))

    flag = [baseflag[sstar(c)] for c in range(N5)]
    b = Base()
    b.FAM = FAM
    b.flag = flag
    b.sizes = {k: len(v) for k, v in FAM.items()}
    return b


_LAB2 = {c: i for i, c in enumerate('BNADOHV')}


def q4_for(base, prefix):
    """Parity/convolution q-vector for a context prefix (all-'s' types).
    Returns a 4-tuple indexed by the current-axis coordinate's flag value."""
    # per-family flag histogram
    stat_fam = {}
    for lab, S in base.FAM.items():
        cnt = [0, 0, 0, 0]
        for c in S:
            cnt[base.flag[c]] += 1
        stat_fam[lab] = (sum(cnt), sum(cnt[1:]), cnt[1] + cnt[2], cnt[1] - cnt[2])
    x = [1, 1, 1, 1]
    for lab in prefix:
        st = stat_fam[lab]
        x = [x[i] * st[i] for i in range(4)]
    allp, live, single, sign = x
    return (allp,
            allp - live + (single - sign) // 2,
            allp - live + (single + sign) // 2,
            allp - live)


# ----------------------------- main ----------------------------------------
def main():
    ap = argparse.ArgumentParser(description=__doc__)
    here = os.path.dirname(os.path.abspath(__file__))
    ap.add_argument('--upstream', default=os.path.join(here, 'upstream'),
                    help='directory with c7/ fixed input data (or its parent)')
    ap.add_argument('--exchanges', default=os.path.join(here, 'exchanges.json'))
    ap.add_argument('--cardinality', default=os.path.join(here, 'cardinality.txt'))
    args = ap.parse_args()
    t0 = time.time()

    up = args.upstream
    # accept either .../upstream or .../upstream/c7
    if os.path.isdir(os.path.join(up, 'c7')):
        c7 = os.path.join(up, 'c7')
    else:
        c7 = up
    cons = json.load(open(os.path.join(c7, 'construction.json')))
    basejson = json.load(open(os.path.join(c7, 'base_c7.json')))
    cert = open(os.path.join(c7, 'certificate.txt')).read().split()
    assert len(cert) == 2, 'certificate.txt must be "d M"'
    cert_d, cert_M = int(cert[0]), int(cert[1])
    eq = json.load(open(args.exchanges))
    sstar_spec = [[[0, 2, 4, 1, 3], [1, -1, 1, 1, -1]], [0, 2, 0, 0, 2]]
    j15 = json.load(open(os.path.join(c7, 'family_codes.json')))['J15']
    assert j15['auts'] == [sstar_spec] * 3 and set(j15['words']) == set(cons['codes']['3'])
    assert all(a == sstar_spec or a == 'T' for sp in cons['patterns'].values() for a in sp['auts'])

    print('== base family (from base_c7.json) ==')
    base = build_base(basejson)
    print('   family sizes B,N,A,D,O,H,V =',
          [base.sizes[l] for l in 'BNADOHV'])
    print('   G5 profile =', G5PROFILE)
    assert G5PROFILE == (367, 8, 367, 322, 26, 19), G5PROFILE

    # ---------------- physical + q-gain verification of exchanges ----------
    print('== exchange certificate (physical independence + q-gain) ==')
    codes = {int(k): v for k, v in cons['codes'].items()}
    total_entries = 0
    fail = {k: 0 for k in ('rm_missing', 'add_in_fibre', 'add_kept_conflict',
                           'add_pair_conflict', 'prefix_not_separated',
                           'qgain_mismatch', 'key_total_mismatch',
                           'rm_add_size', 'axis_range')}

    # Include all original contexts, not just the contexts being edited. Bitsets
    # make the rival-context test exact without enumerating physical long words.
    neighborhood = {lab: _dilate(group) for lab, group in base.FAM.items()}
    allowed_sizes = {3, 4, 5, 6, 7, 9}
    assert set(eq) == {str(k) + 's' * k for k in allowed_sizes}

    for key, val in eq.items():
        if not (isinstance(val, list) and len(val) == 2):
            raise SystemExit('bad exchanges entry for key %r' % key)
        keytotal, entries = val
        k = int(key[0])
        # group entries by axis for prefix-separation check
        by_axis = {}
        for e in entries:
            by_axis.setdefault(e[1], []).append(e)
        if len(by_axis) != 1:
            raise ValueError(f'{key}: simultaneous edits on different axes are not certified')
        axis = next(iter(by_axis))
        contexts = {}
        for w in codes[k]:
            contexts.setdefault(w[:axis] + w[axis + 1:], set()).add(w[axis])
        prefixes = list(contexts)
        prefix_id = {p: j for j, p in enumerate(prefixes)}
        conflict = [{l: sum(1 << j for j, p in enumerate(prefixes)
                            if frozenset((l, p[t])) not in _SEP) for l in LAB}
                    for t in range(k - 1)]
        axes = {l: sum(1 << j for j, p in enumerate(prefixes) if l in contexts[p]) for l in LAB}
        sum_gain = 0
        for axis, ents in by_axis.items():
            mods = [e[2] for e in ents]
            for a, b in itertools.combinations(mods, 2):
                if not gap(a, b):
                    fail['prefix_not_separated'] += 1
        for e in entries:
            gain, axis, prefix, RM, ADD = e
            total_entries += 1
            if not (0 <= axis < k):
                fail['axis_range'] += 1
                continue
            if (not RM or len(set(RM)) != len(RM) or len(set(ADD)) != len(ADD)
                    or len(RM) != len(ADD) or any(not 0 <= x < N5 for x in RM + ADD)):
                raise ValueError(f'{key} {prefix}: invalid physical exchange')
            fib = set.union(*(base.FAM[l] for l in contexts[prefix]))
            rivals = ((1 << len(prefixes)) - 1) ^ (1 << prefix_id[prefix])
            for t, lab in enumerate(prefix):
                rivals &= conflict[t][lab]
            for lab, members in axes.items():
                if members & rivals and any(neighborhood[lab][x] for x in ADD):
                    raise ValueError(f'{key} {prefix}: insertion conflicts with another context')
            if not all(x in fib for x in RM):
                fail['rm_missing'] += 1
            if any(x in fib for x in ADD):
                fail['add_in_fibre'] += 1
            kept = fib - set(RM)
            for x in ADD:
                if any(confusable(x, c) for c in kept):
                    fail['add_kept_conflict'] += 1
            for x, y in itertools.combinations(ADD, 2):
                if confusable(x, y):
                    fail['add_pair_conflict'] += 1
            q4 = q4_for(base, prefix)
            gchk = sum(q4[base.flag[x]] for x in ADD) - sum(q4[base.flag[x]] for x in RM)
            if gchk != gain:
                fail['qgain_mismatch'] += 1
            sum_gain += gain
        if sum_gain != keytotal:
            fail['key_total_mismatch'] += 1

    bad = sum(fail.values())
    print('   entries checked:', total_entries, ' keys:', len(eq))
    print('   failures:', {k: v for k, v in fail.items() if v})

    # ---------------- recompute old and new M ------------------------------
    print('== recompute slot counts (own profile recursion) ==')
    B = Built()
    # sanity: derived base constants match the fixed anchors used above
    assert B.gad['G15Ah'] == (49495055, 2504616, 49432527, 35304230, 5948463, 8179834)
    JQ0 = {nm: (sp['j'], sp['q']) for nm, sp in cons['patterns'].items()}
    slots = cons['slots']
    d = 20 * sum(B.gdim(s) for s in slots)
    assert d == cert_d, (d, cert_d)

    def compute(JQ, pat):
        return topM(*[B.world(JQ, pat).gp(s) for s in slots])

    M_old = compute(JQ0, B.pat)
    print('   old M == certificate.txt:', str(M_old) == str(cert_M))

    # apply exchange gains to pattern q's (matched by k + automorphism type)
    JQ = {}
    matched = 0
    for nm, sp in cons['patterns'].items():
        typ = ''.join('T' if a == 'T' else 's' for a in sp['auts'])
        g = eq.get(str(sp['k']) + typ, [0])[0]
        if str(sp['k']) + typ in eq:
            matched += 1
        JQ[nm] = (sp['j'], sp['q'] + g)
    g3 = eq['3sss'][0]
    pat_new = B.apply_j15(g3)
    M_new = compute(JQ, pat_new)
    rate_old = (Decimal(M_old).ln() / d).exp()
    rate_new = (Decimal(M_new).ln() / d).exp()
    print('   patterns receiving a q-gain:', matched, ' 3-copy J15 gain:', g3)
    print('   d =', d)
    print('   new M  =', M_new)
    print('   old rate =', str(rate_old)[:24])
    print('   new rate =', str(rate_new)[:24])

    claim_d, claim_M = map(int, open(args.cardinality).read().split())
    card_ok = (d, M_new) == (claim_d, claim_M)
    print('   new M == cardinality.txt:', card_ok)

    dt = time.time() - t0
    ok = (bad == 0 and d == cert_d == 700 and M_old == cert_M and M_new > M_old
          and card_ok and M_new * 10**(16*d) > 32588405908346459**d)
    print('\n== RESULT:', 'PASS' if ok else 'FAIL', '==')
    print('   scope: physical validity of', total_entries,
          'exchanges; q-gains recomputed; old/new M recomputed from scratch')
    print('   verification time: %.1f s' % dt)
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main())
