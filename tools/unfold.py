"""usage: tools/unfold.py file.gd ...   Turns packed one-line loops into proper blocks.
A loop keeps the statements that use its variable (or something made from it) and ends at the first one that does not."""
import re, sys
def split(s, seps):
    out, d, q, cur, i = [], 0, None, '', 0
    while i < len(s):
        c = s[i]
        if q:
            cur += c
            if c == '\\': i += 1; cur += s[i]
            elif c == q: q = None
        elif c in '"\'': q = c; cur += c
        elif c in '([{': d += 1; cur += c
        elif c in ')]}': d -= 1; cur += c
        elif c == '#' and d == 0: cur += s[i:]; break
        elif c in seps and d == 0:
            if c == ':' and s[i+1:i+2] == '=': cur += c
            else: out.append(cur); cur = ''; 
            if c == ':' and s[i+1:i+2] != '=': out.append(s[i+1:]); return out
        else: cur += c
        i += 1
    out.append(cur); return out
def head(t):
    t = t.strip()
    if re.match(r'(for|if|elif|else|while|match)\b|"[^"]*"(, "[^"]*")*:|_:', t) or t.startswith(('static func', 'func ')):
        if t.startswith(('static func', 'func ')):
            m = re.match(r'.*?\)\s*(->\s*\w+)?\s*:', t); return (t[:m.end()-1], t[m.end():].strip()) if m else None
        p = split(t, ':')
        if len(p) == 2 and t.startswith('for ') and ' in ' not in p[0]: q = split(p[1], ':'); return p[0].strip() + ': ' + q[0].strip(), q[1].strip()
        if len(p) == 2: return p[0].strip(), p[1].strip()
    return None
def words(t): return set(re.findall(r'(?<![\w."])[A-Za-z_]\w*', re.sub(r'"[^"]*"', '""', t)))
def bound(t):
    return set(re.findall(r'\bfor (\w+)\b', t)) | set(re.findall(r'\bvar (\w+)', t)) 
def refs(t):
    # names used that the statement does not itself bring along
    h = head(t)
    if h and h[0].startswith('for '):
        v, ex = re.match(r'for (\w+)(?:: \w+)? in (.*)', h[0]).groups(); return words(ex) | (refs(h[1]) - {v})
    m = re.match(r'\s*var (\w+)(.*)', t)
    if m: return words(m.group(2))
    if h: return words(h[0]) | refs(h[1])
    return words(t)
def later(T, scope):
    # does this statement, or one after it, still need something the loop made?
    live = set(scope)
    for t in T:
        if refs(t) & live: return True
        for b in re.findall(r'\bfor (\w+)\b|\bvar (\w+)', re.sub(r'"[^"]*"', '""', t)): live -= set(b)
        if not live: return False
    return False
def block(T, scope, ind, out):
    first = True
    while T:
        t = T[0].strip()
        if not t: T.pop(0); continue
        if not first and scope is not None and t != 'continue' and not later(T, scope): return 0
        h = head(t) if not re.match(r'var \w+ :?= func', t) else None
        if re.match(r'var \w+ :?= func', t): out.append('\t'*ind + '; '.join(x.strip() for x in T)); T.clear(); return 0
        first = False
        if h:
            out.append('\t'*ind + h[0] + ':')
            if h[1] == '' or h[1].startswith('#'): T.pop(0); return 1
            T[0] = h[1]
            if h[0].startswith('for '): s = {re.match(r'for (\w+)', h[0]).group(1)}
            elif h[0].startswith(('if', 'elif', 'else')): s = scope
            else: s = None
            k = block(T, s, ind + 1, out)
            if k: return k + 1
            continue
        T.pop(0); out.append('\t'*ind + t); m = re.match(r'var (\w+)', t)
        if m and scope is not None: scope.add(m.group(1))
    return 0
for f in sys.argv[1:]:
    L = open(f, encoding='utf8').read().split('\n'); out = []; shift = []
    for s in L:
        ind = len(s) - len(s.lstrip('\t')); t = s.strip()
        while shift and ind <= shift[-1][0] and t: shift.pop()
        ex = sum(x[1] for x in shift)
        if not t or t.startswith(('#', 'extends', 'class_name', 'const', 'static var')): out.append(s); continue
        k = block(split(t, ';'), None, ind + ex, out)
        if k > 1: shift.append((ind, k - 1))
    open(f, 'w', encoding='utf8', newline='\n').write('\n'.join(out))
