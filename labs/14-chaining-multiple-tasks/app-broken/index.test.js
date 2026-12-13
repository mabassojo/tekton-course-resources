const test = require("node:test");
const assert = require("node:assert");
const { greet, add } = require("./index.js");

test("greet says hello to a name", () => {
  assert.strictEqual(greet("Tekton"), "Hello, Tekton!");
});

test("greet defaults to World", () => {
  assert.strictEqual(greet(), "Hello, World!");
});

test("add sums two numbers", () => {
  assert.strictEqual(add(2, 3), 5);
});
