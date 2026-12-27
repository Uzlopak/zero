#!/usr/bin/env python3
# Emulates the instruction subset of the dflash2_bf16 kernels with concrete integers and symbolic floats.
# Every address is bounds checked, every output is an expression tree (operand order kept).
import re, sys

W = 16  # halfwords a register

INTERN = {}
def node(*t):
    i = INTERN.get(t)
    if i is None:
        i = INTERN[t] = len(INTERN)
    return ('e', i)

class Emu:
    def __init__(self, path):
        lines = []
        self.labels = {}
        for raw in open(path):
            s = raw.split('//')[0].strip()
            if not s:
                continue
            m = re.match(r'^(L\d+):$', s)
            if m:
                self.labels[m.group(1)] = len(lines)
                continue
            lines.append(s)
        self.code = []
        for s in lines:
            swsb = ''
            m = re.search(r'\{([^}]*)\}', s)
            if m:
                swsb = m.group(1)
                s = s[:m.start()].strip()
            pred = None
            m = re.match(r'^\((W)?&?(!?f\d\.\d)?\)\s*', s)
            if m:
                pred = m.group(2)
                s = s[m.end():]
            t = s.split()
            self.code.append((pred, t[0], t[1:], swsb, s))

    def run_thread(self, buf, args, gx, gy, tid, trace):
        m, k, n = args
        reg = [[0] * W for _ in range(256)]   # halfword cells: int or ('w',i) or ('f',sym,half)
        flags = {}
        acc = {}

        def setd(r, sub, v):  # dword index
            base = r * W + sub * 2
            if isinstance(v, int):
                v &= 0xffffffff
                cells = [v & 0xffff, v >> 16]
            elif v[0] == 'w2':
                cells = [v[1], v[2]]
            else:
                cells = [('f', v, 0), ('f', v, 1)]
            for i, c in enumerate(cells):
                reg[(base + i) // W][(base + i) % W] = c

        def cell(i):
            return reg[i // W][i % W]

        def getd(r, sub):
            base = r * W + sub * 2
            a, b = cell(base), cell(base + 1)
            if isinstance(a, int) and isinstance(b, int):
                return a | (b << 16)
            if isinstance(a, tuple) and a[0] == 'f':
                assert b == ('f', a[1], 1) and a[2] == 0, ('torn', r, sub, a, b)
                return a[1]
            return ('w2', a, b)

        def getw(r, sub):
            return cell(r * W + sub)

        def setw(r, sub, v):
            i = r * W + sub
            reg[i // W][i % W] = v

        size = {'ud': 4, 'd': 4, 'f': 4, 'uw': 2, 'w': 2, 'ub': 1, 'bf': 2}

        def operand(text, width):
            # returns list of lane values
            neg = text.startswith('-')
            if neg:
                text = text[1:]
            mm = re.match(r'^(0x[0-9A-Fa-f]+|-?\d+(\.\d+f)?|0\.0):(\w+)$', text)
            if text.endswith(':v'):
                v = int(text[:-2], 16)
                return [(v >> (4 * i)) & 0xf for i in range(width)], 'w'
            if mm:
                if mm.group(3) == 'f':
                    return [float(mm.group(1))] * width, 'f'
                return [int(mm.group(1), 0) * (-1 if neg else 1)] * width, mm.group(3)
            mm = re.match(r'^r(\d+)\.(\d+)<([\d;,]+)>:(\w+)$', text)
            assert mm, ('operand', text)
            r, sub, region, typ = int(mm.group(1)), int(mm.group(2)), mm.group(3), mm.group(4)
            if ';' in region:
                if ',' in region:
                    a, rest = region.split(';')
                    wd, hs = rest.split(',')
                    vs, wd, hs = int(a), int(wd), int(hs)
                else:  # align1 ternary <vs;hs>
                    vs, hs = [int(x) for x in region.split(';')]
                    assert (vs, hs) == (1, 0)
                    wd, hs = 1, 0
            elif region == '1':
                vs, wd, hs = 1, 1, 0
            else:
                raise AssertionError(region)
            out = []
            for i in range(width):
                e = sub + (i // wd) * vs + (i % wd) * hs
                if typ in ('ud', 'd', 'f'):
                    v = getd(r + e // 8, e % 8)
                elif typ in ('uw', 'w', 'bf'):
                    v = getw(r + e // 16, e % 16)
                elif typ == 'ub':
                    w = getw(r + e // 32, (e % 32) // 2)
                    v = (w >> (8 * (e % 2))) & 0xff
                if neg:
                    v = (-v) & 0xffffffff
                out.append(v)
            return out, typ

        def dest(text, values):
            mm = re.match(r'^r(\d+)\.(\d+)<(\d+)>:(\w+)$', text)
            assert mm, ('dest', text)
            r, sub, hs, typ = int(mm.group(1)), int(mm.group(2)), int(mm.group(3)), mm.group(4)
            for i, v in enumerate(values):
                e = sub + i * hs
                if typ in ('ud', 'd', 'f'):
                    if isinstance(v, int):
                        v &= 0xffffffff
                    setd(r + e // 8, e % 8, v)
                elif typ in ('uw', 'w'):
                    setw(r + e // 16, e % 16, v & 0xffff if isinstance(v, int) else v)
                else:
                    raise AssertionError(typ)

        def signed(v, typ):
            if isinstance(v, int):
                if typ == 'd':
                    v &= 0xffffffff
                    return v - (1 << 32) if v & 0x80000000 else v
                if typ == 'w':
                    v &= 0xffff
                    return v - (1 << 16) if v & 0x8000 else v
                if typ == 'ud':
                    return v & 0xffffffff
                if typ == 'uw':
                    return v & 0xffff
            return v

        # payload
        setd(0, 0, 0x1000)
        setd(0, 1, gx)
        setd(0, 2, tid)
        setd(0, 6, gy)
        setd(0, 7, 0)
        setd(1, 6, m)
        setd(1, 7, k)
        surf = {0x100: 'x', 0x200: 'w', 0x300: 'y'}
        pc = 0
        steps = 0
        while True:
            pred, op, a, swsb, s = self.code[pc]
            steps += 1
            assert steps < 2000000
            pc += 1
            if op == 'illegal':
                raise AssertionError('ran into illegal')
            width = 1
            mm = re.match(r'^\((\d+)\|M0\)', s[len(op):].strip())
            if mm:
                width = int(mm.group(1))
                a = a[1:]
            mo = op.split('.')[0]
            enabled = True
            if pred and mo not in ('goto', 'join'):
                neg = pred.startswith('!')
                enabled = flags[pred.lstrip('!')] != neg
            if mo == 'sync' or mo == 'or' or mo == 'join':
                continue
            if mo == 'goto':
                if pred:
                    if flags[pred.lstrip('!')]:
                        tgt = a[1] if op == 'goto.b' else a[0]
                        pc = self.labels[tgt]
                continue
            if mo == 'send':
                if op == 'send.gtwy':
                    return
                if op == 'send.dc0':
                    for i, v in enumerate([n, 0, 0x100, 0x200, 0x300, 0, 0, 0]):
                        setd(2, i, v)
                    continue
                if not enabled:
                    continue
                dst, src0 = a[0], a[1]
                src1 = a[2]
                exdesc, desc = a[3], a[4]
                which = surf[acc[int(re.match(r'a0\.(\d)', exdesc).group(1))]]
                d = int(desc, 16)
                if d in (0x2240E500, 0x224CE500, 0x2280F500):
                    dwords = 64 if d == 0x2280F500 else 32
                    addr = getd(int(src0[1:]), 0)
                    assert addr % 4 == 0 and addr + 4 * dwords <= buf[which], ('load out of', which, addr, buf[which], m, k, n, gx, gy, tid, dwords, dst, src0, trace)
                    r = int(dst[1:])
                    for i in range(dwords):
                        j = addr // 4 + i
                        setd(r + i // 8, i % 8, ('w2', ('w', 2 * j), ('w', 2 * j + 1)) if which == 'w' else ('x', j))
                    trace.append(('load', which, addr, 4 * dwords, int(dst[1:])))
                elif d == 0x22100500:
                    addrs = [getd(int(src0[1:]), i) for i in range(8)]
                    for i, ad in enumerate(addrs):
                        assert ad % 4 == 0 and ad + 4 <= buf[which], ('prefetch out of', which, ad, buf[which], m, k, n, gx, gy, tid)
                        setd(int(dst[1:]), i, ('pf', ad))
                    trace.append(('pf', which, addrs))
                elif d in (0x22009504, 0x2200B504):
                    vec = 2 if d == 0x22009504 else 4
                    addr = getd(int(src0[1:]), 0)
                    reg1 = int(src1.split(':')[0][1:])
                    assert addr % 4 == 0 and addr + 4 * vec <= buf[which], ('store out of', addr, buf[which], m, k, n, gx, gy, tid)
                    for i in range(vec):
                        trace.append(('store', which, addr // 4 + i, getd(reg1, i)))
                else:
                    raise AssertionError(desc)
                continue
            if mo == 'cmp':
                cond = re.match(r'^\((\w+)\)(f\d\.\d)', a[0])
                assert cond
                s0, t0 = operand(a[2], 1)
                s1, t1 = operand(a[3], 1)
                x, y = signed(s0[0], t0), signed(s1[0], t1)
                flags[cond.group(2)] = {'eq': x == y, 'lt': x < y, 'le': x <= y}[cond.group(1)]
                continue
            if mo == 'sel':
                cond = re.match(r'^\((lt)\)(f\d\.\d)', a[0])
                assert cond
                s0, t0 = operand(a[2], width)
                s1, t1 = operand(a[3], width)
                dest(a[1], [p if signed(p, t0) < signed(q, t1) else q for p, q in zip(s0, s1)])
                continue
            if not enabled:
                continue
            if a[0].startswith('a0.'):
                sub = int(re.match(r'a0\.(\d)', a[0]).group(1))
                acc[sub] = operand(a[1], 1)[0][0]
                continue
            if a[0].startswith('cr0'):
                continue
            if a[0].startswith('null'):
                continue
            try:
                srcs = [operand(x, width) for x in a[1:]]
            except AssertionError:
                print("BAD", op, a, s); raise
            vals = [x[0] for x in srcs]
            types = [x[1] for x in srcs]
            if mo == 'mov':
                if types[0] == 'f' and isinstance(vals[0][0], float):
                    dest(a[0], [('zero',)] * width)
                else:
                    dest(a[0], [signed(v, types[0]) for v in vals[0]])
            elif mo == 'and':
                dest(a[0], [p & q for p, q in zip(*vals)])
            elif mo == 'shl':
                dt = a[0].split(':')[-1]
                out = []
                for p, q in zip(*vals):
                    if isinstance(p, tuple):   # BF16 word into the top half
                        assert q == 16 and p[0] == 'w'
                        out.append(('bf', p[1]))
                    else:
                        out.append(signed(p, types[0]) << q)
                dest(a[0], out)
            elif mo == 'mul':
                dest(a[0], [signed(p, types[0]) * signed(q, types[1]) for p, q in zip(*vals)])
            elif mo == 'add':
                if types[0] == 'f':
                    dest(a[0], [node('add', p, q) for p, q in zip(*vals)])
                else:
                    dest(a[0], [signed(p, types[0]) + signed(q, types[1]) for p, q in zip(*vals)])
            elif mo == 'mad':
                s0, s1, s2 = vals
                if types[1] == 'bf':
                    s1 = [('bf', v[1]) for v in s1]
                assert types[2] == 'f' and types[0] == 'f'
                out = []
                for p, q, r_ in zip(s0, s1, s2):
                    qb, rb = q, r_
                    if qb[0] == 'bf':
                        w_, x_ = qb, rb
                        order = 'wx'
                    else:
                        w_, x_ = rb, qb
                        order = 'xw'
                    assert w_[0] == 'bf' and x_[0] == 'x', (q, r_)
                    out.append(node('mad', p, x_[1], w_[1]))
                    trace.append(('order', order))
                dest(a[0], out)
            else:
                raise AssertionError(op)

