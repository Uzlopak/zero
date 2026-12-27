"""Which registers of a `send`, `math` or `dpas` are touched before the instruction was waited for?

These run beside the other instructions and hold a token. Until a `$n.src` or `$n.dst` wait (or giving the token to a
new instruction, which waits for the old one) its sources must not be written, and until a `$n.dst` wait its result
must not be read or written. `check_ze_waits` covers only the in-order pipes.

usage: check_tokens.py FILE.asm ...    exit 1 when a file has a hazard
       check_tokens.py --selftest

A finding marked `straight code` has no label or jump between the two lines: the missing wait is real. The others
depend on which way the jumps go, and the analysis knows only the flags of scalar `(W&f)` jumps and sends, so each
has to be read: a kernel whose paths hang on several flags gives many that no run can take.

A forward may-analysis over the control-flow graph of pair_jumps.py, per register dword, which keeps paths apart by
the flags of scalar jumps and sends. `note` lines are not hazards:
instructions that end the thread with a load open, message lengths it cannot read, and indirect operands, whose
registers it cannot know and so does not check.
"""
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from pair_jumps import BRANCH, SIZE, parse, successors, units, whole  # noqa: E402

BITS = {'ub': 8, 'b': 8, 'hf': 16, 'bf': 16, 'u4': 4, 's4': 4, 'u2': 2, 's2': 2}


def registers(operand):
    found = re.match(r'^[-~]*(?:\(abs\))?r(\d+)', operand)
    return int(found.group(1)) if found else None


def send_sets(ops, notes, line, width):
    """(result, sources): the message lengths are in the descriptor, the second source's in its `:n`."""
    if len(ops) < 5:
        notes.add((line, 'send not understood, not checked'))
        return set(), set()
    try:
        descriptor = int(ops[-1], 0)
    except ValueError:
        descriptor = None
        notes.add((line, 'descriptor in a register: lengths unknown, one register assumed'))
    mlen = (descriptor >> 25) & 0xF if descriptor is not None else 1
    rlen = (descriptor >> 20) & 0x1F if descriptor is not None else 1
    result, sources = set(), set()
    if registers(ops[0]) is not None:
        result = whole(registers(ops[0]), rlen)
    if registers(ops[1]) is not None:
        payload = whole(registers(ops[1]), mlen)
        # A one-lane transposed LSC message (bit 15) uses only the address at the start of the register: one dword, or two
        # for A64 (bits 7-8 = 3). The rest of the register may be written while the message is open.
        if width == 1 and descriptor is not None and descriptor & 0x8000 and descriptor & 0x3F != 0x1F:
            address = 2 if (descriptor >> 7) & 3 == 3 else 1
            payload = set(sorted(payload, key=lambda unit: unit[1])[:address])
        sources |= payload
    second = re.match(r'^r(\d+)(?::(\d+))?', ops[2])
    if second:
        sources |= whole(int(second.group(1)), int(second.group(2) or 1))
    return result, sources


