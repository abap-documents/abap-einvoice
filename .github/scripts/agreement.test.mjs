import test from 'node:test';
import assert from 'node:assert/strict';
import {meetsBaseline} from './agreement.mjs';

test('require both count and proportion', () => {
  const full = {same:95, of:95};
  assert.equal(meetsBaseline(95, 95, full), true);
  assert.equal(meetsBaseline(95, 110, full), false);
  assert.equal(meetsBaseline(109, 110, full), false);
  assert.equal(meetsBaseline(110, 110, full), true);
  assert.equal(meetsBaseline(94, 94, full), false);
  assert.equal(meetsBaseline(190, 200, {same:95, of:100}), true);
  assert.throws(() => meetsBaseline(0, 0, full));
  assert.throws(() => meetsBaseline(95, 95, {same:95}));
});
