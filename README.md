# @controlium/cucumberdriver

Wires `@controlium/framework`'s runner-agnostic lifecycle functions
(`beforeSuite`/`afterSuite`/`beforeTest`/`afterTest`) into Cucumber-JS's native hooks, and
binds each test's Cucumber World to `@controlium/utils`'s `Settings` for that test's
duration.

## Usage

```ts
// features/support/hooks.ts
import * as Cucumber from '@cucumber/cucumber';
import { wireCucumberHooks, wireCucumberStepTimeout } from '@controlium/cucumberdriver';

wireCucumberHooks(Cucumber);
wireCucumberStepTimeout(Cucumber);
```

`wireCucumberHooks` calls `beforeSuite`/`beforeTest`/`afterTest`/`afterSuite` from
`BeforeAll`/`Before`/`After`/`AfterAll` respectively, and brackets each test with
`Settings.setTestRunnerParameters`/`clearTestRunnerParameters` so
`testRunnerParameterName`-sourced settings resolve against the World without explicit
threading. Works with Cucumber's default `World` or a suite's own custom class — neither
is required.

`wireCucumberStepTimeout` resolves a default step timeout via `Settings.get` (env var,
then npm package config, then a built-in default) and applies it with
`setDefaultTimeout`. Optional and independent of `wireCucumberHooks` — skip it to
resolve/set a timeout some other way.

A suite's own hooks register before or after either call, in the same support file, same
as any other Cucumber hook registration.

## Building a consuming test suite?

An AI agent (or developer) building a Cucumber-JS test suite against this package
should read [`docs/consumer/AGENTS.md`](./docs/consumer/AGENTS.md) first — it covers
the shipped step library's current capability, step-wording conventions, and folder
layout. Ships with the published package (`node_modules/@controlium/cucumberdriver/
docs/consumer/AGENTS.md`), separate from this README's own quick-reference usage above.

## Development

- `npm test` — unit tests for `wireCucumberHooks`/`wireCucumberStepTimeout` against fake
  Cucumber objects. No real Cucumber-JS process involved.
- `npm run test:e2e` — builds the package, runs a real `cucumber-js` process against a
  trivial feature under `e2e-smoke/`, and asserts (by parsing stdout) that all four
  lifecycle functions and the Settings-context set/clear fire in correct order. Catches a
  regression a fake-object unit test can't: `wireCucumberHooks` relies on Cucumber running
  `After` hooks in *reverse* registration order to bracket the Settings context correctly.
