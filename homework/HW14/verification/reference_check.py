"""Independent Python reference checks (AI-assisted).
Not a Lean compiler: these checks do not validate Lean syntax or proofs.
Church constants are read from the actual Church.lean constructor expressions.
Python 3.10+; no third-party dependencies.
"""
from pathlib import Path
import re
from itertools import product


def B(i): return ('b', i)
def F(x): return ('f', x)
def L(t): return ('l', t)
def A(f, a): return ('a', f, a)


def lower(term, env=()):
    tag, *v = term
    if tag == 'v': return B(env.index(v[0])) if v[0] in env else F(v[0])
    if tag == 'n': return L(lower(v[1], (v[0], *env)))
    return A(lower(v[0], env), lower(v[1], env))


def shift(t, by, cutoff=0):
    tag, *v = t
    if tag == 'b': return B(v[0] + by if v[0] >= cutoff else v[0])
    if tag == 'f': return t
    if tag == 'l': return L(shift(v[0], by, cutoff + 1))
    return A(*(shift(x, by, cutoff) for x in v))


def subst(t, k, replacement):
    tag, *v = t
    if tag == 'b':
        return replacement if v[0] == k else B(v[0] - (v[0] > k))
    if tag == 'f': return t
    if tag == 'l': return L(subst(v[0], k+1, shift(replacement, 1)))
    return A(*(subst(x, k, replacement) for x in v))


def step(t):
    tag, *v = t
    if tag in ('b', 'f'): return None
    if tag == 'l':
        u = step(v[0])
        return L(u) if u is not None else None
    f, a = v
    if f[0] == 'l': return subst(f[1], 0, a)
    u = step(f)
    if u is not None: return A(u, a)
    u = step(a)
    return A(f, u) if u is not None else None


def normalize(t, fuel=100):
    for count in range(fuel+1):
        u = step(t)
        if u is None: return t, count, 'normal'
        if count == fuel: return t, count, 'exhausted'
        t = u


def church(n):
    body = B(0)
    for _ in range(n): body = A(B(1), body)
    return L(L(body))


def pretty(t):
    tag, *v = t
    if tag == 'b': return '#' + str(v[0])
    if tag == 'f': return '$' + v[0]
    if tag == 'l': return '(λ. ' + pretty(v[0]) + ')'
    return '(' + pretty(v[0]) + ' ' + pretty(v[1]) + ')'


# Parse the simple prefix constructor syntax used in Church.lean.
source = (Path(__file__).resolve().parents[1] / 'LambdaCalc' / 'Church.lean').read_text(encoding='utf-8')
constants = {}


def read_constant(name):
    expression = re.search(rf'^def {name} : Term :=\s*([^\n]*(?:\n +[^\n]+)*)', source, re.M).group(1)
    tokens = re.findall(r'\.\w+|\w+|[()]', expression)
    it = iter(tokens)
    def parse(tok):
        if tok == '(':
            v = parse(next(it))
            assert next(it) == ')'
            return v
        if tok == '.bvar': return B(int(next(it)))
        if tok == '.lam': return L(parse(next(it)))
        if tok == '.app': return A(parse(next(it)), parse(next(it)))
        return constants[tok]
    term = parse(next(it))
    assert next(it, None) is None, (name, expression)
    constants[name] = term
    return term


I, K, S, T, FF, IF, NOT, AND, OR, SUCC, ADD, MUL = [read_constant(n) for n in (
    'identity', 'konst', 'combinatorS', 'churchTrue', 'churchFalse', 'churchIf',
    'churchNot', 'churchAnd', 'churchOr', 'churchSucc', 'churchAdd', 'churchMul')]
self_app = L(A(B(0), B(0)))
omega = A(self_app, self_app)
app2 = lambda f, a, b: A(A(f, a), b)
app3 = lambda f, a, b, c: A(app2(f, a, b), c)
count = 0


def check(label, actual, expected):
    global count
    assert actual == expected, (label, actual, expected)
    count += 1


def result(label, term, expected, fuel=100):
    r, n, status = normalize(term, fuel)
    check(label, (r, status), (expected, 'normal'))
    return n


check('alpha', lower(('n','x',('v','x'))), lower(('n','y',('v','y'))))
check('free vs bound', lower(('n','x',('v','y'))) != lower(('n','y',('v','y'))), True)
check('shadowing', lower(('n','x',('n','x',('v','x')))), L(L(B(0))))
capture = lower(('a',('n','x',('n','y',('v','x'))),('v','y')))
result('free variable capture avoidance', capture, L(F('y')))
result('bound variable capture avoidance', L(A(L(L(B(1))),B(0))), L(L(B(1))))
result('decrement outer index', L(A(L(B(1)),F('a'))), L(B(0)))
result('identity', A(I,F('a')), F('a'))
result('K discards omega', app2(K,F('a'),omega), F('a'))
result('SKK', app2(S,K,K), I)
check('omega step', step(omega), omega)
check('omega fuel', normalize(omega,12), (omega,12,'exhausted'))
check('zero fuel normal', normalize(I,0), (I,0,'normal'))
check('zero fuel exhausted', normalize(omega,0), (omega,0,'exhausted'))
check('exact fuel', normalize(A(I,F('a')),1), (F('a'),1,'normal'))
for b in (False,True):
    result(f'NOT {b}', A(NOT,T if b else FF), FF if b else T)
for p,q in product((False,True),repeat=2):
    x,y = (T if b else FF for b in (p,q))
    result(f'AND {p} {q}', app2(AND,x,y), T if p and q else FF)
    result(f'OR {p} {q}', app2(OR,x,y), T if p or q else FF)
result('IF TRUE', app3(IF,T,F('yes'),omega), F('yes'))
result('IF FALSE', app3(IF,FF,omega,F('no')), F('no'))
for m in range(6):
    result(f'SUCC {m}', A(SUCC,church(m)), church(m+1))
for m,n in product(range(6),repeat=2):
    result(f'ADD {m} {n}', app2(ADD,church(m),church(n)), church(m+n),200)
    result(f'MUL {m} {n}', app2(MUL,church(m),church(n)), church(m*n),200)
print(f'PASS: {count} independent semantic checks; Lean compilation NOT tested.')
for name,t in [('I a', A(I,F('a'))), ('Capture',capture),('SKK',app2(S,K,K)),
               ('SUCC 2', A(SUCC,church(2))), ('ADD 2 3',app2(ADD,church(2),church(3))),
               ('MUL 2 3',app2(MUL,church(2),church(3))), ('Omega',omega)]:
    r,steps,status=normalize(t,10 if name=='Omega' else 200)
    print(f'{name}: {pretty(r)} | {steps} | {status}')
