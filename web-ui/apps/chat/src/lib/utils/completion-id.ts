/**
 * Records the completion id each streamed message answers with, once per message: an agentic run
 * takes several completions, each into a message of its own.
 */
export function completionIdRecorder(
	messageId: () => string,
	save: (messageId: string, completionId: string) => Promise<unknown>
): (completionId: string) => void {
	let recorded: string | null = null;

	return (completionId) => {
		const message = messageId();

		if (!completionId || recorded === message) return;

		recorded = message;
		save(message, completionId).catch(() => {
			recorded = null;
		});
	};
}
