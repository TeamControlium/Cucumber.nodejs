import type { Given as CucumberGiven } from '@cucumber/cucumber';
import { Log, LogLevels, Settings } from '@controlium/utils';

/**
 * The slice of `@cucumber/cucumber` `wireSettingsStepDefinitions` needs.
 */
export interface CucumberGivenAPI {
  Given: typeof CucumberGiven;
}

/**
 * Registers the step that forces any already-registered `Settings`-backed setting to a
 * given value for the rest of the scenario — runner-agnostic, AUT-agnostic housekeeping
 * (hence living under `housekeeping/`, not `api/`), generic over every setting
 * `@controlium/utils`/`@controlium/framework` know about (`Log Level`, `Log Max Lines per
 * message`, `Detokeniser Delimiter`, any future one) rather than one step per setting.
 *
 * @param cucumber - The `@cucumber/cucumber` module itself, same convention as
 *   `wireCucumberHooks`.
 */
export function wireSettingsStepDefinitions(cucumber: CucumberGivenAPI): void {
  if (cucumber === null || typeof cucumber !== 'object') {
    throw new Error(
      `wireSettingsStepDefinitions: [cucumber] must be the '@cucumber/cucumber' module object — received ${cucumber === null ? 'null' : typeof cucumber}`
    );
  }

  const givenType = typeof cucumber.Given;
  if (givenType !== 'function') {
    throw new Error(
      `wireSettingsStepDefinitions: [cucumber.Given] must be a function — received ${givenType}. Did you pass the '@cucumber/cucumber' module itself?`
    );
  }

  const { Given } = cucumber;

  /**
   * Forces `[settingName]` (case-insensitive) to resolve to `value` for the rest of this
   * scenario, via {@link Settings.testOverride} — skips that setting's own env-var/
   * npm-config/test-runner-parameter resolution entirely while the override stands, and
   * reverts automatically at the end of the test (`LifecycleHooks.afterTest()` calls
   * `Settings.testClear()`, which removes every active override).
   *
   * Resolves `[settingName]` once before overriding it, specifically to fail clearly on a
   * typo/unknown name — `Settings.testOverride` itself accepts any name unconditionally
   * (by design, for spec/unit tests forcing a value ahead of a registration that doesn't
   * exist yet), so skipping this check would let a mistyped name silently do nothing
   * anywhere, with no error at all.
   *
   * Resolves `[settingName]` again immediately after overriding it — not to use the
   * returned value here, but because `Settings` applies that setting's own `cast` (if
   * registered) and pushes the result into `Logger` itself for the five settings `Logger`
   * owns (`Log Level`, `Log Max Lines per message`, `Log output to console`, `Log panic
   * mode`, `Log abort test if fails` — see `@controlium/utils`'s `Settings`), neither of
   * which happens merely by calling `testOverride`.
   *
   * @example
   * Given setting [Log Level] is 'Test Debug'
   * Given setting [Log Max Lines per message] is '500'
   * Given setting [Log panic mode] is 'Yes'
   */
  Given(/^setting \[([^[\]]*)\] is (?:'(.*)'|"(.*)")$/, function (
    settingName: string,
    valueSingleQuoted: string | undefined,
    valueDoubleQuoted: string | undefined
  ) {
    const value = valueSingleQuoted ?? valueDoubleQuoted as string;
    Log.writeLine(LogLevels.TestInformation, `STEP setting [${settingName}] is '${value}'`);
    Settings.get(settingName);
    Settings.testOverride(settingName, value);
    const { value: resolvedValue } = Settings.get(settingName);
    Log.writeLine(LogLevels.TestInformation, `Setting [${settingName}] forced to <${resolvedValue}>`);
  });
}
