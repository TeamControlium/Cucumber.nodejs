import { Logger, Settings } from '@controlium/utils';

// Side-effect-only import — this step relies on 'Log Level' already being registered with
// Settings, which happens in @controlium/framework's lifecycle.ts at module load. In a real
// suite that registration has always already run by the time any step executes, because
// wireCucumberHooks (this package's own index.ts) imports LifecycleHooks from
// @controlium/framework before Cucumber ever calls a step. This spec file tests
// wireLoggingStepDefinitions in isolation from index.ts, so it must trigger that same
// registration itself.
import '@controlium/framework';

import { wireLoggingStepDefinitions } from './logging.steps.js';

// eslint-disable-next-line @typescript-eslint/no-explicit-any
type StepHandler = (...args: any[]) => unknown;

/**
 * Captures every pattern + handler registered against a fake `When`, in registration
 * order, so tests exercise the *real* regex and handler `wireLoggingStepDefinitions`
 * registers — not a hand-copied duplicate of either.
 */
function registerAndCaptureHandlers() {
  const when: { pattern: RegExp; handler: StepHandler }[] = [];
  const cucumber = { When: vi.fn((pattern: RegExp, handler: StepHandler) => { when.push({ pattern, handler }); }) };
  wireLoggingStepDefinitions(cucumber as never);
  return { when };
}

describe('wireLoggingStepDefinitions', () => {

  it('rejects null', () => {
    // eslint-disable-next-line @typescript-eslint/no-explicit-any
    expect(() => wireLoggingStepDefinitions(null as any)).toThrow(/\[cucumber\] must be the '@cucumber\/cucumber' module object/);
  });

  it('rejects an object missing When', () => {
    // eslint-disable-next-line @typescript-eslint/no-explicit-any
    expect(() => wireLoggingStepDefinitions({} as any)).toThrow(/\[cucumber\.When\] must be a function/);
  });

  it('registers exactly 1 pattern', () => {
    const { when } = registerAndCaptureHandlers();
    expect(when).toHaveLength(1);
  });

  describe('wired behaviour', () => {

    afterEach(() => {
      delete process.env.TEST_LOG_LEVEL;
      Settings.clearTestOverride('Log Level');
      Logger.loggingLevel = 'Framework Debug';
    });

    it('"reset to settings" re-resolves from settings, discarding an override set via the generic settings step', () => {
      process.env.TEST_LOG_LEVEL = 'Warning';
      // Simulates what `housekeeping/settings.steps.ts`'s generic `Given setting [Log
      // Level] is '...'` step does — forces a value via Settings.testOverride, which
      // Settings itself immediately pushes into Logger.loggingLevel.
      Settings.testOverride('Log Level', 'Test Debug');
      Settings.get('Log Level');
      expect(Logger.loggingLevel).toBe(Logger.Levels.TestDebug);

      const { when } = registerAndCaptureHandlers();
      when[0].handler();
      expect(Logger.loggingLevel).toBe(Logger.Levels.Warning);
    });
  });
});
