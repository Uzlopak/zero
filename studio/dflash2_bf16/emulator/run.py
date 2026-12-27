# The reviewer's emulator run for dflash2_bf16 (no GPU): every address bounds checked, every output compared as an expression
# tree against the shipped kernel. Usage: python3 -I run.py, or run4.py for prefetch-acts-d1-narrow-weights-converted.
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from emu import Emu
R = os.path.join(HERE, '../../../')
kern = {'shipped': (R+'shaders/dflash2/dflash2_bf16', 8, False),
        'd1s': (R+'studio/dflash2_bf16/variants/prefetch-acts-d1-streaming', 8, True),
        'four': (R+'studio/dflash2_bf16/variants/four-rows-weights-streaming', 4, True)}
emus = {k: (Emu(p+'/.text.dflash2_bf16.asm'), t, sw) for k, (p, t, sw) in kern.items()}
def run(name, m, k, n):
    e, threads, swapped = emus[name]
    grid = ((m+7)//8, n//16) if swapped else (n//16, (m+7)//8)
    buf = {'x': m*k*4, 'w': n*k*2, 'y': m*n*4}
    y = {}
    stats = {'order': set(), 'pf': 0, 'load': 0}
    for gy in range(grid[1]):
        for gx in range(grid[0]):
            for tid in range(threads):
                tr = []
                e.run_thread(buf, (m, k, n), gx, gy, tid, tr)
                for t in tr:
                    if t[0] == 'store':
                        assert t[2] not in y, ('stored twice', name, m, k, n, t[2])
                        y[t[2]] = t[3]
                    elif t[0] == 'order': stats['order'].add(t[1])
                    else: stats[t[0]] += 1
    assert sorted(y) == list(range(m*n)), ('coverage', name, m, k, n, len(y))
    return y, stats
def compare(shapes):
    for m, k, n in shapes:
        ref, st = run('shipped', m, k, n)
        for v in ('d1s', 'four'):
            y, s = run(v, m, k, n)
            bad = [i for i in ref if ref[i] != y[i]]
            assert not bad, ('tree differs', v, m, k, n, len(bad), bad[:4])
        yield (m, k, n, st['order'])
shapes = [(m, k, n) for m in list(range(1, 73)) for k in (64, 128, 192) for n in (16, 32, 48)]
c = 0
for r in compare(shapes): c += 1
print('small sweep ok', c)
for r in compare([(1,2048,256),(8,2048,256),(7,2048,256),(8,2048,512),(8,6144,2048),(1,10240,64),(9,10240,48),(64,2048,256),(13,2048,6144),(64,640,64)]):
    print('ok', r)
