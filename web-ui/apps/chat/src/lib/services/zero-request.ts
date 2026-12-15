import type { ApiChatCompletionRequest } from '../types/api';

// Keep server defaults when an override is blank. The upstream client also
// prepares sampler and stream-control options that Zero does not implement.
export function zeroRequest(body: ApiChatCompletionRequest, seed?: number) {
	return {
		messages: body.messages,
		model: body.model,
		stream: body.stream,
		stream_options: body.stream ? { include_usage: true } : undefined,
		return_progress: body.stream || undefined,
		temperature: body.temperature,
		top_p: body.top_p,
		max_tokens: body.max_tokens,
		seed,
		enable_thinking: body.chat_template_kwargs?.enable_thinking,
		reasoning_effort: body.reasoning_effort
	};
}
