import { parseToolCalls } from './agentic';
import { collectToolActivity } from './tool-call-phrasing';
import { formatToolActivity, type ToolActivity } from '@ggml-org/llama-harness';
import { COMPACTION, NEWLINE } from '#lib/constants/index.ts';
import { MessageRole, MessageType } from '#lib/enums/index.ts';
import type {
	ChatMessageTimings,
	DatabaseMessage,
	DatabaseMessageExtra
} from '#lib/types/index.ts';

/** Whether a message belongs to the prefix every request keeps first. */
function isPrefix(message: DatabaseMessage): boolean {
	return message.role === MessageRole.SYSTEM || message.type === MessageType.ROOT;
}

/** Whether a message is a compaction node holding its summary. */
function isBoundary(message: DatabaseMessage): boolean {
	return message.type === MessageType.COMPACTION && message.content.trim().length > 0;
}

/**
 * Where each step of a message list starts. A step is what the model reads
 * as one unit: a user message, or an assistant message with the tool
 * results that follow it, so a cut never separates a tool call from its
 * result. The prefix and the compaction nodes are no steps.
 */
function stepStarts(messages: DatabaseMessage[]): number[] {
	const starts: number[] = [];

	messages.forEach((m, i) => {
		if (isPrefix(m) || m.type === MessageType.COMPACTION || m.role === MessageRole.TOOL) return;

		starts.push(i);
	});

	return starts;
}

/**
 * Applies the compaction boundary to a branch message list before it is
 * sent to the model: the system prefix, then the last compaction node as a
 * copy whose content frames its summary, then the steps it kept right
 * before it, then everything after it. Older compaction nodes and the steps
 * they summarized are dropped. The display row stays clean while the model
 * receives the framing.
 *
 * A list without a compaction node is returned as-is.
 */
export function sliceAtLastCompaction(messages: DatabaseMessage[]): DatabaseMessage[] {
	let boundary = -1;

	for (let i = messages.length - 1; i >= 0; i--) {
		// An empty compaction node is an interrupted compaction and carries
		// no summary, so it never acts as a boundary.
		if (isBoundary(messages[i])) {
			boundary = i;

			break;
		}
	}

	if (boundary === -1) return messages;

	const before = messages.slice(0, boundary);
	const compactionNode = messages[boundary];
	// the files and tools the summarized steps used follow the summary, as code recorded them
	const summary = [
		compactionNode.content,
		compactionNode.toolActivity && formatToolActivity(compactionNode.toolActivity)
	]
		.filter(Boolean)
		.join(NEWLINE.repeat(2));
	const framedNode: DatabaseMessage = {
		...compactionNode,
		// a replacement function keeps the summary literal: a string would read
		// $& or $$ in it as patterns
		content: COMPACTION.CONTEXT_TEMPLATE.replace(COMPACTION.SUMMARY_PLACEHOLDER, () => summary)
	};
	const steps = before.filter((m) => !isPrefix(m) && m.type !== MessageType.COMPACTION);
	const starts = stepStarts(steps);
	const kept = Math.min(compactionNode.kept ?? 0, starts.length);
	const from = kept > 0 ? starts[starts.length - kept] : steps.length;

	return [
		...before.filter(isPrefix),
		framedNode,
		...steps.slice(from),
		...messages.slice(boundary + 1)
	];
}

/**
 * Where a compaction of the list the model reads cuts it: the summary
 * request sends what comes before the cut, the very prefix the model last
 * read, so the server reuses its cache, and the preserved steps after it
 * stay as written. Null when no step lies before the preserved ones.
 */
export function compactionCut(view: DatabaseMessage[], preserve: number): number | null {
	const starts = stepStarts(view);
	const folded = starts.length - preserve;

	if (folded < 1) return null;

	return preserve > 0 ? starts[folded] : view.length;
}

// The opening words of a message, on one line.
function opening(text: string): string {
	return text.replace(/\s+/g, ' ').trim().slice(0, COMPACTION.BOUNDARY_QUOTE_CHARS);
}

// How the instruction points at a step: by its opening words, or, for an assistant step
// without text, by its first tool call in plain words, which models follow better than JSON.
function describeStep(message: { content: unknown; role: unknown; tool_calls?: unknown }): string {
	const parts = Array.isArray(message.content) ? message.content : [];
	const text = opening(
		typeof message.content === 'string'
			? message.content
			: parts.map((part) => (part as { text?: string }).text ?? '').join(' ')
	);
	const own = message.role === MessageRole.ASSISTANT;
	const calls = message.tool_calls as
		| Array<{ function?: { name?: string; arguments?: string } }>
		| undefined;
	const call = calls?.[0]?.function;

	if (!text && call) {
		let args: unknown = null;

		try {
			args = JSON.parse(call.arguments ?? '');
		} catch {
			// A call cut off mid-arguments is named without them.
		}
		const given =
			args && typeof args === 'object'
				? Object.entries(args)
						.map(
							([key, value]) =>
								`${key} ${typeof value === 'string' ? value : JSON.stringify(value)}`
						)
						.join(', ')
				: '';

		return `your ${call.name} call${given ? ` with ${opening(given)}` : ''}`;
	}

	return `${own ? 'your reply' : 'the user message'} that begins ${JSON.stringify(text)}`;
}

