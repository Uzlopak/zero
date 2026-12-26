"""Which conditional jumps of an Xe asm kernel may go differently in the two threads of a fused pair?

The PRM forbids it for `jmpi` in any fused kernel and for any divergence around `dpasw` (docs/references/README.md).

usage: pair_jumps.py FILE.asm ...             jumps that decide whether a `dpasw` runs and depend on the thread number
       pair_jumps.py --jmpi FILE.asm ...      every thread-dependent `jmpi` of the fused kernels among the files
       pair_jumps.py --why LINE FILE.asm      the instructions that made the jump on that line thread-dependent
       pair_jumps.py --selftest

A forward may-analysis over the control-flow graph. Tracked: GRF dwords, flag subregisters, accumulators, a0.
Thread-dependent: r0.2 and r0.5, local ids, atomic results, sr0/tm0, and whatever is computed or loaded with such a
value (as data or as address). A jump it does not report is the same in both threads, by induction, if both read the
same value from the same address. A jump it does report has to be read: `thread >> 1`, `(row) & ~1` or an even bound
are equal within a pair, and the analysis does not know that.
"""
import re
import sys
from pathlib import Path

SIZE = {'ub': 1, 'b': 1, 'uw': 2, 'w': 2, 'hf': 2, 'bf': 2, 'ud': 4, 'd': 4, 'f': 4, 'uq': 8, 'q': 8, 'df': 8,
        'uv': 4, 'v': 4, 'vf': 4, 'u4': 1, 's4': 1, 'u2': 1, 's2': 1}
BRANCH = ('jmpi', 'goto', 'join', 'if', 'else', 'endif', 'while', 'break', 'cont', 'call', 'calla', 'ret', 'brd',
          'brc', 'halt', 'switchj')


def parse(text):
    """Instructions as (line, predicate, opcode, exec, cond_flag, operands); labels as name -> index."""
    out, labels = [], {}
    for number, line in enumerate(text.splitlines(), 1):
        line = line.split('//')[0].strip()
        if not line:
            continue
        label = re.match(r'^([A-Za-z_]\w*):\s*$', line)
        if label:
            labels[label.group(1)] = len(out)
            continue
        line = re.sub(r'\{[^}]*\}', '', line)
        predicate = None
        head = re.match(r'^\(([^)]*)\)\s*', line)
        if head:
            found = re.search(r'f\d\.\d', head.group(1))
            predicate = found.group(0) if found else None
            line = line[head.end():]
        parts = line.split(None, 1)
        opcode, rest = parts[0], parts[1] if len(parts) > 1 else ''
        width = 1
        execution = re.search(r'\((\d+)\|M\d+\)', rest)
        if execution:
            width = int(execution.group(1))
            rest = rest[:execution.start()] + rest[execution.end():]
        flag = re.search(r'\((?:eq|ne|gt|ge|lt|le|ov|un|z|nz)\)\s*(f\d\.\d)', rest)
        if flag:
            rest = rest[:flag.start()] + rest[flag.end():]
            flag = flag.group(1)
        out.append((number, predicate, opcode, width, flag, rest.split()))
    return out, labels


