import type { ApiChatCompletionRequest, ApiChatCompletionTool } from '../types/api';
import { pairedHistory } from './zero-agent';

// The GPU grammar needs a closed object for tools that declare no arguments.
// Leave maps, references and compound schemas supplied by MCP servers intact.
function toolDefinition(tool: ApiChatCompletionTool): ApiChatCompletionTool {
	const schema = tool.function.parameters;
	if (
		schema.type !== 'object' ||
		!schema.properties ||
		typeof schema.properties !== 'object' ||
		Object.keys(schema.properties).length ||
		(Array.isArray(schema.required) && schema.required.length) ||
		Object.keys(schema).some(
			(key) => !['type', 'properties', 'required', 'title', 'description', '$schema'].includes(key)
		)
	)
		return tool;
	return {
		...tool,
		function: { ...tool.function, parameters: { ...schema, additionalProperties: false } }
	};
}

// Keep server defaults when an override is blank. The upstream client also
// prepares sampler and stream-control options that Zero does not implement.
export function zeroRequest(body: ApiChatCompletionRequest, seed?: number) {
	return {
		messages: pairedHistory(body.messages),
		tools: body.tools?.length ? body.tools.map(toolDefinition) : undefined,
		model: body.model,
		stream: body.stream,
		stream_options: body.stream ? { include_usage: true } : undefined,
		return_progress: body.stream || undefined,
		temperature: body.temperature,
		top_p: body.top_p,
		repeat_penalty: body.repeat_penalty,
		repeat_last_n: body.repeat_last_n,
		presence_penalty: body.presence_penalty,
		frequency_penalty: body.frequency_penalty,
		max_tokens: body.max_tokens,
		seed,
		enable_thinking: body.chat_template_kwargs?.enable_thinking,
		reasoning_effort: body.reasoning_effort
	};
}
