'use strict'

module.exports = async (event, context) => {
  const input = typeof event.body === 'string' ? event.body : event.body?.name
  const name = typeof input === 'string' && input.trim() ? input.trim() : 'World'
  return context.headers({ 'Content-Type': 'application/json' }).status(200).succeed({
    status: 'success',
    message: `안녕하세요, ${name}님!`
  })
}
