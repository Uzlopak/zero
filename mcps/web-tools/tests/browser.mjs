// Real Zero chat / Chromium integration. Requires an HTTP-enabled Rust build,
// a Zero executable with the chat UI embedded, and Playwright's Node package.
import assert from 'node:assert/strict';
import { createServer } from 'node:http';
import { createServer as createHttpsServer } from 'node:https';
import { createServer as createTcpServer } from 'node:net';
import { createRequire } from 'node:module';
import { spawn } from 'node:child_process';
import { once } from 'node:events';
import { setTimeout as delay } from 'node:timers/promises';
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = fileURLToPath(new URL('../../../', import.meta.url));
const packageRoot = process.env.ZERO_PLAYWRIGHT_ROOT ?? resolve(root, 'web-ui/apps/chat');
const require = createRequire(resolve(packageRoot, 'package.json'));
const { chromium } = require('playwright');
const enginePath = process.env.ZERO_BROWSER_ENGINE ?? resolve(root, 'build/zero');
const mcpPath = process.env.ZERO_WEB_RUST_BINARY ?? resolve(root, 'mcps/web-tools/target/debug/zero-web-tools');
const fixtureBinary = process.env.ZERO_WEB_TEST_FIXTURE_BINARY;
const fixtureMode = Boolean(fixtureBinary);
const fixturePage = 'https://public.test/page';
async function freePort() {
  const server=createTcpServer();server.listen(0,'127.0.0.1');await once(server,'listening');const port=server.address().port;
  await new Promise(done=>server.close(done));return port;
}
async function ready(url, child) {
  for(let i=0;i<150;i++){assert.equal(child.exitCode,null,`${url}: process exited`);try{const result=await fetch(url);if(result.ok)return;}catch{}await delay(50);}
  throw new Error(`Not ready: ${url}`);
}
async function mcpReady(url, child) {
  for(let i=0;i<150;i++){assert.equal(child.exitCode,null,`${url}: MCP process exited; check that the binary has HTTP enabled`);try{const result=await fetch(url,{method:'OPTIONS'});if(result.status===204)return;}catch{}await delay(50);}
  throw new Error(`MCP not ready: ${url}`);
}
function sendJson(res, data){res.writeHead(200,{'content-type':'application/json'}).end(JSON.stringify(data));}
let searches=0, modelCalls=0, pageReads=0, searchClosed=false, releasePlanning, releaseResearch;
const planningGate=new Promise(resolve=>{releasePlanning=resolve;});
const researchGate=new Promise(resolve=>{releaseResearch=resolve;});
// The TLS server is only used with the ignored libtest fixture, whose resolver
// maps public.test to this loopback port and rejects every other hostname.
let pages;
if(fixtureMode){
  const tls=resolve(root,'mcps/web-tools/tests/fixtures/tls');
  pages=createHttpsServer({key:readFileSync(resolve(tls,'server-key.pem')),cert:readFileSync(resolve(tls,'server.pem'))},(req,res)=>{
    pageReads++;
    if(req.url!=='/page'){res.writeHead(404).end();return;}
    const text='Reference version 42'.padEnd(2999,'.')+'😀truncated';
    res.writeHead(200,{'content-type':'text/html; charset=utf-8'}).end(`<title>Fixture Guide</title><main><p>${text}</p></main>`);
  });
  pages.listen(0,'127.0.0.1');await once(pages,'listening');
}
const provider=createServer(async(req,res)=>{
  if(req.url.startsWith('/search')) {
    searches++;
    if(searches===1){res.once('close',()=>{searchClosed=true;});res.writeHead(200,{'content-type':'application/json'});res.write('{"results":[');return;}
    sendJson(res,{results:[{url:fixtureMode?fixturePage:'https://example.invalid/page',title:'Fixture guide',content:'Read the fixture guide.'}]});return;
  }
  modelCalls++;
  if(modelCalls===1)await researchGate;
  if(modelCalls===3)await planningGate;
  const content=modelCalls%2===1?{queries:['research']}:{text:'Research complete [1]',sourceIds:[1]};
  sendJson(res,{choices:[{message:{content:JSON.stringify(content)}}]});
});
provider.listen(0,'127.0.0.1');await once(provider,'listening');
const backend=provider.address().port, mcpPort=await freePort();
let enginePort=await freePort();
while(enginePort===mcpPort) enginePort=await freePort();
const origin=`http://127.0.0.1:${enginePort}`, endpoint=`http://127.0.0.1:${mcpPort}/mcp`;
let mcp,engine,browser;
try {
  const env={...process.env, WEB_TOOLS_PORT:String(mcpPort), WEB_TOOLS_ORIGIN:origin, WEB_TOOLS_ENABLED:'all', WEB_TOOLS_DB:':memory:', WEB_TOOLS_TOKEN:'', WEB_TOOLS_USER_AGENT:'', SEARXNG_URL:`http://127.0.0.1:${backend}/search`, MODEL_URL:`http://127.0.0.1:${backend}/model`, MODEL_KEY:''};
  for(const key of ['WEB_TOOLS_COORD_DB','WEB_TOOLS_COORD_GROUP','WEB_TOOLS_RATE_LIMITS'])delete env[key];
  if(fixtureMode){
    env.ZERO_WEB_TEST_FIXTURE_MODE='http';env.ZERO_WEB_TEST_PAGE_PORT=String(pages.address().port);
    mcp=spawn(fixtureBinary,['--exact','fetch::mcp_fixture::fixture_mcp_server','--ignored','--nocapture','--quiet'],{env,stdio:'ignore'});
  }else mcp=spawn(mcpPath,['--http'],{env,stdio:'ignore'});
  engine=spawn(enginePath,['serve','--fake','-c','16384','--port',String(enginePort),'--mcp-origin',new URL(endpoint).origin],{stdio:'ignore'});
  await ready(`${origin}/health`,engine);
  await mcpReady(endpoint,mcp);
  const index=await fetch(origin);assert(index.ok,'Zero executable must have its chat UI embedded');
  browser=await chromium.launch({executablePath:process.env.CHROME_BIN || '/usr/bin/google-chrome',args:['--disable-gpu']});
  async function chat(url) {
    const page=await browser.newPage();page.setDefaultTimeout(7000);
    await page.route('https://**/*',route=>route.abort());
    await page.addInitScript(url=>{if(!localStorage.getItem('LlamaUi.config'))localStorage.setItem('LlamaUi.config',JSON.stringify({enableMcp:true,mcpServers:JSON.stringify([{enabled:true,id:'web',name:'Web Tools',url}])}));},url);
    await page.goto(origin);return page;
  }
  let page=await chat(endpoint);
  async function send(name,key,value,expected,repeat=1,extra=[]){
    const params=[[key,value],...extra].map(([k,v])=>`<parameter=${k}>\n${v}\n</parameter>`).join('\n');
    const call=`<tool_call>\n<function=${name}>\n${params}\n</function>\n</tool_call>`;
    await page.getByRole('textbox',{name:'Type a message...'}).fill(Array(repeat).fill(call).join('\n'));
    const request=page.waitForRequest('**/v1/chat/completions');await page.getByRole('textbox',{name:'Type a message...'}).press('Enter');
    const tools=(await request).postDataJSON().tools;assert.deepEqual(tools?.map(t=>t.function.name).sort(),expected);
  }
  async function decide(name,blocked=false){
    await page.getByRole('button',{name,exact:true}).waitFor();const next=page.waitForRequest('**/v1/chat/completions');
    await page.getByRole('button',{name,exact:true}).click();const request=await next;const response=await request.response();assert.equal(response.status(),200);await response.finished();
    const messages=request.postDataJSON().messages;
    if(blocked)assert.match(messages.at(-1).content,/Repeated tool call blocked/);
    const last=messages.at(blocked?-2:-1);assert.equal(last.role,'tool');return last.content;
  }
  const defaults=['web_fetch','web_search'];
  await send('web_search','query','Do not search',defaults);assert.match(await decide('Deny'),/denied/i);assert.equal(searches,0);
  await send('web_search','query','Node',defaults);await page.getByRole('button',{name:'Allow once',exact:true}).click();
  for(let i=0;i<100&&searches===0;i++)await delay(20);assert.equal(searches,1);
  await page.getByRole('button',{name:'Stop',exact:true}).click();
  for(let i=0;i<100&&!searchClosed;i++)await delay(20);assert(searchClosed,'stopping chat must close the upstream search');
  await send('web_search','query','Node',defaults);assert.match(await decide('Allow once'),/Fixture guide/);assert.equal(searches,2);
  await page.getByText('Searched web for "Node"',{exact:true}).first().click();
  await page.locator(`a[href="${fixtureMode?fixturePage:'https://example.invalid/page'}"]`).first().waitFor();
  await send('web_fetch','urls','["http://127.0.0.1/secret"]',defaults);assert.match(await decide('Allow once'),/error|public|private/i);
  if(fixtureMode){
    const excerpt='Reference version 42'.padEnd(2999,'.')+'😀';
    await send('web_fetch','urls',JSON.stringify([fixturePage]),defaults);
    await page.getByRole('button',{name:'Allow once',exact:true}).waitFor();
    assert.equal(pageReads,0,'page fetch must wait for permission');
    await page.reload();
    await page.getByRole('button',{name:'Resume agent'}).click();
    const pageText=await decide('Allow once');
    assert.match(pageText,/^# Fixture Guide\nURL: https:\/\/public\.test\/page\n/);
    assert.equal(pageText,`# Fixture Guide\nURL: ${fixturePage}\n\n${excerpt}`);
    assert.equal(pageReads,1,'permission reload should read the page exactly once');
    assert.equal(searches,2,'page reload must not repeat the search');
  }else if(process.env.ZERO_BROWSER_LIVE_URL){
    const url=process.env.ZERO_BROWSER_LIVE_URL;
    await send('web_fetch','urls',JSON.stringify([url]),defaults);
    await page.getByRole('button',{name:'Allow once',exact:true}).waitFor();
    await page.reload();
    await page.getByRole('button',{name:'Resume agent'}).click();
    const pageText=await decide('Allow once');
    assert.match(pageText,/^# .+\nURL: https?:\/\//);
    assert.doesNotMatch(pageText,/Error fetching URL/);
  }
  await page.close();

  const deepTools=['deep_researcher_check','deep_researcher_start'];
  page=await chat(`${endpoint}?tools=${deepTools.join(',')}`);
  await send('deep_researcher_start','instructions','Research node',deepTools);
  const job=JSON.parse(await decide('Allow once'));assert.equal(job.status,'running');
  await page.reload();
  await send('deep_researcher_check','researchId',job.researchId,deepTools,2);
  assert.match(await decide('Allow once',true),/running/);
  releaseResearch();
  for(let i=0;i<100&&modelCalls<2;i++)await delay(20);assert.equal(modelCalls,2);
  await send('deep_researcher_check','researchId',job.researchId,deepTools);
  assert.match(await decide('Allow once'),/Research complete/);
  if(fixtureMode){assert.equal(pageReads,2);assert.equal(searches,3);assert.equal(modelCalls,2);}
  await page.close();

  page=await chat(`${endpoint}?tools=agent_tools`);
  await send('agent_run','query','Research progress',['agent_run','agent_run_status']);
  await page.getByRole('button',{name:'Allow once',exact:true}).click();
  const progress=page.locator('[data-tool-progress]');await progress.filter({hasText:/Research started/}).waitFor();
  const runId=(await progress.innerText()).match(/agent_run_[\da-f-]+/)?.[0];assert(runId);
  await progress.filter({hasText:/Still working.*Planning/}).waitFor();
  await page.getByRole('button',{name:'Stop',exact:true}).click();await progress.waitFor({state:'detached'});
  await send('agent_run','runId',runId,['agent_run','agent_run_status']);
  const [report]=await Promise.all([decide('Allow once'),progress.filter({hasText:/resumed.*Planning/}).waitFor().finally(()=>releasePlanning())]);
  assert.equal(JSON.parse(report).id,runId);assert.equal(JSON.parse(report).status,'completed');assert.equal(modelCalls,4);
  if(fixtureMode){assert.equal(pageReads,3);assert.equal(searches,4);}
  await page.close();
  console.log(`Browser integration passed: discovery, consent, cancellation, result links, private URL rejection${fixtureMode?', deterministic TLS page fetch':process.env.ZERO_BROWSER_LIVE_URL?', live page fetch':''}, deep research reload and research resume.`);
} finally {
  releasePlanning?.();releaseResearch?.();
  await browser?.close();
  for(const child of [mcp,engine])if(child&&child.exitCode===null&&child.signalCode===null){const exited=once(child,'exit');child.kill('SIGTERM');const timer=setTimeout(()=>child.kill('SIGKILL'),3000);await exited;clearTimeout(timer);}
  provider.closeAllConnections();provider.close();
  if(pages){pages.closeAllConnections();pages.close();}
}
