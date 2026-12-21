// Linux-only comparison of resident memory after equivalent stdio requests.
import { spawn } from 'node:child_process';
import { readFile } from 'node:fs/promises';
import { createInterface } from 'node:readline';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '../../..');
const servers = [
  ['rust', resolve(process.env.CALCULATOR_BINARY ?? resolve(root, 'mcps/calculator/target/release/zero-calculator')), []]
];
// Set this to an archived TypeScript calculator directory to repeat the comparison.
if (process.env.CALCULATOR_TYPESCRIPT_DIR)
  servers.push(['typescript', process.execPath, [resolve(process.env.CALCULATOR_TYPESCRIPT_DIR, 'main.ts'), '--stdio']]);

async function memory(pid) {
  const status = await readFile(`/proc/${pid}/status`, 'utf8');
  const smaps = await readFile(`/proc/${pid}/smaps_rollup`, 'utf8');
  const field = (text, name) => Number(new RegExp(`^${name}:\\s+(\\d+)`, 'm').exec(text)?.[1]);
  return { rssKiB: field(status, 'VmRSS'), peakRssKiB: field(status, 'VmHWM'), pssKiB: field(smaps, 'Pss') };
}

async function trial(name, command, args) {
  const child = spawn(command, args, { stdio: ['pipe', 'pipe', 'pipe'] });
  let errors = '';
  child.stderr.setEncoding('utf8').on('data', chunk => errors += chunk);
  const lines = createInterface({ input: child.stdout })[Symbol.asyncIterator]();
  const send = request => child.stdin.write(JSON.stringify(request) + '\n');
  const request = async (id, method, params) => {
    const start = performance.now();
    send({ jsonrpc: '2.0', id, method, params });
    const line = await lines.next();
    if (line.done) throw Error(`${name} exited: ${errors}`);
    const response = JSON.parse(line.value);
    if (response.id !== id || response.error || response.result?.isError) throw Error(JSON.stringify(response));
    return { response: response.result, ms: performance.now() - start };
  };
  try {
    await request(1, 'initialize', { protocolVersion: '2025-03-26', capabilities: {}, clientInfo: { name: 'memory-test', version: '1' } });
    send({ jsonrpc: '2.0', method: 'notifications/initialized' });
    const idle = await memory(child.pid);
    const arithmetic = await request(2, 'tools/call', { name: 'calculate', arguments: { expression: '2^1024+sqrt(4/9)' } });
    const afterArithmetic = await memory(child.pid);
    const symbolic = await request(3, 'tools/call', { name: 'calculate', arguments: { expression: 'x^3+2*x-5', operation: 'differentiate' } });
    const afterSymbolic = await memory(child.pid);
    const approximate = await request(4, 'tools/call', { name: 'calculate', arguments: { expression: 'sqrt(2)', operation: 'approximate', precision: 50 } });
    const afterApproximate = await memory(child.pid);
    const conversion = await request(5, 'tools/call', { name: 'calculate', arguments: { expression: '32', operation: 'convert', fromUnit: 'degF', toUnit: 'degC' } });
    const afterConversion = await memory(child.pid);
    return { name, idle, afterArithmetic, afterSymbolic, afterApproximate, afterConversion,
      arithmeticMs: arithmetic.ms, symbolicMs: symbolic.ms, approximateMs: approximate.ms, conversionMs: conversion.ms,
      arithmetic: arithmetic.response.structuredContent, symbolic: symbolic.response.structuredContent,
      approximate: approximate.response.structuredContent, conversion: conversion.response.structuredContent };
  } finally {
    child.stdin.end();
    child.kill();
  }
}

const runs = Number(process.env.CALCULATOR_RUNS ?? 3);
if (!Number.isInteger(runs) || runs < 1 || runs > 100) throw Error('CALCULATOR_RUNS must be an integer from 1 to 100');
for (const [name, command, args] of servers) {
  for (let run = 1; run <= runs; run++) console.log(JSON.stringify({ run, ...await trial(name, command, args) }));
}
