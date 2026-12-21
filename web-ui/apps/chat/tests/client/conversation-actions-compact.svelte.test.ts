// The conversation's menu offers "Compact conversation" for the open chat, disabled with the same
// reason as the gauge's button, so it is reachable without the gauge and on a phone.

import {
	conversation,
	conversationMessages,
	MODEL_NAME,
	modelServerProps,
	seedStores,
	ServerRole
} from '../stories/chat/form/fixtures';
import ConversationActionsHarness from './components/ConversationActionsHarness.svelte';
import { afterEach, describe, expect, it } from 'vitest';
import { render } from 'vitest-browser-svelte';

function entry(container: HTMLElement) {
	return [...container.querySelectorAll('li')].find(
		(li) => li.textContent?.trim() === 'Compact conversation'
	);
}

describe('conversation menu', () => {
	let restore: (() => void) | null = null;

	afterEach(() => {
		restore?.();
		restore = null;
	});

	const seed = () => {
		restore = seedStores({
			activeConversation: conversation,
			activeMessages: conversationMessages(6000),
			modelProps: {
				[MODEL_NAME]: modelServerProps({
					default_generation_settings: { n_ctx: 32768 }
				} as Partial<ApiLlamaCppServerProps>)
			},
			serverProps: modelServerProps(),
			serverRole: ServerRole.MODEL
		});
	};

	it('lists Compact conversation for the open chat, disabled with its reason', () => {
		seed();

		const screen = render(ConversationActionsHarness, { conversation, isActive: true });
		const row = entry(screen.container);

		expect(row).toBeDefined();
		expect(row?.dataset.disabled).toBe('true');
		expect(row?.dataset.tooltip).toMatch(/Needs more than \d+ steps/);
	});

	it('leaves it out of another chat’s menu', () => {
		seed();

		const screen = render(ConversationActionsHarness, { conversation, isActive: false });

		expect(entry(screen.container)).toBeUndefined();
	});
});
