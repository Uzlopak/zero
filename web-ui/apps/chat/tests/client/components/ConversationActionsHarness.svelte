<script lang="ts">
	import ConversationActions from '#lib/components/app/navigation/ConversationActions.svelte';
	import type { ComponentProps } from 'svelte';

	let props: Omit<ComponentProps<typeof ConversationActions>, 'children'> = $props();
</script>

<ConversationActions {...props}>
	{#snippet children(actions)}
		<ul>
			{#each actions as action (action.label)}
				<li data-disabled={action.disabled ?? false} data-tooltip={action.tooltip ?? ''}>
					{action.label}
				</li>
			{/each}
		</ul>
	{/snippet}
</ConversationActions>
