import test from 'node:test';
import assert from 'node:assert/strict';
import { inspect } from 'node:util';
import { settings } from './service.ts';

test('reject unusable bearer values at startup without printing them', () => {
  for (const key of ['WEB_TOOLS_TOKEN', 'MODEL_KEY']) {
    for (const value of ['fixture-value\nextra', 'fixture-value ', '\tfixture-value', 'fixture-value😀']) {
      assert.throws(
        () => settings({ MODEL_URL: 'https://model.test/', [key]: value }),
        (error: Error) => {
          assert.match(error.message, new RegExp(key));
          assert.doesNotMatch(inspect(error), /fixture-value/);
          return true;
        }
      );
    }
  }
});

test('URL configuration errors identify the variable and omit its value', () => {
  for (const key of ['MODEL_URL', 'SEARXNG_URL', 'WEB_TOOLS_ORIGIN']) {
    for (const value of ['bad endpoint?key=fixture-value', 'https://user:fixture-value@provider.test/']) {
      assert.throws(
        () => settings({ [key]: value }),
        (error: Error) => {
          assert.doesNotMatch(inspect(error), /fixture-value/);
          assert.match(error.message, new RegExp(key));
          return true;
        }
      );
    }
  }
});
