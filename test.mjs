import vm from "node:vm";
import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";

const html = readFileSync(new URL("./web/app/index.html", import.meta.url), "utf8");
const patterns = [...html.matchAll(/data-pattern="([^"]+)"/g)].map(m => m[1]);

test("every preset is four non-negative numbers", () => {
  assert.ok(patterns.length >= 4);
  for (const p of patterns) {
    const n = p.split(",").map(Number);
    assert.equal(n.length, 4, p);
    assert.ok(n.every(x => Number.isFinite(x) && x >= 0), p);
  }
});

test("inline script parses", () => {
  const src = [...html.matchAll(/<script>([\s\S]*?)<\/script>/g)].map(m => m[1]).find(s => s.includes("function runPhase"));
  new Function(src);
});


test("changing a running preset keeps one timer and stop cancels it", () => {
  const elements = new Map();
  const element = id => {
    if (!elements.has(id)) elements.set(id, {
      style: {}, textContent: "", addEventListener() {}, setAttribute() {}
    });
    return elements.get(id);
  };
  const timers = new Map();
  let nextId = 0;
  const context = {
    document: {
      getElementById: element, querySelectorAll: () => [],
      querySelector: () => null, addEventListener() {}
    },
    localStorage: { getItem: () => null, setItem() {} },
    setTimeout: (callback, delay) => {
      timers.set(++nextId, { callback, delay });
      return nextId;
    },
    clearTimeout: id => timers.delete(id)
  };
  const src = [...html.matchAll(/<script>([\s\S]*?)<\/script>/g)].map(m => m[1]).find(s => s.includes("function runPhase"));
  vm.runInNewContext(src + `
    start();
    setPreset('5,0,5,0');
    globalThis.stopBreathing = stop;
  `, context);
  assert.equal(timers.size, 1);
  assert.equal([...timers.values()][0].delay, 5000);
  const tick = () => {
    const [id, timer] = [...timers][0];
    timers.delete(id);
    timer.callback();
  };
  tick();
  assert.equal(element('label').textContent, 'Exhale');
  assert.equal(timers.size, 1);
  context.stopBreathing();
  assert.equal(timers.size, 0);
  assert.equal(element('label').textContent, 'Breathe');
});

test("the app says why it asks for Health, for saving and for reading", () => {
  // Apple refuses the upload if either sentence is missing, even though Airwell never reads
  const plist = readFileSync(new URL("./ios/App/Info.plist", import.meta.url), "utf8");
  for (const key of ["NSHealthUpdateUsageDescription", "NSHealthShareUsageDescription"]) assert.match(plist, new RegExp(`<key>${key}</key>\\s*<string>[^<]{20,}`));
});

test("a meditation gives every line its turn, in order", () => {
  const src = [...html.matchAll(/<script>([\s\S]*?)<\/script>/g)].map(m => m[1]).find(s => s.includes("function runPhase"));
  const lineAt = new Function(src.match(/function lineAt\([\s\S]*?\n  }/)[0] + "return lineAt;")();
  const meditations = new Function("return " + src.match(/const MEDITATIONS = ({[\s\S]*?\n  });/)[1])();
  for (const name of [...html.matchAll(/data-med="([^"]+)"/g)].map(m => m[1])) {
    const lines = meditations[name], seen = [];
    for (let left = 120; left > 0; left--) { const l = lineAt(lines, left, 120); if (seen.at(-1) !== l) seen.push(l); }
    assert.deepEqual(seen, lines, name);
  }
});

test('every guided meditation line is translated in every language', () => {
  const strings = JSON.parse(readFileSync('ios/App/Localizable.xcstrings', 'utf8')).strings;
  const swift = readFileSync('ios/App/Meditation.swift', 'utf8');
  const lists = [...swift.matchAll(/name: "([^"]+)", lines: \[([^\]]+)\]/g)];
  assert.equal(lists.length, 4);
  for (const [, name, lines] of lists)
    for (const line of [name, ...[...lines.matchAll(/"([^"]+)"/g)].map((m) => m[1])])
      assert.equal(Object.keys(strings[line]?.localizations ?? {}).length, 11, line);
});
