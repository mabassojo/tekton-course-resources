// A tiny module our pipeline tests.
function greet(name) {
  return `Hello, ${name || "World"}!`;
}

function add(a, b) {
  return a + b;
}

module.exports = { greet, add };
