<script lang="ts">
	import ZeroQueue from './ZeroQueue.svelte';
	import { ZERO_UI } from '#lib/constants/app.constants.ts';
	import { prefillProgress } from '#lib/services/zero-timing.ts';
	import { chatStore } from '#lib/stores/index.ts';

	interface Props {
		text: string;
	}

	let { text }: Props = $props();
	const state = $derived(ZERO_UI ? chatStore.processing.activeState : null);
	const prompt = $derived(state?.promptProgress);
	const fmt = new Intl.NumberFormat(undefined, { maximumFractionDigits: 1 }).format;
</script>

{#if state?.queue}
	{#key state.queue.id}
		<ZeroQueue queue={state.queue} />
	{/key}
{:else if prompt}
	{@const progress = prefillProgress(prompt)}
	{#if progress.remaining}
		<div class="grid max-w-md gap-2 py-2 text-caption tabular-nums text-muted-foreground">
			<div class="flex flex-wrap items-center justify-between gap-2">
				<span class="text-label text-foreground"
					>Prefill {Math.floor((progress.done / progress.total) * 100)}%</span
				>
				<span>{fmt(progress.done)} / {fmt(progress.total)} new tokens</span>
			</div>
			<progress
				aria-label="Prefill"
				class="h-1.5 w-full appearance-none overflow-hidden rounded-full border-0 bg-muted"
				max={progress.total}
				value={progress.done}
			></progress>
			<div class="flex flex-wrap items-center gap-x-4 gap-y-1">
				<span>{fmt(prompt.cache)} cached</span>
				{#if progress.rate}<span>{fmt(progress.rate)} tok/s</span>{/if}
				{#if progress.eta}<span class="ml-auto">About {progress.eta}s left</span>{/if}
			</div>
		</div>
	{:else}
		<div class="shimmer-text py-1.5 text-body-sm">Generating…</div>
	{/if}
{:else}
	<div class="py-1.5 text-body-sm">
		<span class="shimmer-text font-medium">{text}</span>
	</div>
{/if}

<style>
	progress::-webkit-progress-bar {
		background: transparent;
	}

	progress::-webkit-progress-value {
		background: var(--action-primary);
	}

	progress::-moz-progress-bar {
		background: var(--action-primary);
	}
</style>
