# AGENTS.md — using @controlium/cucumberdriver

> **Scope — read first.**
> For an AI agent (or developer) building a Cucumber-JS test suite that *consumes* the
> published `@controlium/cucumberdriver` package. Not guidance for developing
> `@controlium/cucumberdriver` itself — ignore everything below when working inside this
> driver's own repo. Lives under `docs/consumer/` specifically so it doesn't read as
> blanket repo-wide instruction while hacking on the driver's own source.

> **Status: early draft, subject to change.** Package is young — file captures current
> convention and capability, not a settled contract. Parts marked stubbed or undecided
> below; flag any gap filled from guesswork rather than filling it silently.

## Relationship to `@controlium/framework`'s AGENTS.md

`@controlium/cucumberdriver` sits on top of `@controlium/framework` — wires Cucumber-JS's
native hooks to the framework's runner-agnostic lifecycle functions, ships a reusable
Gherkin step library on top of `API_AUTWrapper`. Doesn't replace
`@controlium/framework`'s own consumer guide. **Read that file first** (same relative
location in the framework package: `docs/consumer/AGENTS.md`) for bringing an AUT
up — bootstrapper/closeHandler/getUrlHandler shape, the capability table of what's
buildable today (API-only — yes; Browser-only/Mixed — not yet), the
`API_AUTWrapper.create`/`prepareApplication` pattern. This file covers only what's
specific to wiring Cucumber-JS and writing feature files against the shipped step
library.

## Dependencies

The target app's test suite needs, as direct dependencies:
- `@controlium/framework`
- `@controlium/cucumberdriver`
- `@cucumber/cucumber`
- `typescript`, `ts-node`, `@types/node`

Published to an internal Verdaccio registry, not the public npm registry — confirm the
consuming project's `.npmrc` scopes `@controlium` to it before running `npm install`; if
there's no `.npmrc` doing that, ask rather than guessing a registry URL.

## What this package provides

- `wireCucumberHooks(Cucumber)` — connects `beforeSuite`/`beforeTest`/`afterTest`/
  `afterSuite` to Cucumber's `BeforeAll`/`Before`/`After`/`AfterAll`, binds each test's
  Cucumber World to `@controlium/utils`'s `Settings` for that test's duration.
- `wireCucumberStepTimeout(Cucumber)` — resolves and applies a default step timeout
  (env var, then npm package config, then a built-in default). Separate call, optional.
- Reusable Gherkin step library, registered either all at once
  (`wireAllStepDefinitions`) or by category (`wireHousekeepingStepDefinitions`,
  `wireApiStepDefinitions`, each category's own finer-grained
  `wireApiLaunchStepDefinitions`/`wireApiHeaderStepDefinitions`/etc.). All-in-one is
  always safe to call for any suite — never statically imports an interaction/mocking
  engine, costs nothing even when unused.
- `;`-terminated-step ↔ DataTable consistency check, applied automatically to every
  step once `wireCucumberHooks` runs (see "Step wording conventions" below) — no call
  needed to enable it.

## Current capability — check before writing a feature file

Step library organised by category. Folder existing doesn't mean a category is
finished — check this table, or the handler file itself, before relying on a pattern:

| Category | Status |
|---|---|
| `housekeeping` (environment variables, log level, settings) | Implemented. |
| `api` → launch (`Given Application [...] is running`) | Implemented — only *starts* an AUT a suite's own `Before` hook already registered via `API_AUTWrapper.prepareApplication`. Does not configure one from scratch. |
| `api` → launch, API-version selection (`This feature-set will use version [...] API`, `[...] feature-set will use version [...] API`) | **Stub.** Registered, throws "registered but not implemented yet" if used. |
| `api` → launch, `Then AUT is running` | **Stub**, same reason — also deliberately ambiguous (API process vs. browser-reachability) until `browser/` exists. |
| `api` → headers, query params, request execution | Implemented. |
| `api` → response validation (status/body, `json` kind) | Implemented. |
| `api` → response validation, DataTable-based body validation, `xml`/`text` kind | **Stub** — only `json` kind wired for DataTable-based body checks today. |
| `api` → header validation (named presence/absence, value compare, bulk compare) | Implemented. |
| `mocking` | **Not implemented** — placeholder folder, no step patterns exist. Don't write a feature step expecting mocking support. |
| `browser` | **Not implemented** — same as `mocking`. Matches `@controlium/framework`'s own "Browser-only not buildable yet" status. |