def dpas_sets(opcode, ops):
    """dpas.8xR dst src0 src1 src2. A dpasw thread holds half of the rows of src2."""
    rows = int(opcode.split('x')[1])
    bits = [BITS.get(op.split(':')[-1], 32) for op in ops[2:4]]
    per_step = min(8, 32 // max(bits))
    source1 = (8 * 8 * per_step * bits[0] + 255) // 256
    held = max(1, rows // 2) if opcode.startswith('dpasw') else rows
    source2 = (held * 8 * per_step * bits[1] + 255) // 256
    result = whole(registers(ops[0]), rows)
    sources = set()
    for op, count in zip(ops[1:4], (rows, source1, source2)):
        if registers(op) is not None:
            sources |= whole(registers(op), count)
    return result, sources


def access(instruction, notes):
    """(written, read, wanted result, wanted sources) in register dwords."""
    line, predicate, opcode, width, flag, ops = instruction
    base = opcode.split('.')[0]
    if base in BRANCH or base in ('nop', 'sync', 'illegal') or not ops:
        return set(), set()
    if base in ('send', 'sendc'):
        return send_sets(ops, notes, line, width)
    if base in ('dpas', 'dpasw'):
        return dpas_sets(opcode, ops)
    if any('r[' in op for op in ops):
        notes.add((line, 'indirect operand, not checked'))
    plain = [op for op in ops if 'r[' not in op]
    written = units(ops[0], width, True)[0] if 'r[' not in ops[0] else set()
    read = set()
    for op in plain[1 if 'r[' not in ops[0] else 0:]:
        read |= units(op, width, False)[0]
    return ({u for u in written if u[0] == 'g'}, {u for u in read if u[0] == 'g'})


def options(raw):
    """(token taken, $n.src waits, $n.dst waits, the other words) from the braces."""
    found = re.search(r'\{([^}]*)\}', raw.split('//')[0])
    token, source, result, words = None, set(), set(), set()
    for word in (w.strip() for w in found.group(1).split(',')) if found else ():
        wait = re.match(r'^\$(\d+)(?:\.(src|dst))?$', word)
        if not wait:
            words.add(word)
        elif wait.group(2) == 'src':
            source.add(int(wait.group(1)))
        elif wait.group(2) == 'dst':
            result.add(int(wait.group(1)))
        else:
            token = int(wait.group(1))
    return token, source, result, words


def queue(raw):
    """(unit, predicate and exec mask) of an out-of-order instruction. Intel's compiler puts no `.src` wait between two
    that agree in both (`hasSameFunctionID` and `WARDepRequired` in IGC's SWSB_G4IR.cpp): a later send to the same
    function cannot bring its result before the earlier one has read its sources, nor math before math, or dpas
    before dpas. Results (read or written again) always need `.dst`."""
    found = re.match(r'^\s*(\([^)]*\))?\s*([a-z0-9_.]+)\s*(\(\d+\|M\d+\))?', raw)
    predicate, opcode, lanes = found.groups()
    unit = opcode if opcode.startswith('send') else 'math' if opcode.startswith('math') else opcode.split('.')[0][:4]
    return unit, predicate, lanes


def is_fence(raw):
    """An LSC fence: opcode 0x1F in the descriptor of a memory `send`."""
    found = re.search(r'send\.(?:slm|ugm|tgm)\b.*?\s(?:null:0|r\d+:\d+)\s+0x[0-9A-Fa-f]+\s+(0x[0-9A-Fa-f]+)', raw)
    return bool(found) and int(found.group(1), 16) & 0x3F == 0x1F


def check(text):
    """(hazards, notes) as sorted (line, message) pairs."""
    program, labels = parse(text)
    lines = text.splitlines()
    hazards, notes = set(), set()
    info = []
    carried = [set(), set()]
    for instruction in program:
        line, predicate, opcode, width, flag, ops = instruction
        raw = lines[line - 1]
        token, source_wait, result_wait, words = options(raw)
        out_of_order = opcode.split('.')[0] in ('send', 'sendc', 'math', 'dpas', 'dpasw')
        written, read = access(instruction, notes)
        if opcode.startswith('sync.all'):
            listed = {int(n) for n in re.findall(r'\$(\d+)', raw.split('//')[0])} or set(range(32))
            (source_wait if opcode == 'sync.allrd' else result_wait).update(listed)
        sent = None
        if out_of_order:
            if token is None and 'Atomic' in words:
                carried = [carried[0] | written, carried[1] | read]
            else:
                sent = (written | carried[0], read | carried[1])
                carried = [set(), set()]
                if token is None and 'EOT' not in words:
                    notes.add((line, f'{opcode.split(".")[0]} without a token, not checked'))
        info.append((line, token, source_wait, result_wait, written, read, sent, 'EOT' in words, opcode))

    # A state is (instruction, what is known about the flags). A scalar predicate `(W&f)` or `(W&~f)` on a jmpi or a
    # send fixes the flag on each path until an instruction writes it again, so that a load and its wait skipped under
    # the same flag are not crossed over.
    states = {(0, frozenset()): frozenset()} if program else {}
    work = list(states)
    while work:
        key = work.pop()
        at, known = key
        line, token, source_wait, result_wait, written, read, sent, ends, opcode = info[at]
        # An entry is (token, 'src' or 'dst', register dword, line of the instruction).
        # A fence answers only when the thread's earlier messages to that memory are complete, so their sources are read.
        fenced = {queue(lines[e[3] - 1])[0] for e in states[key]
                  if e[1] == 'dst' and e[0] in result_wait and is_fence(lines[e[3] - 1])}
        live = {e for e in states[key]
                if e[0] not in result_wait and not (e[1] == 'src' and e[0] in source_wait)
                and not (e[1] == 'src' and queue(lines[e[3] - 1])[0] in fenced)}
        if opcode == 'sync.bar':
            live = {e for e in live if 'send.gtwy' not in lines[e[3] - 1]}
        scalar = re.match(r'^\s*\(W&(~?)(f\d\.\d)\)', lines[line - 1])
        flags = dict(known)
        for flag in re.findall(r'\((?:eq|ne|gt|ge|lt|le|ov|un|z|nz)\)\s*(f\d\.\d)', lines[line - 1]):
            flags.pop(flag, None)
        target = re.search(r'\)\s+(f\d\.\d)<', lines[line - 1])
        if target:
            flags.pop(target.group(1), None)
        # Each way out: (the flags it fixes, whether the instruction runs, the next instructions).
        ways = [({}, True, None)]
        if scalar and opcode.split('.')[0] in ('send', 'sendc', 'jmpi'):
            value, flag = not scalar.group(1), scalar.group(2)
            ways = []
            for holds in (True, False):
                flag_value = value if holds else not value
                if flags.get(flag, flag_value) != flag_value:
                    continue
                if opcode == 'jmpi':
                    after = successors(program, labels, at)
                    ways.append(({flag: flag_value}, True, after[:-1] if holds else after[-1:]))
                else:
                    ways.append(({flag: flag_value}, holds, None))
        for fixed, runs, following in ways:
            here = set(live)
            if runs:
                if sent is not None and token is not None:
                    here = {e for e in here if e[0] != token}
                # A source overwritten by the same queue is implicitly in order, and that use of it is over.
                done = {e for e in here if e[1] == 'src' and e[2] in written and sent is not None
                        and queue(lines[e[3] - 1]) == queue(lines[line - 1])}
                here -= done
                # A later send of the same queue that reads the same register has read it after the earlier one, so a wait
                # for the later one covers both (IGC drops the earlier one likewise: "R2 kill R1").
                if sent is not None and token is not None:
                    here -= {e for e in here if e[1] == 'src' and e[2] in sent[1]
                             and queue(lines[e[3] - 1]) == queue(lines[line - 1])}
                for tok, kind, unit, sender in here:
                    register = unit[1] // 8
                    if unit in written:
                        what = 'source' if kind == 'src' else 'result'
                        hazards.add((line, f'writes r{register}, {what} of ${tok} (line {sender})'))
                    elif kind == 'dst' and unit in read:
                        hazards.add((line, f'reads r{register}, result of ${tok} (line {sender})'))
                if ends and any(e[1] == 'dst' for e in here):
                    open_loads = sorted({f'${e[0]} (line {e[3]})' for e in here if e[1] == 'dst'})
                    notes.add((line, 'ends the thread with a load open: ' + ', '.join(open_loads)))
                if sent is not None and token is not None:
                    here |= {(token, 'dst', u, line) for u in sent[0]}
                    here |= {(token, 'src', u, line) for u in sent[1]}
                if ends:
                    continue
            state = frozenset((flags | fixed).items())
            if following is None:
                # A join jumps only when no lane is left, which skips the waits on a path no thread takes with a send open.
                following = [at + 1] if opcode == 'join' and at + 1 < len(program) else successors(program, labels, at)
            for n in following:
                old = states.get((n, state))
                merged = frozenset(here) if old is None else old | here
                if merged != old:
                    states[(n, state)] = merged
                    work.append((n, state))
    return sorted(hazards), sorted(notes)


def selftest():
    # send: one source register at r10 (mlen 1), one result register at r20 (rlen 1).
    load = '(W) send.ugm (1|M0) r20 r10 null:0 0x0 0x02100500 {$1}\n'
    end = '(W) send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT}\n'
    write10 = '(W) mov (8|M0) r10.0<1>:ud 0x0:ud\n'
    read20 = '(W) mov (8|M0) r30.0<1>:ud r20.0<1;1,0>:ud\n'
    exp = 'math.exp (8|M0) r40.0<1>:f r41.0<1;1,0>:f {$2}\n'
    dpas = 'dpas.8x8 (8|M0) r16:f null:f r48:hf r56.0:hf {$3}\n'
    cases = [
        ('a source rewritten', load + write10 + end, 1),
        ('a source rewritten after .src', load + 'sync.nop null {$1.src}\n' + write10 + 'sync.nop null {$1.dst}\n' + end, 0),
        ('a result read', load + read20 + end, 1),
        ('a result read after .src only', load + 'sync.nop null {$1.src}\n' + read20 + 'sync.nop null {$1.dst}\n' + end, 1),
        ('a result read after .dst', load + 'sync.nop null {$1.dst}\n' + read20 + end, 0),
        ('all sources waited', load + 'sync.allrd\n' + write10 + 'sync.allwr\n' + end, 0),
        ('the token taken over', load + '(W) send.ugm (1|M0) r21 r11 null:0 0x0 0x02100500 {$1}\n' + write10
         + 'sync.allwr\n' + end, 0),
        ('a wait on one path only', load + '(W&f0.0) jmpi LRead\nsync.nop null {$1.dst}\nLRead:\n' + read20 + end, 1),
        ('the wait of the round before', 'LLoop:\n' + write10 + load + '(f0.0) while (8|M0) LLoop\nsync.allwr\n' + end, 1),
        ('the same function overwrites a source',
         load + '(W) send.ugm (1|M0) r10 r11 null:0 0x0 0x02100500 {$2}\nsync.allwr\n' + end, 0),
        ('another function overwrites a source',
         load + '(W) send.slm (1|M0) r10 r11 null:0 0x0 0x02100500 {$2}\nsync.allwr\n' + end, 1),
        ('the same function with another mask overwrites a source',
         load + 'send.ugm (8|M0) r10 r11 null:0 0x0 0x02100500 {$2}\nsync.allwr\n' + end, 1),
        ('a store source rewritten behind a fence',
         '(W) send.slm (1|M0) null r10 r11:1 0x0 0x02000504 {$4}\n(W) send.slm (1|M0) r20 r12 null:0 0x0 0x0210001F {$5}\n'
         'sync.nop null {$5.dst}\n' + write10 + end, 0),
        ('a store source rewritten behind another memory fence',
         '(W) send.slm (1|M0) null r10 r11:1 0x0 0x02000504 {$4}\n(W) send.ugm (1|M0) r20 r12 null:0 0x0 0x0210001F {$5}\n'
         'sync.nop null {$5.dst}\n' + write10 + end, 1),
        ('a later send covers the source', load + '(W) send.ugm (1|M0) r21 r10 null:0 0x0 0x02100500 {$2}\nsync.nop null '
         '{$2.src}\n' + write10 + 'sync.allwr\n' + end, 0),
        ('a later send of another function does not', load + '(W) send.slm (1|M0) r21 r10 null:0 0x0 0x02100500 {$2}\n'
         'sync.nop null {$2.src}\n' + write10 + 'sync.allwr\n' + end, 1),
        ('beside a transposed address', '(W) send.ugm (1|M0) r20 r10 null:0 0x0 0x02108500 {$1}\n'
         '(W) mov (1|M0) r10.1<1>:ud 0x0:ud\nsync.allwr\n' + end, 0),
        ('a transposed address rewritten', '(W) send.ugm (1|M0) r20 r10 null:0 0x0 0x02108580 {$1}\n'
         '(W) mov (1|M0) r10.1<1>:ud 0x0:ud\nsync.allwr\n' + end, 1),
        ('a wait behind a join', load + 'join (8|M0) LEnd\nsync.nop null {$1.dst}\nLEnd:\n' + read20 + end, 0),
        ('a load and its wait skipped under one flag', '(W&f1.0) ' + load[4:] + '(W&~f1.0) jmpi LNone\nsync.allwr\n'
         'LNone:\n' + read20 + end, 0),
        ('a wait skipped under a flag written again', '(W&f1.0) ' + load[4:]
         + '(W) cmp (1|M0) (eq)f1.0 null<1>:ud r1.0<0;1,0>:ud 0:uw\n(W&~f1.0) jmpi LNone\nsync.allwr\nLNone:\n' + read20 + end, 1),
        ('a math source rewritten', exp + 'mov (8|M0) r41.0<1>:f 0.0:f\nsync.allwr\n' + end, 1),
        ('a dpas source rewritten', dpas + 'mov (8|M0) r63.0<1>:f 0.0:f\nsync.allwr\n' + end, 1),
        ('beside the dpas sources', dpas + 'mov (8|M0) r64.0<1>:f 0.0:f\nsync.allwr\n' + end, 0),
        ('a dpasw holds four rows of src2', 'dpasw.8x8 (8|M0) r16:f null:f r48:hf r56.0:hf {$3}\n'
         'mov (8|M0) r60.0<1>:f 0.0:f\nsync.allwr\n' + end, 0),
        ('a macro source rewritten', 'dpas.8x8 (8|M0) r24:f null:f r72:hf r80.0:hf {Atomic}\n' + dpas
         + 'mov (8|M0) r72.0<1>:f 0.0:f\nsync.allwr\n' + end, 1),
    ]
    failed = [name for name, text, want in cases if bool(check(text)[0]) != bool(want)]
    if not any('load open' in message for _, message in check(load + end)[1]):
        failed.append('an end with a load open')
    print('selftest ' + ('FAILED: ' + ', '.join(failed) if failed else f'passed, {len(cases) + 1} cases'))
    return 1 if failed else 0


def straight(text, line, message):
    """True when no label and no jump lies between the instruction and the line: both run, one after the other."""
    sender = re.search(r'\(line (\d+)\)$', message)
    if not sender or int(sender.group(1)) >= line:
        return False
    between = text.splitlines()[int(sender.group(1)):line - 1]
    return not any(re.match(r'^\s*[A-Za-z_]\w*:', x) or re.match(
        r'^\s*(\([^)]*\)\s*)?(jmpi|goto|join|while|break|cont|if|else|endif|brc|brd|call|ret)\b', x) for x in between)


def main(args):
    if args == ['--selftest']:
        return selftest()
    if not args or args[0].startswith('--'):
        print(__doc__)
        return 2
    bad = certain = 0
    for path in args:
        text = Path(path).read_text()
        hazards, notes = check(text)
        sure = [straight(text, line, message) for line, message in hazards]
        certain += any(sure)
        for (line, message), alone in zip(hazards, sure):
            print(f'{path}:{line}: {message}' + (' -- straight code' if alone else ''))
        for line, message in notes:
            print(f'note {path}:{line}: {message}')
        bad += bool(hazards)
    print(f'{len(args)} files, {bad} with hazards, {certain} of them in straight code')
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