def units(operand, width, destination):
    """The tracked units an operand covers, and those it covers completely."""
    operand = operand.lstrip('-~').replace('(abs)', '')
    if re.match(r'^f\d\.\d', operand):
        return {operand[:4]}, {operand[:4]}
    if operand.startswith('acc'):
        name = operand.split('.')[0].split('<')[0].split(':')[0]
        return {name}, {name}
    if operand.startswith('a0'):
        return {'a0'}, set()
    reg = re.match(r'^r(\d+)(?:\.(\d+))?(?:<([^>]*)>)?(?::(\w+))?', operand)
    if not reg:
        return set(), set()
    number, sub, region, kind = reg.groups()
    size = SIZE.get(kind, 4)
    start = int(number) * 32 + int(sub or 0) * size
    last = width - 1
    if region is not None:
        fields = [int(x) for x in re.findall(r'\d+', region)]
        if destination:
            last = (width - 1) * (fields[0] if fields else 1)
        elif not fields or all(x == 0 for x in fields) or fields == [0, 1, 0]:
            last = 0
        elif len(fields) == 3:
            vertical, row, horizontal = fields
            last = (max(1, width // row) - 1) * vertical + (row - 1) * horizontal
        elif len(fields) == 2:
            last = (width - 1) * max(fields[0], 1)
        else:
            last = (width - 1) * fields[0]
    end = start + (last + 1) * size
    touched = {('g', d) for d in range(start // 4, (end + 3) // 4)}
    full = {('g', d) for d in range((start + 3) // 4, end // 4)} if end - start == width * size else set()
    return touched, full


def whole(register, count):
    return {('g', d) for d in range(register * 8, (register + count) * 8)}


def dword(operand):
    reg = re.match(r'^[-~]*r(\d+)(?:\.(\d+))?', operand)
    return int(reg.group(1)) * 8 + int(reg.group(2) or 0) if reg else 0


def lanewise(destination, sources):
    """True when lane i of the result depends on lane i of each source only: all operands dwords, packed or scalar."""
    if not re.match(r'^(null|r\d+\.\d+)<1>:(ud|d|f)$', destination):
        return False
    for source in sources:
        bare = source.lstrip('-~')
        if bare.startswith(('sr0', 'tm0', 'msg', 'acc', 'f0', 'f1', 'a0')) or 'r[' in source:
            return False
        if bare.startswith('r') and not re.match(r'^[-~]*r\d+\.\d+<(1;1,0|1;0|0;1,0|0;0|0)>:(ud|d|f)$', source):
            return False
    return True


def send_effects(opcode, ops):
    if len(ops) < 5:
        return []
    reads = set()
    for op in ops[1:-1]:
        reg = re.match(r'^r(\d+)(?::(\d+))?', op)
        if reg:
            reads |= whole(int(reg.group(1)), int(reg.group(2) or 1))
        elif op.startswith('a0'):
            reads.add('a0')
    try:
        descriptor = int(ops[-1], 0)
    except ValueError:
        descriptor = None
    atomic = descriptor is not None and opcode.startswith(('send.ugm', 'send.slm')) and 8 <= descriptor & 0x3F <= 0x1A
    reg = re.match(r'^r(\d+)', ops[0])
    if not reg:
        return []
    target = whole(int(reg.group(1)), (descriptor >> 20) & 0x1F if descriptor is not None else 4)
    return [(target, target, reads, atomic or descriptor is None)]


def effects(instruction):
    """What an instruction writes, as (units touched, units overwritten completely, units read, thread-dependent by
    itself). The predicate is not among the reads."""
    line, predicate, opcode, width, flag, ops = instruction
    base = opcode.split('.')[0]
    if base in BRANCH or base in ('nop', 'sync', 'illegal') or not ops:
        return []
    if base in ('send', 'sendc'):
        return send_effects(opcode, ops)
    dpas = re.match(r'^dpasw?\.\d+x(\d+)$', opcode)
    if dpas:
        count = int(dpas.group(1))
        reads = set()
        for op, length in zip(ops[1:4], (count, 8, count)):
            reg = re.match(r'^r(\d+)', op)
            if reg:
                reads |= whole(int(reg.group(1)), length)
        target = whole(int(re.match(r'^r(\d+)', ops[0]).group(1)), count)
        return [(target, target, reads, False)]
    destination, sources = ops[0], ops[1:]
    if width > 1 and base not in ('mach', 'mac', 'addc', 'subb') and lanewise(destination, sources):
        found = []
        first = dword(destination)
        for lane in range(width):
            reads = {('g', dword(s) + (lane if '<1;1,0>' in s or '<1;0>' in s else 0)) for s in sources
                     if s.lstrip('-~').startswith('r')}
            if flag:
                found.append(({flag}, {flag} if lane == 0 else set(), reads, False))
            if not destination.startswith('null'):
                found.append(({('g', first + lane)}, {('g', first + lane)}, reads, False))
        return found
    reads, hidden = set(), False
    for op in sources:
        if 'r[' in op or op.lstrip('-').startswith(('sr0', 'tm0', 'msg')):
            hidden = True
            continue
        reads |= units(op, width, False)[0]
    if base in ('mach', 'mac'):
        reads.add('acc0')
    found = []
    if not destination.startswith('null') and 'r[' not in destination:
        found.append((*units(destination, width, True), reads, hidden))
    if flag:
        found.append(({flag}, {flag}, reads, hidden))
    if base in ('addc', 'subb', 'mul', 'mac', 'mach'):
        found.append(({'acc0'}, {'acc0'}, reads, hidden))
    return found


def step(instruction, state):
    """Applies one instruction to the set of thread-dependent units."""
    predicate = instruction[1]
    guarded = predicate is not None and predicate in state
    results = [(touched, full, by_itself or guarded or bool(reads & state))
               for touched, full, reads, by_itself in effects(instruction)]
    for touched, full, tainted in results:
        if tainted:
            state |= touched
        elif predicate is None:
            state -= full


def successors(program, labels, index):
    line, predicate, opcode, width, flag, ops = program[index]
    base = opcode.split('.')[0]
    if base in ('send', 'sendc') and any('EOT' in op for op in ops):
        return []
    following = [index + 1] if index + 1 < len(program) else []
    if base not in BRANCH:
        return following
    targets = [labels[o] for o in ops if o in labels and labels[o] < len(program)]
    if base == 'jmpi' and predicate is None:
        return targets or following
    return targets + following


def threads_a_group(info):
    """None when the host picks the group size."""
    size = re.search(r'reqd_work_group_size:\s*(?:\[([^\]]*)\]|((?:\n\s*- \d+){3}))', info)
    simd = re.search(r'simd_size:\s*(\d+)', info)
    if not size or not simd:
        return None
    x, y, z = (int(v) for v in re.findall(r'\d+', size.group(1) or size.group(2)))
    return (x * y * z + int(simd.group(1)) - 1) // int(simd.group(1))


def entry_state(text, info):
    """r0.2 and r0.5 differ between threads. With an odd number of threads a group (or one the host picks) a pair
    spans two groups, so the group ids r0.1, r0.6 and r0.7 differ too. A kernel that takes local ids loads them itself
    (its address holds the thread number, so they come out thread-dependent) and finds inline data, the arguments, in
    r1 before that. One without that load gets the ids from the hardware in r1..r3."""
    entry = {'r0.2', ('g', 2), ('g', 5)}
    threads = threads_a_group(info)
    if info and (threads is None or threads % 2):
        entry |= {('g', 1), ('g', 6), ('g', 7)}
    if 'per_thread_payload_arguments' in info and 'r127.0<0;0>:uw' not in text:
        entry |= whole(1, 3)
    return entry


def analyse(text, info=''):
    """The program, its labels and the units thread-dependent before each reached instruction."""
    program, labels = parse(text)
    incoming, work = {0: entry_state(text, info)}, [0]
    while work:
        i = work.pop()
        state = set(incoming[i])
        step(program[i], state)
        for n in successors(program, labels, i):
            if n not in incoming or not state <= incoming[n]:
                incoming[n] = incoming.get(n, set()) | state
                work.append(n)
    return program, labels, incoming


def reaching(program, labels, entry):
    """For each instruction, the definitions of every unit that reach it; -1 is the thread payload."""
    before, work = {0: {unit: {-1} for unit in entry}}, [0]
    while work:
        i = work.pop()
        state = dict(before[i])
        for touched, full, _, _ in effects(program[i]):
            for unit in touched:
                kept = set() if unit in full and program[i][1] is None else state.get(unit, set())
                state[unit] = kept | {i}
        for n in successors(program, labels, i):
            old = before.get(n)
            new = dict(old or {})
            for unit, found in state.items():
                new[unit] = new.get(unit, set()) | found
            if new != old:
                before[n] = new
                work.append(n)
    return before


def control_dependence(program, labels, reached):
    """instruction -> the branches it is control dependent on, from post-dominator sets held as bit masks."""
    end = len(program)
    succ = {i: (successors(program, labels, i) or [end]) for i in reached}
    everything = (1 << (end + 1)) - 1
    pdom = {i: everything for i in reached}
    pdom[end] = 1 << end
    order = sorted(reached, reverse=True)
    changed = True
    while changed:
        changed = False
        for i in order:
            meet = everything
            for n in succ[i]:
                meet &= pdom.get(n, everything)
            meet |= 1 << i
            if meet != pdom[i]:
                pdom[i], changed = meet, True
    depends = {i: set() for i in reached}
    for branch in reached:
        if len(set(succ[branch])) < 2:
            continue
        strict = pdom[branch] & ~(1 << branch)
        for n in succ[branch]:
            found = pdom.get(n, 0) & ~strict
            while found:
                low = found & -found
                node = low.bit_length() - 1
                found ^= low
                if node in depends:
                    depends[node].add(branch)
    return depends


def dpasw_jumps(text, info=''):
    """(dpasw count, conditional jumps that decide whether one runs, the thread-dependent ones among them)."""
    program, labels, incoming = analyse(text, info)
    depends = control_dependence(program, labels, set(incoming))
    targets = [i for i in incoming if program[i][2].startswith('dpasw')]
    closure, work = set(), [b for i in targets for b in depends[i]]
    while work:
        b = work.pop()
        if b not in closure:
            closure.add(b)
            work.extend(depends[b])
    governing = [b for b in closure if program[b][1] is not None]
    bad = sorted(b for b in governing if program[b][1] in incoming[b])
    return len(targets), len(governing), [program[b] for b in bad]


def jmpi_jumps(text, info=''):
    """(conditional jmpi, the thread-dependent ones among them); None for a kernel without EU fusion."""
    if 'require_disable_eufusion: true' in ' '.join(info.split()):
        return None
    program, _, incoming = analyse(text, info)
    jumps = [i for i, ins in enumerate(program) if ins[2] == 'jmpi' and ins[1] is not None]
    return len(jumps), [program[i] for i in jumps if i in incoming and program[i][1] in incoming[i]]


def why(text, info, line):
    """(lines, sources): the definitions through which the thread number reaches the jump on `line`, and where it
    comes from. Only definitions that reach it on some path count."""
    program, labels, incoming = analyse(text, info)
    before = reaching(program, labels, entry_state(text, info))
    jump = next(i for i, ins in enumerate(program) if ins[0] == line)
    work, seen, lines, sources = [(jump, program[jump][1])], set(), set(), set()
    while work:
        at, unit = work.pop()
        for d in before.get(at, {}).get(unit, ()):
            if d < 0:
                sources.add(str(unit))
                continue
            if (d, unit) in seen:
                continue
            seen.add((d, unit))
            predicate = program[d][1]
            guarded = predicate is not None and predicate in incoming[d]
            for touched, _, reads, by_itself in effects(program[d]):
                dependent = reads & incoming[d]
                if unit not in touched or not (by_itself or guarded or dependent):
                    continue
                lines.add(program[d][0])
                if by_itself:
                    sources.add(f'line {program[d][0]}')
                work.extend((d, r) for r in dependent)
                if guarded:
                    work.append((d, predicate))
            if predicate is not None and unit in incoming[d]:
                work.append((d, unit))
    return sorted(lines), sorted(sources)


def selftest():
    head = '(W) and (1|M0) r5.0<1>:ud r0.2<0;1,0>:ud 0x1:ud\n(W) cmp (1|M0) (eq)f0.0 null<1>:ud r5.0<0;1,0>:ud 0:uw\n'
    dpasw = 'dpasw.8x8 (8|M0) r16:f null:f r32:hf r40.0:hf\n'
    end = '(W) send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT}\n'
    cases = [
        ('a dpasw behind a split jmpi', head + '(W&f0.0) jmpi LEnd\n' + dpasw + 'LEnd:\n' + end, 1),
        ('a dpasw inside a split goto', head + '(~f0.0) goto (8|M0) L1 L2\nnop\nL1:\n' + dpasw
         + 'L2:\njoin (8|M0) L3\nL3:\n' + end, 1),
        ('a dpasw after the threads met', head + '(W&f0.0) jmpi LMeet\nnop\nLMeet:\n' + dpasw + end, 0),
        ('a jump on the group number', '(W) cmp (1|M0) (lt)f0.0 null<1>:ud r0.1<0;1,0>:ud 4:uw\n'
         '(W&f0.0) jmpi LEnd\n' + dpasw + 'LEnd:\n' + end, 0),
        ('a jump on a load from a thread address', head + '(W) shl (1|M0) r6.0<1>:ud r5.0<0;1,0>:ud 7:uw\n'
         '(W) send.ugm (1|M0) r7 r6 null:0 0x0 0x02100500\n'
         '(W) cmp (1|M0) (eq)f0.1 null<1>:ud r7.0<0;1,0>:ud 0:uw\n(W&f0.1) jmpi LEnd\n' + dpasw + 'LEnd:\n' + end, 1),
    ]
    group = ('(W) cmp (1|M0) (lt)f0.0 null<1>:ud r0.1<0;1,0>:ud 4:uw\n(W&f0.0) jmpi LEnd\n' + dpasw + 'LEnd:\n' + end)
    alone = 'reqd_work_group_size:\n - 8\n - 1\n - 1\nsimd_size: 8\n'
    failed = [name for name, text, want in cases if len(dpasw_jumps(text)[2]) != want]
    if len(jmpi_jumps(group, alone)[1]) != 1:
        failed.append('a jump on the group number with one thread a group')
    if len(jmpi_jumps(group, alone.replace('- 8', '- 16'))[1]) != 0:
        failed.append('a jump on the group number with two threads a group')
    twice = head + dpasw + '(W) cmp (1|M0) (ge)f0.0 null<1>:ud r0.2<0;1,0>:ud 2:uw\n(W&f0.0) jmpi LEnd\nLEnd:\n' + end
    last = next(i for i, l in enumerate(twice.splitlines(), 1) if 'jmpi' in l)
    if why(twice, '', last) != ([last - 1], ['r0.2', "('g', 2)"][1:]):
        failed.append('why follows the compare that reaches the jump, not the first one')
    print('selftest ' + ('FAILED: ' + ', '.join(failed) if failed else f'passed, {len(cases) + 3} cases'))
    return 1 if failed else 0


def read(path):
    info = Path(path).parent / '.ze_info'
    return Path(path).read_text(), info.read_text() if info.exists() else ''


def show(jumps):
    for line, predicate, opcode, width, flag, ops in jumps:
        print(f'    line {line}: ({predicate}) {opcode} {" ".join(ops)}')


def main(args):
    if args == ['--selftest']:
        return selftest()
    if len(args) == 3 and args[0] == '--why':
        text, info = read(args[2])
        lines, sources = why(text, info, int(args[1]))
        for line in lines:
            print(f'  {line:6}  {" ".join(text.splitlines()[line - 1].split())[:120]}')
        print('  from ' + ', '.join(sources))
        return 0
    if args[:1] == ['--jmpi']:
        fused = total = kernels = found = 0
        for path in args[1:]:
            result = jmpi_jumps(*read(path))
            if result is None:
                continue
            fused, total = fused + 1, total + result[0]
            if result[1]:
                kernels, found = kernels + 1, found + len(result[1])
                print(f'{Path(path).parent.name}: {len(result[1])} of {result[0]}')
                show(result[1])
        print(f'fused kernels {fused}, conditional jmpi {total}, thread-dependent {found} in {kernels} kernels')
        return 0
    if not args or args[0].startswith('--'):
        print(__doc__)
        return 2
    for path in args:
        count, governing, bad = dpasw_jumps(*read(path))
        if count:
            print(f'{Path(path).parent.name:28} dpasw {count:3}, decided by {governing:3} conditional jumps, '
                  f'thread-dependent {len(bad)}')
            show(bad)
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
