<script lang="ts">
	import { BookOpenText, Gauge, Layers, Sparkles, WholeWord } from '@lucide/svelte';
	import { ChatMessageStatisticsBadge } from '#lib/components/app/index.ts';
	import { replyStats } from '#lib/services/zero-timing.ts';
	import type { ChatMessageTimings } from '#lib/types/chat.js';
	import { formatPerformanceTime } from '#lib/utils/formatters.ts';

	let { timings }: { timings: ChatMessageTimings } = $props();
	const stats = $derived(replyStats(timings));
	const fmt = new Intl.NumberFormat(undefined, { maximumFractionDigits: 2 }).format;
	const output = $derived(timings.predicted_n);
</script>

<div aria-label="Reply statistics" class="flex flex-wrap items-center gap-2" role="group">
	{#if output !== undefined}
		<ChatMessageStatisticsBadge
			icon={WholeWord}
			tooltipLabel="Generated tokens, including reasoning"
			value={`${fmt(output)} ${output === 1 ? 'token' : 'tokens'}`}
		/>
	{/if}
	{#if stats.prefill}
		<ChatMessageStatisticsBadge
			icon={BookOpenText}
			tooltipLabel={`${fmt(timings.prompt_n ?? 0)} new prompt tokens in ${formatPerformanceTime(timings.prompt_ms ?? 0)}`}
			value={`Prefill ${fmt(stats.prefill)} tok/s`}
		/>
	{/if}
	{#if stats.decode}
		<ChatMessageStatisticsBadge
			icon={Gauge}
			tooltipLabel={`Decode time after the first token · ${formatPerformanceTime(timings.predicted_ms ?? 0)}`}
			value={`Decode ${fmt(stats.decode)} tok/s`}
		/>
	{/if}
	{#if timings.cache_n !== undefined && stats.total}
		<ChatMessageStatisticsBadge
			icon={Layers}
			tooltipLabel="Prompt tokens reused from the cached prefix"
			value={`${fmt(timings.cache_n)} of ${fmt(stats.total)} cached`}
		/>
	{/if}
	{#if timings.draft_n && timings.draft_n_accepted !== undefined}
		<ChatMessageStatisticsBadge
			icon={Sparkles}
			tooltipLabel={`${fmt((100 * timings.draft_n_accepted) / timings.draft_n)}% draft acceptance`}
			value={`${fmt(timings.draft_n_accepted)} of ${fmt(timings.draft_n)} drafts accepted`}
		/>
	{/if}
</div>
