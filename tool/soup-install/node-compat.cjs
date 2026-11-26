// Preloaded into LG's `ares` tools (see soup-install.mjs). They and their
// dependencies were written for older Node, and Node 23 removed these `util`
// helpers, so on Node 23+ they fail with e.g. "isDate is not a function".
// Each one is only added where it's missing.
'use strict';

const util = require('node:util');

const removed = {
  isArray: Array.isArray,
  isBoolean: (v) => typeof v === 'boolean',
  isBuffer: (v) => Buffer.isBuffer(v),
  isDate: (v) => util.types.isDate(v),
  isError: (v) => util.types.isNativeError(v) || v instanceof Error,
  isFunction: (v) => typeof v === 'function',
  isNull: (v) => v === null,
  isNullOrUndefined: (v) => v == null,
  isNumber: (v) => typeof v === 'number',
  isObject: (v) => v !== null && typeof v === 'object',
  isPrimitive: (v) => v === null || (typeof v !== 'object' && typeof v !== 'function'),
  isRegExp: (v) => util.types.isRegExp(v),
  isString: (v) => typeof v === 'string',
  isSymbol: (v) => typeof v === 'symbol',
  isUndefined: (v) => v === undefined,
  log: (...args) => console.log(`${new Date().toISOString()} - ${util.format(...args)}`),
};

for (const [name, fn] of Object.entries(removed)) {
  if (typeof util[name] !== 'function') util[name] = fn;
}
