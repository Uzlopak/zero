export type Tool = 'web_search' | 'web_fetch';
export type Task = {
  id: string;
  group: string;
  prompt: string;
  query: string;
  targets: string[];
  rubric: string;
  fault?: Tool;
};
export type Hit = { url: string; title: string; snippet: string; published?: string };
export type Call = {
  name: Tool;
  input: string;
  ms: number;
  results?: Hit[];
  page?: { url: string; text: string; source?: number };
  error?:
    | 'injected'
    | 'invalid arguments'
    | 'unlisted URL'
    | 'empty'
    | 'blocked'
    | 'unreadable'
    | 'timeout'
    | 'tool error';
};
export type Claim = { text: string; citations: { source: number; quote: string }[] };
export type Trial = {
  task: Task;
  calls: Call[];
  claims: Claim[];
  turns: number;
  ms: number;
  error?: string;
};
export type Grade = {
  success: boolean;
  claims: { supported: boolean; citations: boolean[] }[];
};
export type Grades = Record<string, Grade>;
export type Mode = 'smoke' | 'search' | 'agent';
export type Run = {
  version: 1;
  mode: Mode;
  suite: string;
  label: string;
  date: string;
  started: string;
  model?: string;
  node: string;
  trials: Trial[];
};
