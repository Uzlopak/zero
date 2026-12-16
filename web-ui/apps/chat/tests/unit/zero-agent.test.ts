import { expect, test } from 'vitest';
import { ZeroRun, pairedHistory, resumeAnchor } from '../../src/lib/services/zero-agent';

const request = (id: string, args: string) => ({
	id,
	function: { name: 'review', arguments: args }
});
const first = request('a', '{"items":[1,2],"x":{"z":3,"y":1}}');
const repeat = request('b', '{"x":{"y":1, "z":3}, "items":[1, 2]}');
const changed = request('c', '{"items":[2,1],"x":{"y":1,"z":3}}');
const assistant = { role: 'assistant' as const, content: '', tool_calls: [first, changed] };
const result = { role: 'tool' as const, tool_call_id: first.id, content: 'done' };

test('equivalent arguments are blocked, array order matters and persistent repeats end the run', () => {
	const run = new ZeroRun([]);
	expect(run.blocked(first)).toBe(false);
	expect(run.blocked(repeat)).toBe(true);
	expect(run.paused).toBe(false);
	expect(run.blocked(repeat)).toBe(true);
	expect(run.paused).toBe(true);
	expect(new ZeroRun([assistant, result]).blocked(changed)).toBe(false);
});

test('resume remembers only paired calls in this user turn and a new user request permits repeats', () => {
	const history = [assistant, result];
	expect(new ZeroRun(history).blocked(repeat)).toBe(true);
	expect(new ZeroRun([...history, { role: 'user', content: 'Run again' }]).blocked(first)).toBe(
		false
	);
	expect(pairedHistory(history)).toEqual([{ ...assistant, tool_calls: [first] }, result]);
	expect(assistant.tool_calls).toHaveLength(2);
	expect(pairedHistory([assistant, { role: 'user', content: 'new task' }])).toEqual([
		{ role: 'user', content: 'new task' }
	]);
});

test('out-of-order result ids stay paired within one batch only', () => {
	const other = { ...result, tool_call_id: changed.id };
	expect(pairedHistory([assistant, other, result])).toEqual([assistant, other, result]);
	expect(pairedHistory([assistant, result, assistant, other])).toEqual([
		{ ...assistant, tool_calls: [first] },
		result,
		{ ...assistant, tool_calls: [changed] },
		other
	]);
});

test('resume branches from the last saved result, never from a later answer', () => {
	const messages = [
		{ role: 'user', content: 'go' },
		{ role: 'assistant', content: '', toolCalls: JSON.stringify([first]) },
		{ role: 'tool', content: 'done', toolCallId: 'a' }
	];
	expect(resumeAnchor(messages)).toBe(2);
	expect(resumeAnchor([...messages, { role: 'assistant', content: '' }])).toBe(2);
	expect(resumeAnchor([...messages, { role: 'assistant', content: 'Finished' }])).toBe(-1);
	expect(resumeAnchor(messages.slice(0, 2))).toBe(0);
	expect(resumeAnchor([{ role: 'user', content: 'hello' }])).toBe(-1);
});

test('a reported failure allows one fresh approval, then blocks another identical retry', () => {
	const run = new ZeroRun([]);
	expect(run.blocked(first)).toBe(false);
	run.failed(first);
	expect(run.blocked(repeat)).toBe(false);
	run.failed(repeat);
	expect(run.blocked(first)).toBe(true);
});
