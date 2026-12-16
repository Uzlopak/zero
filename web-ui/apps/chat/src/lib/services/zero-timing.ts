import type { ChatMessagePromptProgress, ChatMessageTimings } from '../types/chat';

function rate(count?: number, ms?: number) {
	return count && ms && count > 0 && ms > 0 ? (count * 1000) / ms : undefined;
}

export function prefillProgress({ cache, processed, time_ms, total }: ChatMessagePromptProgress) {
	const fresh = Math.max(0, total - cache);
	const done = Math.min(fresh, Math.max(0, processed - cache));
	const remaining = fresh - done;
	const speed = rate(done, time_ms);
	return {
		done,
		remaining,
		total: fresh,
		rate: speed,
		eta: speed && remaining && time_ms >= 500 ? Math.ceil(remaining / speed) : undefined
	};
}

export function replyStats(t: ChatMessageTimings) {
	// The first output comes from the last prompt logits. Older saved messages
	// can lack server rates, so only count subsequent tokens as decode steps.
	const steps = (t.predicted_n ?? 0) - 1;
	return {
		total: (t.cache_n ?? 0) + (t.prompt_n ?? 0),
		prefill: t.prompt_per_second ?? rate(t.prompt_n, t.prompt_ms),
		decode: steps > 0 ? (t.predicted_per_second ?? rate(steps, t.predicted_ms)) : undefined
	};
}
