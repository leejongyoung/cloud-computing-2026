'use strict'

module.exports = async (event, context) => {
  context.headers({ 'Content-Type': 'application/json' })
  let input
  try {
    input = typeof event.body === 'string' ? JSON.parse(event.body) : event.body
  } catch {
    return context.status(400).succeed({ error: 'Invalid JSON' })
  }

  const { operation, a, b } = input || {}
  if (!Number.isFinite(a) || !Number.isFinite(b)) {
    return context.status(400).succeed({ error: 'a and b must be numbers' })
  }

  let result
  switch (operation) {
    case 'add': result = a + b; break
    case 'multiply': result = a * b; break
    case 'divide':
      if (b === 0) return context.status(400).succeed({ error: 'Division by zero' })
      result = a / b
      break
    default: return context.status(400).succeed({ error: 'Unknown operation' })
  }

  return context.status(200).succeed({ result })
}
