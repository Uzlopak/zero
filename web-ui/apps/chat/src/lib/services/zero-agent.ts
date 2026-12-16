import type { ApiChatCompletionToolCall, ApiChatMessageData } from '../types/api';

export const UNKNOWN_OUTCOME =
	'Tool outcome unknown. Check the external state before requesting another attempt.';
export const BLOCKED_CALL =
	'Repeated tool call blocked. Use the previous result or explain why you cannot continue.';

type Row = {
	role: string;
	content: string;
	toolCalls?: string;
	toolCallId?: string;
	agentInterrupted?: boolean;
};

// A reload can leave an empty assistant row, a batch awaiting permission, or a
// saved tool result without a final answer. Branch from the last durable step.
export function resumeAnchor(rows: readonly Row[]): number {
	let index = rows.length - 1;
	const tail = rows[index];
	if (tail?.role === 'assistant') {
		if (!tail.agentInterrupted && !tail.toolCalls && tail.content.trim()) return -1;
		index--;
		if (tail.toolCalls && rows[index]?.role === 'user') return index;
	}
	return rows[index]?.role === 'tool' && rows[index].toolCallId ? index : -1;
}

// A pending approval never ran. Preserve just the calls with recorded results
// in this batch, even when a server restart reuses an older turn's call ID.
export function pairedHistory(messages: ApiChatMessageData[]): ApiChatMessageData[] {
	if (!messages.some((message) => message.tool_calls?.length)) return messages;
	const history: ApiChatMessageData[] = [];
	for (const [index, message] of messages.entries()) {
		if (message.role !== 'assistant' || !message.tool_calls?.length) {
			history.push(message);
			continue;
		}
		const answered = new Set<string>();
		for (let i = index + 1; messages[i]?.role === 'tool'; i++) {
			const id = messages[i].tool_call_id;
			if (id) answered.add(id);
		}
		const calls = message.tool_calls.filter((call) => call.id && answered.has(call.id));
		if (calls.length) history.push({ ...message, tool_calls: calls });
		else if (message.content) history.push({ ...message, tool_calls: undefined });
	}
	return history;
}

function signature(call: ApiChatCompletionToolCall): string {
	const args = call.function?.arguments || '{}';
	let normalized = args;
	try {
		normalized = JSON.stringify(JSON.parse(args), (_, value) =>
			value && typeof value === 'object' && !Array.isArray(value)
				? Object.fromEntries(
						Object.keys(value)
							.sort()
							.map((key) => [key, value[key]])
					)
				: value
		);
	} catch {
		// Imported history may contain arguments from a truncated response.
	}
	return JSON.stringify([call.function?.name, normalized]);
}

export class ZeroRun {
	private seen = new Set<string>();
	private retried = new Set<string>();
	private repeats = 0;

	constructor(messages: ApiChatMessageData[]) {
		const lastUser = messages.findLastIndex((message) => message.role === 'user');
		for (const message of pairedHistory(messages.slice(lastUser + 1))) {
			for (const call of message.tool_calls ?? []) this.seen.add(signature(call));
		}
	}

	// Give the model one chance to finish using the previous result. A second
	// consecutive duplicate ends the loop without dispatch or a new approval.
	get paused(): boolean {
		return this.repeats >= 2;
	}

	blocked(call: ApiChatCompletionToolCall): boolean {
		const key = signature(call);
		if (this.seen.has(key)) {
			this.repeats++;
			return true;
		}
		this.repeats = 0;
		this.seen.add(key);
		return false;
	}

	// A tool reporting a known failure may be retried once with fresh approval.
	// Transport failures, cancellations and denials never take this path.
	failed(call: ApiChatCompletionToolCall): void {
		const key = signature(call);
		if (!this.retried.has(key)) {
			this.seen.delete(key);
			this.retried.add(key);
		}
	}
}