// The first of the last `kept` steps of the request.
function keptBoundary(messages: Array<{ content: unknown; role: unknown }>, kept: number): string {
	const steps = messages.filter(
		(m) => m.role === MessageRole.USER || m.role === MessageRole.ASSISTANT
	);
	const first = steps[Math.max(steps.length - kept, 0)];

	return first ? describeStep(first) : 'the last steps';
}

/**
 * The summary request: the messages a normal next turn sends, the kept steps included, then the
 * instruction as the last user message. The server holds that very conversation, so it reads only
 * the instruction. The prompt says what to leave out: the kept steps stay in the conversation
 * after the summary.
 */
export function withCompactionInstruction<T extends { content: unknown; role: unknown }>(
	messages: T[],
	prompt: string,
	kept: number
): Array<T | { content: string; role: MessageRole.USER }> {
	const scope =
		kept > 0
			? `${COMPACTION.KEPT_STEPS_SCOPE.replace(COMPACTION.BOUNDARY_PLACEHOLDER, () =>
					keptBoundary(messages, kept)
				).replace(COMPACTION.KEPT_PLACEHOLDER, kept === 1 ? 'step' : `${kept} steps`)}\n\n`
			: '';

	return [...messages, { content: scope + prompt, role: MessageRole.USER }];
}

/**
 * Why a conversation cannot be compacted now, in a few words for the button that would do it; null
 * when it can. `preserve` is the number of steps a compaction keeps as written.
 */
export function compactionBlocker(messages: DatabaseMessage[], preserve: number): string | null {
	if (canCompactMessages(messages, preserve)) return null;

	return preserve > 0 ? `Needs more than ${preserve} steps` : 'Nothing to compact yet';
}

/**
 * A branch is compactable when the list the model reads holds at least one
 * step before the preserved ones: anything less has nothing worth
 * summarizing.
 */
export function canCompactMessages(messages: DatabaseMessage[], preserve: number): boolean {
	return compactionCut(sliceAtLastCompaction(messages), preserve) !== null;
}

/**
 * The context size the compaction shrank: the timings of the last stamped
 * message ahead of the node, i.e. what the branch carried when the summary
 * was requested. Null while nothing ahead of the node is stamped.
 */
export function compactionTokensBefore(
	messages: DatabaseMessage[],
	node: DatabaseMessage
): number | null {
	const nodeIndex = messages.findIndex((m) => m.id === node.id);
	const timings =
		nodeIndex > 0 ? lastContextBearingMessage(messages.slice(0, nodeIndex))?.timings : undefined;

	if (!timings) return null;

	const tokens = timingsTokens(timings);

	return tokens > 0 ? tokens : null;
}

/** What a stamped turn's timings say the context held: what the model read, from the
 *  cache and afresh, and what it wrote. */
export function timingsTokens(timings: ChatMessageTimings): number {
	return (timings.prompt_n ?? 0) + (timings.cache_n ?? 0) + (timings.predicted_n ?? 0);
}

/** The share of the model's window that `used` tokens take, in whole percent; null if unknown. */
export function percentOfContext(used: number, contextTotal: number | null): number | null {
	if (contextTotal === null || contextTotal <= 0) return null;

	return Math.round((used / contextTotal) * 100);
}

/**
 * What a branch holds now, in tokens, as the turn that last reported timings measured it. A
 * compaction node carries the reduced context, so it counts like a turn; until it is measured the
 * size is unknown, since the turns before it no longer say what the model reads.
 */
export function contextTokensOf(messages: DatabaseMessage[]): number | null {
	for (let i = messages.length - 1; i >= 0; i--) {
		const m = messages[i];

		if (isBoundary(m)) return m.timings ? timingsTokens(m.timings) : null;

		if (m.role === MessageRole.ASSISTANT && m.timings) return timingsTokens(m.timings);
	}

	return null;
}

/** The text attachments carry, e.g. a file's or a prompt's; media is not counted. */
function extraChars(extras: DatabaseMessageExtra[] | undefined): number {
	return (extras ?? []).reduce(
		(sum, extra) =>
			sum + ('content' in extra && typeof extra.content === 'string' ? extra.content.length : 0),
		0
	);
}

/** Roughly how many tokens text takes, attachments' text included, for what no request has measured yet. */
export function estimateTokens(
	messages: Array<Pick<DatabaseMessage, 'content'> & Partial<DatabaseMessage>>
): number {
	const chars = messages.reduce(
		(sum, m) =>
			sum +
			m.content.length +
			(m.reasoningContent?.length ?? 0) +
			(m.toolCalls?.length ?? 0) +
			extraChars(m.extra),
		0
	);

	return Math.ceil(chars / COMPACTION.CHARS_PER_TOKEN);
}

