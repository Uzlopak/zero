import test from 'node:test';
import assert from 'node:assert/strict';
import { extract, fetchPages, readPage } from './pages.ts';

const url = 'https://docs.test/guide';

test('decode document bytes using BOM, response charset, HTML declarations and UTF-8 fallback', async (t) => {
  const cases: [string, Buffer][] = [
    ['text/plain; charset="ISO-8859-1"', Buffer.from('Café München', 'latin1')],
    ['text/markdown; charset=UTF-16LE', Buffer.from('Café München', 'utf16le')],
    ['text/html', Buffer.from('<meta charset=windows-1252><p>Café München</p>', 'latin1')],
    ['text/html;charset=windows-1252', Buffer.from('<meta charset=utf-8><p>Café München</p>', 'latin1')],
    ['text/html;charset=windows-1252', Buffer.from('\uFEFF<p>Café München</p>')],
    ['text/html', Buffer.from('<p>Café München</p>')]
  ];
  let response: Response;
  t.mock.method(globalThis, 'fetch', async () => response);
  for (const [type, bytes] of cases) {
    response = new Response(new Uint8Array(bytes), { headers: { 'content-type': type } });
    assert.equal((await readPage(url, t.signal)).text, 'Café München', type);
  }
});

test('preserve section anchors in Markdown while fetching each subpage once', () => {
  const page = extract({
    url,
    type: 'text/html',
    body: '<p><a href="#start">Start</a> <a href="/api#a">A</a> <a href="/api#b">B</a></p>'
  });
  assert.match(page.text, /guide#start/);
  assert.match(page.text, /api#a/);
  assert.match(page.text, /api#b/);
  assert.deepEqual(page.links, ['https://docs.test/api']);
});

test('link discovery never joins split addresses into new subpage destinations', () => {
  const html = extract({
    url,
    type: 'text/html',
    body: '<p><a href="/split&#9;path">Invalid</a> <a href="https://do&#10;cs.test/page">Broken host</a> <a href="/good%09path#part">Valid</a></p>'
  });
  const md = extract({
    url,
    type: 'text/markdown',
    body: '[Invalid](/split&#9;path) [Broken host](https://do&#10;cs.test/page) [Valid](/good%09path#part)'
  });
  for (const page of [html, md]) assert.deepEqual(page.links, ['https://docs.test/good%09path']);
  assert.doesNotMatch(html.text, /splitpath|docs\.test\/page/);
  assert.match(html.text, /good%09path#part/);
});

test('resolve relative links against the document base and retain same-origin read limits', () => {
  const page = extract({
    url,
    type: 'text/html',
    body: '<base href="https://other.test/docs/"><p><a href="api">API</a> <a href="https://docs.test/a">A</a></p>'
  });
  assert.match(page.text, /https:\/\/other.test\/docs\/api/);
  assert.deepEqual(page.links, ['https://docs.test/a']);
  const blocked = extract({
    url,
    type: 'text/html',
    body: '<base href="http://localhost/"><p><a href="api">API</a></p>'
  });
  assert.doesNotMatch(blocked.text, /localhost|https?:/);
  assert.deepEqual(blocked.links, []);
});

test('literal pipes and line breaks stay inside their Markdown table cells', () => {
  const page = extract({
    url,
    type: 'text/html',
    body: '<table><tr><th>A</th><th>B</th></tr><tr><td>red | green<br>blue</td><td>ok</td></tr></table>'
  });
  assert.equal(page.text, '| A | B |\n| --- | --- |\n| red \\| green blue | ok |');
});

test('preformatted examples keep whitespace, token spans and language hints', () => {
  const page = extract({
    url,
    type: 'text/html',
    body:
      '<main><pre>  first\n  second</pre>' +
      '<pre class="language-js"><span>const</span> n = 1;<br>  print(n);</pre>' +
      '<pre>\n<code class="language-ts">const n: number = 1;</code>\n</pre></main>'
  });
  assert.match(page.text, /```\n  first\n  second\n```/);
  assert.match(page.text, /```js\nconst n = 1;\n  print\(n\);\n```/);
  assert.match(page.text, /```ts\nconst n: number = 1;\n```/);
});

test('Markdown examples cannot close their surrounding fence', () => {
  const page = extract({
    url,
    type: 'text/html',
    body: '<pre><code class="language-markdown">text\n  ```\n  code\n  ```\nend</code></pre>'
  });
  assert.equal(page.text, '````markdown\ntext\n  ```\n  code\n  ```\nend\n````');
});

test('captions and column groups cannot turn a Markdown table back into raw HTML', () => {
  const page = extract({
    url,
    type: 'text/html',
    body:
      '<table><caption><a href="/legend">Status codes</a></caption><colgroup><col><col></colgroup>' +
      '<tr><th>Code</th><th>Meaning</th></tr><tr><td>200</td><td>OK</td></tr></table>'
  });
  assert.equal(
    page.text,
    '[Status codes](https://docs.test/legend)\n\n| Code | Meaning |\n| --- | --- |\n| 200 | OK |'
  );
});

test('empty and multi-row table headers produce exactly one Markdown divider', () => {
  for (const header of [
    '<thead></thead>',
    '<thead><tr><th>Code</th><th>Meaning</th></tr><tr><th>Number</th><th>Name</th></tr></thead>'
  ]) {
    const page = extract({
      url,
      type: 'text/html',
      body:
        '<table>' +
        header +
        '<tbody><tr><td>200</td><td>OK</td></tr><tr><td>404</td><td>Missing</td></tr></tbody></table>'
    });
    assert.doesNotMatch(page.text, /<table/);
    assert.equal(page.text.match(/\| --- \| --- \|/g)?.length, 1);
    assert.match(page.text, /\| 200 \| OK \|\n\| 404 \| Missing \|/);
    if (header.includes('Number')) assert.match(page.text, /\| Number \| Name \|/);
  }
});

test('hidden sections cannot contribute excerpts or subpage links', () => {
  const page = extract({
    url,
    type: 'text/html',
    body:
      '<main><p><a href="/visible" aria-hidden="false">Visible</a></p>' +
      '<section aria-hidden="TRUE"><a href="/aria">Hidden by ARIA</a></section>' +
      '<section style="content-visibility: hidden"><a href="/content">Hidden content</a></section>' +
      '<section style="visibility: collapse"><a href="/collapse">Collapsed</a></section></main>'
  });
  assert.deepEqual(page.links, ['https://docs.test/visible']);
  assert.equal(page.text, '[Visible](https://docs.test/visible)');
});

test('a hidden document root reports an unreadable page instead of a DOM error', () => {
  for (const body of ['<body hidden>hidden</body>', '<html style="display:none"><body>hidden</body></html>'])
    assert.throws(() => extract({ url, type: 'text/html', body }), /No readable content/);
});

test('inline styles on MathML elements do not discard the entire article', () => {
  const page = extract({
    url,
    type: 'text/html',
    body: '<main><p>Variable <math><mi style="color:red">x</mi><mi style="display:none">hidden</mi></math> is positive.</p></main>'
  });
  assert.match(page.text, /Variable x is positive/);
  assert.doesNotMatch(page.text, /hidden/);
});

test('a clipped code block does not absorb the next fetched page', async (t) => {
  const urls = [url, 'https://docs.test/next'];
  const first = '```ts\nconst x = "😀";\nconst y = 2;\n```';
  const page = await fetchPages(
    { urls, maxCharacters: 24 },
    async (address) => ({
      url: address,
      title: address === url ? 'First' : 'Next',
      text: address === url ? first : 'Second page',
      links: []
    }),
    t.signal
  );
  const clipped = page.text.split('\n\n')[1];
  assert.equal(clipped, '```ts\nconst x = "😀";\n```');
  assert([...clipped].length <= 24);
  assert.match(page.text, /\n```\n\n# Next/);
});

test('Markdown exposes same-origin page links while preserving the original body', () => {
  const body = [
    '[Section](#section) [Read](api#first) [Again](/api#second) [Docs][ref]',
    '![Image](/image.png) [Other](https://other.test/guide) [Bad](https://user@docs.test/auth)',
    '`[Example](/not-a-link)`',
    '~~~md',
    '[Code](/also-not-a-link)',
    '~~~',
    '',
    '[ref]: ./details?q=1'
  ].join('\n');
  const page = extract({ url, type: 'text/markdown', body });
  assert.equal(page.text, body);
  assert.deepEqual(page.links, ['https://docs.test/api', 'https://docs.test/details?q=1']);
  assert.deepEqual(extract({ url, type: 'text/plain', body }).links, []);
});

test('batch fetch shares reads by document and reports failures at each original position', async (t) => {
  const calls: string[] = [];
  const read = async (target: string) => {
    calls.push(target);
    if (target === url) throw new Error('not found');
    return { url: target, title: 'Guide', text: 'Found', links: [] };
  };
  const duplicate = url + '#section';
  const other = url + '?edition=2';
  const batch = await fetchPages({ urls: [duplicate, other, url, other + '#end'] }, read, t.signal);
  const card = '# Guide\nURL: ' + other + '\n\nFound';
  assert.deepEqual(batch, {
    isError: false,
    text: ['Error fetching URL 1: not found', card, 'Error fetching URL 3: not found', card].join('\n\n')
  });
  assert.deepEqual(calls, [url, other]);
  const failed = await fetchPages({ urls: [url, duplicate] }, read, t.signal);
  assert(failed.isError);
  assert.equal(failed.text, 'Error fetching URL 1: not found\n\nError fetching URL 2: not found');
  assert.deepEqual(calls, [url, other, url]);
});

test('subpage discovery skips inline code examples and deleted Markdown links', () => {
  const body = [
    'Example <code>[old](/example)</code>',
    'Removed ~~[obsolete](/obsolete)~~',
    'Visit **[live](/live)**'
  ].join('\n');
  assert.deepEqual(extract({ url, type: 'text/markdown', body }).links, ['https://docs.test/live']);
});

test('HTML examples and deleted links do not consume the subpage discovery budget', () => {
  const examples = ['pre', 'code', 'kbd', 'samp', 'del', 's', 'strike']
    .map((tag) => '<' + tag + '><em><a href="/' + tag + '">Old</a></em></' + tag + '>')
    .join(' ');
  const body = '<main><p>Guide</p>' + examples + '<p>Visit <a href="/live">current docs</a>.</p></main>';
  const page = extract({ url, type: 'text/html', body });
  assert.deepEqual(page.links, ['https://docs.test/live']);
  assert.match(page.text, /current docs/);
});

test('Markdown links resolve character references before URL and origin checks', () => {
  const body = [
    '[First](/details?edition=2&amp;lang=en)',
    '[Again](/details?edition=2&lang=en)',
    '[Elsewhere](&#47;&#47;other.test/page)',
    '[Related][ref]',
    '',
    '[ref]: /next?x=1&#38;y=2'
  ].join('\n');
  assert.deepEqual(extract({ url, type: 'text/markdown', body }).links, [
    'https://docs.test/details?edition=2&lang=en',
    'https://docs.test/next?x=1&y=2'
  ]);
});

test('XML examples in plain text and Markdown cannot switch the document encoding', async (t) => {
  const example = '<?xml version="1.0" encoding="windows-1252"?>\nCafé — 東京';
  let response: Response;
  t.mock.method(globalThis, 'fetch', async () => response);
  for (const type of ['text/plain', 'text/markdown']) {
    response = new Response(example, { headers: { 'content-type': type } });
    assert.equal((await readPage(url, t.signal)).text, example, type);
    response = new Response(new Uint8Array(Buffer.from('\uFEFF' + example, 'utf16le')), {
      headers: { 'content-type': type + '; charset=windows-1252' }
    });
    assert.equal((await readPage(url, t.signal)).text, example, type);
  }
  const xml = '<?xml version="1.0" encoding="windows-1252"?><html><body><p>Café</p></body></html>';
  response = new Response(new Uint8Array(Buffer.from(xml, 'latin1')), {
    headers: { 'content-type': 'application/xhtml+xml' }
  });
  assert.equal((await readPage(url, t.signal)).text, 'Café');
});
