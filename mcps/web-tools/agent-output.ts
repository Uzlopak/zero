import { fromJsonSchema } from '@modelcontextprotocol/server';
import { AjvJsonSchemaValidator } from '@modelcontextprotocol/server/validators/ajv';
import contract from './schemas/agent_run.output.schema.json' with { type: 'json' };
import type { Json } from './synthesis.ts';

// Use the same schema object and Ajv cache for saved jobs and MCP responses.
const validator = new AjvJsonSchemaValidator();
export const checkAgentOutput = validator.getValidator(contract);
export const agentOutput = fromJsonSchema<Json>(contract, validator);