/**
 * The context, in tokens, at which a conversation is compacted on its own: its budget of the
 * model's window, and no later than leaves room for a response of `maxTokens` (0 for no limit).
 * Null when the window is unknown or the budget is no number in range: an emptied field reads as 0,
 * which is no budget, not a standing order to compact.
 */
export function compactionThreshold(
	contextTotal: number | null,
	budgetPercent: number,
	maxTokens: number
): number | null {
	if (contextTotal === null || contextTotal <= 0) return null;

	if (!Number.isFinite(budgetPercent) || budgetPercent < COMPACTION.MIN_BUDGET_PERCENT) return null;

	const budget = Math.floor((contextTotal * budgetPercent) / 100);

	return maxTokens > 0 && maxTokens < contextTotal
		? Math.min(budget, contextTotal - maxTokens)
		: budget;
}

/**
 * What is left of a window holding `used` tokens: the buffer past the threshold auto-compaction
 * acts at, and the free space before it. Without auto-compaction it is all free.
 */
export function contextRoom(
	total: number,
	used: number,
	threshold: number | null
): { buffer: number; free: number } {
	const room = Math.max(0, total - used);
	const buffer = threshold === null ? 0 : Math.min(room, Math.max(0, total - threshold));

	return { buffer, free: room - buffer };
}

/** Whether a conversation holding `used` tokens has reached the threshold it compacts at. */
export function shouldAutoCompact(used: number | null, threshold: number | null): boolean {
	return used !== null && threshold !== null && used >= threshold;
}

/** Ask for the full rendered prompt within 10% of the threshold or when timings are absent. */
export async function shouldCompactPrompt(
	estimate: number | null,
	threshold: number | null,
	count?: () => Promise<number | null>
): Promise<boolean> {
	if (threshold === null || (estimate !== null && estimate < 0.9 * threshold)) return false;

	const exact = await count?.().catch(() => null);

	return shouldAutoCompact(exact ?? estimate, threshold);
}

/**
 * How many of the latest steps a compaction of the list keeps as written: at most `maxSteps`, and
 * only as many as fit in `tailTokens` together, so a step too large for it is summarized too.
 * Without a token budget the steps alone count.
 */
export function keptSteps(
	view: DatabaseMessage[],
	maxSteps: number,
	tailTokens: number | null
): number {
	const starts = stepStarts(view);

	let kept = 0;
	let tokens = 0;

	for (let i = starts.length - 1; i >= 0 && kept < maxSteps; i--) {
		tokens += estimateTokens(view.slice(starts[i], starts[i + 1] ?? view.length));

		if (tailTokens !== null && tokens > tailTokens) break;

		kept++;
	}

	return kept;
}

/**
 * The steps a compaction keeps once the context overflowed a run: at most
 * `COMPACTION.OVERFLOW_KEPT_STEPS` of the `kept` the sizes allowed, so the summary reads a prefix
 * an earlier request fit, and none when the branch has no other step to summarize.
 */
export function overflowKeptSteps(view: DatabaseMessage[], kept: number): number {
	return Math.max(0, Math.min(kept, COMPACTION.OVERFLOW_KEPT_STEPS, stepStarts(view).length - 1));
}

/**
 * What the tool calls of `messages` acted on, after what the compaction node among them recorded:
 * a compaction keeps it beside its summary. Paths are listed relative to where each call ran: its
 * result's working directory, else the conversation's `cwd`. A path's `~` stands for `home`.
 */
export function toolActivityOf(
	messages: DatabaseMessage[],
	{ cwd, home }: { cwd?: string | null; home?: string | null } = {}
): ToolActivity {
	const cwdOf = new Map(
		messages.filter((m) => m.role === MessageRole.TOOL).map((m) => [m.toolCallId, m.toolCwd])
	);
	const calls = messages.flatMap((m) =>
		parseToolCalls(m.toolCalls).map(({ function: call, id }) => ({
			arguments: call?.arguments ?? '',
			cwd: cwdOf.get(id) ?? cwd ?? undefined,
			home: home ?? undefined,
			name: call?.name ?? ''
		}))
	);

	return collectToolActivity(
		calls,
		messages.find((m) => m.type === MessageType.COMPACTION)?.toolActivity
	);
}

/**
 * Returns the message carrying the current context size of the branch: the
 * latest assistant turn or compaction node holding timings. A compaction
 * node is stamped with the prompt timings of the reduced context by the
 * post-compaction pre-encode, so it supersedes earlier assistant turns.
 */
export function lastContextBearingMessage(
	messages: DatabaseMessage[]
): DatabaseMessage | undefined {
	for (let i = messages.length - 1; i >= 0; i--) {
		const m = messages[i];

		if (m.role === MessageRole.ASSISTANT && m.timings) return m;

		if (m.type === MessageType.COMPACTION && m.timings) return m;
	}

	return undefined;
}
