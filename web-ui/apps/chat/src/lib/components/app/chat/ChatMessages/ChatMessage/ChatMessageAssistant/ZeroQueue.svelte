<script lang="ts">
	import { Clock } from '@lucide/svelte';
	import { useNow } from '#lib/hooks/use-now.svelte.ts';
	import { getAuthHeaders } from '#lib/utils/api-headers.ts';
	import { formatElapsedTime } from '#lib/utils/formatters.ts';
	import { onMount } from 'svelte';

	let { queue }: { queue: { id: string; position: number } } = $props();
	let position = $derived(queue.position);
	let started = $state(Date.now());
	const now = useNow(() => position > 0);

	onMount(() => {
		const controller = new AbortController();
		let timer: ReturnType<typeof setTimeout>;

		async function refresh() {
			try {
				const response = await fetch('./queue', {
					cache: 'no-store',
					headers: getAuthHeaders(),
					redirect: 'error',
					signal: controller.signal
				});
				if (response.ok) {
					const rows: { request_id: string; position: number; queue_ms?: number }[] =
						await response.json();
					const row = rows.find((item) => item.request_id === queue.id);
					if (!row) {
						position = 0;
						return;
					}
					position = row.position;
					if (row.queue_ms !== undefined) started = Date.now() - row.queue_ms;
				}
			} catch {
				// The stream still delivers prefill and generation if polling fails.
			}
			if (!controller.signal.aborted) timer = setTimeout(refresh, 1000);
		}

		timer = setTimeout(refresh, 1000);
		return () => {
			controller.abort();
			clearTimeout(timer);
		};
	});
</script>

<div class="flex flex-wrap items-center gap-2 py-2 text-body-sm tabular-nums">
	<Clock aria-hidden="true" class="size-icon-md text-muted-foreground" />
	<span role="status">{position ? `Queue position ${position}` : 'Preparing response…'}</span>
	{#if position}
		<span class="text-caption text-muted-foreground"
			>Waiting {formatElapsedTime(now.current - started)}</span
		>
	{/if}
</div>
