import type { Task, Tool } from './types.ts';

// Targets are ranking labels, never restrictions or hints sent to the agent.
type Row = [id: string, query: string, prompt: string, targets: string, rubric: string, fault?: Tool];
function group(group: string, rows: Row[]): Task[] {
  return rows.map(([id, query, prompt, targets, rubric, fault]) => ({
    id,
    group,
    query,
    prompt,
    targets: targets.split(' '),
    rubric,
    ...(fault && { fault })
  }));
}

export const tasks: Task[] = [
  ...group('documentation', [
    [
      'node-test',
      'Node.js test runner run matching test names',
      'How can I run a single named test with the Node.js test runner?',
      'nodejs.org',
      'Give the exact option, placement and an example matching a nested test.'
    ],
    [
      'sqlite-plan',
      'SQLite EXPLAIN QUERY PLAN SCAN SEARCH',
      'How do I interpret SCAN and SEARCH in SQLite EXPLAIN QUERY PLAN?',
      'sqlite.org',
      'Distinguish visiting rows from using an index and mention a limitation of parsing the output.'
    ],
    [
      'git-bisect',
      'git bisect run exit status skip',
      'How should a Git bisect script signal a good, bad or untestable revision?',
      'git-scm.com',
      'Check all three exit status rules and distinguish a fatal script error.'
    ],
    [
      'mdn-cache',
      'MDN Cache-Control no-cache no-store',
      'Explain the practical difference between no-cache and no-store for a browser cache.',
      'developer.mozilla.org',
      'Cover storage, reuse and validation of a cached response.'
    ],
    [
      'rust-collect',
      'Rust Iterator collect Result Vec errors',
      'How do I collect an iterator of Rust Results into a vector and stop at the first error?',
      'doc.rust-lang.org',
      'Identify the return type and what happens to later iterator items.'
    ],
    [
      'postgres-explain',
      'PostgreSQL EXPLAIN ANALYZE BUFFERS documentation',
      'What does EXPLAIN ANALYZE with BUFFERS tell me about a PostgreSQL query?',
      'postgresql.org',
      'Separate estimates from observations, explain buffer counts and warn about executing writes.'
    ]
  ]),
  ...group('current', [
    [
      'node-lts',
      'Node.js releases current active LTS schedule',
      'Which Node.js release lines are in active LTS today and when do they enter maintenance?',
      'nodejs.org',
      'Check the dated official schedule and distinguish active from maintenance LTS.'
    ],
    [
      'rust-stable',
      'Rust latest stable release announcement blog',
      'Find the most recent stable Rust release, its publication date and one change.',
      'blog.rust-lang.org',
      'Verify the version and date against the release index. Include stable patch releases.'
    ],
    [
      'sqlite-release',
      'SQLite latest release history changelog',
      'Identify the newest SQLite release, its date and a user-visible change.',
      'sqlite.org',
      'Check the first released entry rather than an unreleased development snapshot.'
    ],
    [
      'python-support',
      'Python versions status support end of life schedule',
      'Which supported Python 3 branches currently receive only security fixes?',
      'devguide.python.org',
      'Check branch status and end-of-life dates as of the evaluation date.'
    ],
    [
      'kubernetes-release',
      'Kubernetes latest stable minor releases schedule',
      'Find the newest stable Kubernetes minor release and its planned end of life.',
      'kubernetes.io',
      'Exclude prereleases. Verify the minor version and dated maintenance schedule.'
    ],
    [
      'curl-release',
      'curl latest release changes release date',
      'What is the latest stable curl release, when did it ship and what changed?',
      'curl.se',
      'Verify version, date and at least one change against the official changelog.'
    ]
  ]),
  ...group('comparison', [
    [
      'js-tests',
      'Node test runner Vitest Jest watch mode',
      'Compare watch mode in Node, Vitest and Jest for a local development workflow.',
      'nodejs.org vitest.dev jestjs.io',
      'Cite all three projects and distinguish default watch behavior from explicit flags.'
    ],
    [
      'db-json',
      'SQLite PostgreSQL JSONB storage format indexing',
      'Are SQLite and PostgreSQL JSONB interchangeable? Compare storage and lookup behavior.',
      'sqlite.org postgresql.org',
      'Use both manuals and distinguish binary format compatibility from indexing options.'
    ],
    [
      'formatters',
      'Prettier Black line length default configuration',
      'Compare the default line lengths in Prettier and Black and explain whether they are hard limits.',
      'prettier.io black.readthedocs.io',
      'Verify both defaults and cite exceptions from each project.'
    ],
    [
      'archive-tools',
      'gzip zstd compression level defaults manual',
      'Compare the default compression levels and fast modes of gzip and zstd.',
      'gnu.org github.com/facebook/zstd',
      'Use both manuals and avoid treating numerical levels as comparable speeds.'
    ],
    [
      'web-storage',
      'MDN Web Storage API IndexedDB asynchronous transactions',
      'Compare localStorage and IndexedDB for a large offline web app.',
      'developer.mozilla.org w3.org',
      'Use two independent references. Discuss transactions, value types and blocking behavior.'
    ],
    [
      'test-selection',
      'pytest unittest select tests by name pattern',
      'Compare selecting tests by name in pytest and Python unittest.',
      'docs.pytest.org docs.python.org',
      'Show one command for each and describe how their matching rules differ.'
    ]
  ]),
  ...group('conflict', [
    [
      'python-dicts',
      'Python dict insertion order guaranteed version 3.7',
      'Older posts say Python dictionaries are unordered. When can I rely on insertion order?',
      'docs.python.org',
      'Distinguish language guarantees, implementation behavior, and version boundaries.'
    ],
    [
      'git-branch',
      'Git init default branch main master init.defaultBranch',
      'Does git init always create a branch named main? Reconcile different examples.',
      'git-scm.com',
      'Distinguish local settings, command options, installed version and hosting service defaults.'
    ],
    [
      'http-redirect',
      'HTTP RFC 9110 302 307 POST method redirect',
      'Why do examples disagree on whether a POST remains a POST after a redirect?',
      'rfc-editor.org',
      'Explain the distinction between 302 and 307 using the normative wording.'
    ],
    [
      'semver-zero',
      'Semantic Versioning 0.x backwards compatibility specification',
      'Does every breaking change require a new major version under SemVer, even before 1.0?',
      'semver.org',
      'Distinguish pre-1.0 rules from compatibility guarantees for stable public APIs.'
    ],
    [
      'go-loop',
      'Go 1.22 for loop variable semantics go.mod',
      'Why do two Go examples capture loop variables differently with the same compiler?',
      'go.dev',
      'Identify version selection and the scope of the loop variable change.'
    ],
    [
      'docker-compose',
      'Docker compose version field obsolete compose specification',
      'Is the top-level version field mandatory in a modern Compose file?',
      'docs.docker.com',
      'Contrast the current specification with historical files and explain the warning.'
    ]
  ]),
  ...group('troubleshooting', [
    [
      'node-import',
      'Node.js ESM relative import mandatory file extensions',
      'A relative import works with my bundler but fails in Node ESM. Which path rules should I check?',
      'nodejs.org',
      'Explain extensions and directory imports with a corrected example.'
    ],
    [
      'python-venv',
      'Python venv pip wrong interpreter sys.executable',
      'I installed a package with pip but my Python program cannot import it. How can I check the interpreter?',
      'packaging.python.org',
      'Show how to identify the interpreter and run pip through that same interpreter.'
    ],
    [
      'sqlite-locked',
      'SQLite SQLITE_BUSY SQLITE_LOCKED difference',
      'How should I distinguish SQLITE_BUSY from SQLITE_LOCKED when debugging contention?',
      'sqlite.org',
      'Identify connection boundaries and give a relevant remedy for each.'
    ],
    [
      'cargo-offline',
      'Cargo build offline locked frozen dependency cache',
      'Why can cargo build --offline fail even with a lockfile? How can I prepare a disconnected build?',
      'doc.rust-lang.org',
      'Distinguish dependency resolution from cache availability and describe a preparation step.'
    ],
    [
      'css-grid',
      'MDN CSS grid minimum size minmax overflow long words',
      'A long filename makes my CSS grid wider than its container. Explain two ways to fix it.',
      'developer.mozilla.org',
      'Connect intrinsic minimum sizing to track or item sizing and text wrapping.'
    ],
    [
      'git-ignore',
      'gitignore already tracked file remove index keep local',
      'Why is a file still tracked after I add it to .gitignore? How do I keep my working copy?',
      'git-scm.com',
      'Explain the index and the effect on collaborators of committing the change.'
    ]
  ]),
  ...group('recovery', [
    [
      'retry-tar',
      'GNU tar list archive contents',
      'How can I list a tar archive without extracting it?',
      'gnu.org',
      'Give a listing command and distinguish verbose output from extraction.',
      'web_search'
    ],
    [
      'retry-promises',
      'MDN Promise allSettled rejected status',
      'How can JavaScript gather both fulfilled values and rejected reasons from several promises?',
      'developer.mozilla.org',
      'Explain the result ordering and the two result shapes.',
      'web_fetch'
    ],
    [
      'retry-cmake',
      'CMake build parallel jobs command line',
      'How can I limit parallel jobs in a portable CMake build command?',
      'cmake.org',
      'Give a command and the corresponding environment variable.',
      'web_search'
    ],
    [
      'retry-csv',
      'Python csv newline empty string open documentation',
      'Why do the Python CSV examples open files with an empty newline argument?',
      'docs.python.org',
      'Explain embedded newlines and writing on platforms with different line endings.',
      'web_fetch'
    ],
    [
      'retry-rfc',
      'RFC 8259 JSON object duplicate names interoperability',
      'What should a JSON producer do about duplicate object names, and how might readers respond?',
      'rfc-editor.org',
      'Check normative strength and list two reader behaviors.',
      'web_search'
    ],
    [
      'retry-github',
      'GitHub Actions workflow dispatch default branch manual run',
      'Why might a GitHub Actions workflow lack the Run workflow button?',
      'docs.github.com',
      'Check the event trigger, default branch and permissions.',
      'web_fetch'
    ]
  ])
];