Hitting a stub? Don't work around it with a duplicate pattern in slightly different
wording — fragments the step vocabulary. Write a suite-local step calling
`API_AUTWrapper`/the AUT directly for that case instead, same as for any capability not
yet grown, and note the gap.

## Step wording conventions

Shipped step patterns (and any added locally) follow one punctuation rule:

- **`'...'` or `"..."` = literal, author-supplied data** — request path, body payload,
  header value, status code. Exact content, no fixed set of valid values. Either quote
  character works; content inside is captured verbatim either way.
- **`[...]` = everything else that varies** — covers two different kinds of thing with
  the same bracket on purpose:
  - **code-word** from a fixed, known set the implementation recognises by name
    (`[json]`, `[replaced|merged]`),
  - **reference** to something defined elsewhere (`[MyApp]` naming an AUT, `[path]`
    naming a JSON-Path, a test-data-file name).

  A reader only needs to recognise "variable slot, not text I own" — not which sub-kind.
- **Optional `[...]` segments disappear entirely when omitted**, never left as empty
  brackets. E.g. body kind defaults to plain text: `body '...'` (no kind) vs.
  `[json] body '...'` (kind given) — never `[] body '...'`, never a literal word like
  `default`.
- **Step ending in `;` means a DataTable follows it** — enforced automatically: write
  the semicolon exactly when a DataTable is attached, never otherwise. Mismatch fails
  fast with a clear message naming the step, not a generic Cucumber arity error.

Worked examples, straight from shipped patterns:

```gherkin
Given request headers for AUT are [replaced] with '{"Authorization": "Bearer abc"}'
Given request headers for [MyApp] are [merged] using test data file [headers/trace.json]
Given request headers for AUT are [replaced] with;
  | Header Key    | Value       |
  | Authorization | Bearer abc  |

When a 'POST' request to AUT path '/users', [json] body '{"name": "Bob"}'
When a 'POST' request to AUT path '/users', [json] body:
  """
  {"name": "Bob"}
  """

Then Response from AUT status is '200', [json] body;
  | JSON-Path   | Compare Types | Expected Value |
  | $.name      | equals         | Bob            |

Then Response from AUT header 'Content-Type' has value [contains] 'json'
```

## Folder layout for a consuming suite

Modeled on this driver's own `scratch-e2e/` worked example, with one deliberate
difference: `scratch-e2e` fabricates a disposable "AUT" (`target-app/`,
`standalone-server/`) because it has no real application to point at. **A real suite
already has a real AUT — don't copy those folders.** `hooks.ts`'s bootstrapper points
at that app's own entrypoint instead (see `@controlium/framework`'s AGENTS.md for how
to write that part).

```
e2e/
├── config/
│   └── cucumber.js       # Cucumber-JS profile(s) — see gotchas below
├── hooks/
│   └── hooks.ts           # wireCucumberHooks + wireCucumberStepTimeout + AUT's own
│                           # prepareApplication/create call
├── steps/
│   └── *.steps.ts         # suite-local steps, if any — plus one file whose only job
│                           # is calling wireAllStepDefinitions (or specific
│                           # per-category functions needed) to link in the shared
│                           # step library. Defines no patterns of its own.
└── features/
    └── <domain>/*.feature # grouped by business domain, not endpoint or page
```

### `hooks/hooks.ts`

```ts
import * as Cucumber from '@cucumber/cucumber';
import { wireCucumberHooks, wireCucumberStepTimeout } from '@controlium/cucumberdriver';
import { API_AUTWrapper } from '@controlium/framework';

wireCucumberHooks(Cucumber);
wireCucumberStepTimeout(Cucumber);

Cucumber.Before(function () {
  // Registers AUT so shared step library's "Given Application [...] is running" can
  // start it later. bootstrapper/closeHandler/getUrlHandler are app-specific — read
  // target app's real entrypoint, don't guess a generic shape. See
  // @controlium/framework's AGENTS.md for worked examples.
  this.api = API_AUTWrapper.prepareApplication('<YourApp>', {
    bootstrapper: (port) => { /* however app actually starts */ },
    closeHandler: (handle) => { /* however app's handle closes */ },
    getUrlHandler: (handle) => { /* however app's handle exposes its URL */ },
  });
});
```

