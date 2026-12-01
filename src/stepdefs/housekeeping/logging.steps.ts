import type { When as CucumberWhen } from '@cucumber/cucumber';
import { Log, Logger, LogLevels, Settings } from '@controlium/utils';

/**
 * The slice of `@cucumber/cucumber` `wireLoggingStepDefinitions` needs.
 */
export interface CucumberWhenAPI {
  When: typeof CucumberWhen;
}

/**
 * Registers the step that discards a mid-scenario logging-level override — runner-
 * agnostic, AUT-agnostic housekeeping, not specific to API-based or Browser-based AUTs
 * (hence living under `housekeeping/`, not `api/`). Setting the level in the first place
 * is the generic `Given setting [...] is '...'` step (`housekeeping/settings.steps.ts`),
 * not this file — that step forces any registered setting, Log Level included, via
 * `Settings.testOverride`; this one is the inverse, specific to logging because
 * `wireCucumberHooks` already resolves it fresh at the start of every scenario (env var →
 * npm config → test runner parameter → default, via `Settings.get('Log Level')`), making
 * "discard the override and go back to that chain" meaningful here in a way a truly
 * generic "clear an override" step wouldn't add much over.
 *
 * @param cucumber - The `@cucumber/cucumber` module itself, same convention as
 *   `wireCucumberHooks`.
 */
export function wireLoggingStepDefinitions(cucumber: CucumberWhenAPI): void {
  if (cucumber === null || typeof cucumber !== 'object') {
    throw new Error(
      `wireLoggingStepDefinitions: [cucumber] must be the '@cucumber/cucumber' module object — received ${cucumber === null ? 'null' : typeof cucumber}`
    );
  }

  const whenType = typeof cucumber.When;
  if (whenType !== 'function') {
    throw new Error(
      `wireLoggingStepDefinitions: [cucumber.When] must be a function — received ${whenType}. Did you pass the '@cucumber/cucumber' module itself?`
    );
  }

  const { When } = cucumber;

  /**
   * Discards a 'Log Level' override — however it was set, including via the generic
   * `Given setting [Log Level] is '...'` step — then re-resolves the level fresh via
   * `Settings.get('Log Level')`, the same env var → npm config → test runner parameter →
   * default chain `wireCucumberHooks` already runs at the start of every scenario.
   * `Settings.clearTestOverride` must run first: an active override always wins over that
   * chain, so simply re-resolving without clearing it first would just return the same
   * overridden value again. `Settings` itself pushes the freshly-resolved value into
   * `Logger.loggingLevel` as part of resolving it — see `@controlium/utils`'s `Settings`.
   *
   * @example
   * When Logging level is reset to settings
   */
  When(/^Logging level is reset to settings$/, function () {
    Log.writeLine(LogLevels.TestInformation, 'STEP Logging level is reset to settings');
    Settings.clearTestOverride('Log Level');
    Settings.get<string>('Log Level');
    Log.writeLine(LogLevels.TestInformation, `Logging level set to '${Logger.loggingLevel}'`);
  });
}
