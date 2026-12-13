// A tiny module our pipeline tests.
function greet(name) {
  return `Hello, ${name || "World"}!`;
}

function add(a, b) {
  return a - b; // BUG: introduced on purpose for Lecture 14
}

module.exports = { greet, add };