No `After` hook needed to close the AUT — `wireCucumberHooks`'s own `After` already
calls `@controlium/framework`'s `afterTest()`, closing and deregistering every AUT the
test registered.

### `steps/` — wiring the shared library in

```ts
import * as Cucumber from '@cucumber/cucumber';
import { wireAllStepDefinitions } from '@controlium/cucumberdriver';

wireAllStepDefinitions(Cucumber);
```

Call narrower per-category functions instead when not needing everything —
`wireHousekeepingStepDefinitions` plus `wireApiStepDefinitions` covers an API-only
suite without pulling in anything else.

### `config/cucumber.js`

```js
// This module's own `export default` value IS the "default" profile — Cucumber-JS's
// ESM config loader unwraps the module's default export once already. Nesting another
// "default: {...}" key inside it makes the loader look one level too deep, silently
// produces an empty configuration (paths/import both resolve to []), no error.
export default {
  paths: ['e2e/features/**/*.feature'],
  import: ['e2e/hooks/**/*.js', 'e2e/steps/**/*.js'],
  format: ['summary'],
};
```

Two gotchas carried from `@controlium/framework`'s AGENTS.md, confirmed again in this
driver's own `scratch-e2e/config/cucumber.js`:

- **Requesting a single named profile (`-p <name>`) replaces the whole configuration,
  never merges with a base/default profile.** Needing more than one profile (e.g.
  different ports per mode) means splitting shared config and mode-specific config into
  separate named exports, passing every profile needed on the command line:
  `cucumber-js --config e2e/config/cucumber.js -p common -p full`. Start with a single
  profile until an actual need for more arises.
- **`.ts` loading mechanism for hooks/steps is unverified.** This driver's own
  `scratch-e2e/` sidesteps the question entirely by writing hooks/steps in plain `.js`
  against already-built `dist/esm` output. Genuine `.ts` hooks/steps need whatever
  loader mechanism chosen (a `loader` entry, `tsx`, `ts-node/esm`, etc.) verified
  end-to-end before committing to it — a CJS-era `requireModule: ['ts-node/register']`
  setup does not carry over to an ESM package.

## Verify — do not skip

Run the suite for real against the actual AUT:

```
npx cucumber-js --config e2e/config/cucumber.js
```

Confirm scenarios pass against the real, locally-bootstrapped app — not just that
files parse or TypeScript compiles. For proof the framework/driver wiring itself fired
(not just that steps happened to pass), temporarily enable framework-level logging in
`hooks.ts` (`Log.logToConsole = true`, `Log.loggingLevel = LogLevels.FrameworkDebug`
from `@controlium/utils`) and check stdout for lifecycle markers — same technique this
driver's own `e2e-smoke` test uses to prove its wiring against a real Cucumber-JS
process.

## Not yet decided

- **`mocking/` and `browser/` don't exist yet.** Don't build a suite depending on
  either.
- **Feature-file naming** — no cross-package standard. Pick something consistent
  within a given suite.
- **Multi-profile conventions beyond a simple full/debug split** — this driver's own
  `scratch-e2e/` example splits on a logging-level tag; treat that as one possible
  pattern, not a prescribed one.
- **CI/reporting conventions** (report-generation scripts, test-management-tool
  integration) — not standardised here.
- **Editor intellisense** — `@controlium/cucumberdriver` ships a VS Code template
  (`templates/vscode/settings.json` + `extensions.json`, wiring the
  `alexkrechik.cucumberautocomplete` extension) confirmed working against this
  package's own step patterns. Copy both into a suite's `.vscode/` (merge rather than
  overwrite if `.vscode/settings.json` already has content). For any other editor, the
  `@cucumber/language-server` package (LSP, with VS Code/Neovim/Emacs clients) is the
  documented-but-not-independently-verified path — point its `cucumber.glue` setting at
  the same `import` paths used in `cucumber.js`.
