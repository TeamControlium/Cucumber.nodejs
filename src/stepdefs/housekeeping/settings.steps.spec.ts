import { LogLevels, Logger, Settings } from '@controlium/utils';

// Side-effect-only import — the 'Log Level' test below relies on it already being
// registered with Settings, which happens in @controlium/framework's lifecycle.ts at
// module load. See logging.steps.spec.ts's own identical import for the full reasoning.
import '@controlium/framework';

import { wireSettingsStepDefinitions } from './settings.steps.js';

// eslint-disable-next-line @typescript-eslint/no-explicit-any
type StepHandler = (...args: any[]) => unknown;

/**
 * Captures every pattern + handler registered against a fake `Given`, in registration
 * order, so tests exercise the *real* regex and handler `wireSettingsStepDefinitions`
 * registers — not a hand-copied duplicate of either.
 */
function registerAndCaptureHandlers() {
  const given: { pattern: RegExp; handler: StepHandler }[] = [];
  const cucumber = { Given: vi.fn((pattern: RegExp, handler: StepHandler) => { given.push({ pattern, handler }); }) };
  wireSettingsStepDefinitions(cucumber as never);
  return { given };
}

describe('wireSettingsStepDefinitions', () => {

  it('rejects null', () => {
    // eslint-disable-next-line @typescript-eslint/no-explicit-any
    expect(() => wireSettingsStepDefinitions(null as any)).toThrow(/\[cucumber\] must be the '@cucumber\/cucumber' module object/);
  });

  it('rejects an object missing Given', () => {
    // eslint-disable-next-line @typescript-eslint/no-explicit-any
    expect(() => wireSettingsStepDefinitions({} as any)).toThrow(/\[cucumber\.Given\] must be a function/);
  });

  it('registers exactly 1 pattern', () => {
    const { given } = registerAndCaptureHandlers();
    expect(given).toHaveLength(1);
  });

  describe('"setting [...] is \'...\'" — pattern matching', () => {

    it('captures the setting name and a single-quoted value', () => {
      const { given } = registerAndCaptureHandlers();
      expect("setting [Log Level] is 'Test Debug'".match(given[0].pattern)?.slice(1)).toEqual(['Log Level', 'Test Debug', undefined]);
    });

    it('captures a double-quoted value just as well', () => {
      const { given } = registerAndCaptureHandlers();
      expect('setting [Log Level] is "Test Debug"'.match(given[0].pattern)?.slice(1)).toEqual(['Log Level', undefined, 'Test Debug']);
    });
  });

  describe('wired behaviour', () => {

    afterEach(() => {
      Settings.testClear();
      delete process.env.TEST_LOG_LEVEL;
      Logger.loggingLevel = 'Framework Debug';
    });

    it('throws clearly for a setting name nothing ever registered, rather than silently doing nothing', () => {
      const { given } = registerAndCaptureHandlers();
      expect(() => given[0].handler('Not A Real Setting', 'anything', undefined)).toThrow(/no setting registered under name \[Not A Real Setting\]/);
    });

    it('forces an already-registered, non-Logger setting to the given value for the rest of the scenario', () => {
      Settings.get<string>(LogLevels.TestInformation, 'Settings Step Spec Example', { defaultValue: 'original' }, 'perTest');
      const { given } = registerAndCaptureHandlers();

      given[0].handler('Settings Step Spec Example', 'forced', undefined);

      expect(Settings.get<string>('Settings Step Spec Example').value).toBe('forced');
    });

    it('forces Log Level, and Settings itself pushes the result straight into Logger.loggingLevel', () => {
      const { given } = registerAndCaptureHandlers();

      given[0].handler('Log Level', 'Test Debug', undefined);

      expect(Logger.loggingLevel).toBe(Logger.Levels.TestDebug);
    });

    it('accepts a double-quoted value identically to a single-quoted one', () => {
      const { given } = registerAndCaptureHandlers();

      given[0].handler('Log Level', undefined, 'Warning');

      expect(Logger.loggingLevel).toBe(Logger.Levels.Warning);
    });
  });
});
