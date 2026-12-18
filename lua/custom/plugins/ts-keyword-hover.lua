-- tsserver returns no hover for language keywords (`const`, `of`, `for`, ...).
-- Map K in JS/TS buffers to LSP hover, falling back to a short keyword doc.
local docs = {
  const = 'Declares a block-scoped, read-only binding. The binding cannot be reassigned (object contents can still mutate).',
  let = 'Declares a block-scoped, reassignable variable.',
  var = 'Declares a function-scoped (or global) variable; hoisted and initialised as undefined.',
  of = 'Used in `for (x of iterable)`: iterates over the values produced by an iterable (arrays, Sets, Maps, strings, generators).',
  ['in'] = 'In `for (k in obj)` iterates enumerable property keys; as an operator (`"a" in obj`) tests property existence.',
  ['for'] = 'Loop statement: `for (init; test; update)`, `for (x of iterable)`, or `for (k in obj)`.',
  ['while'] = 'Loops while the condition is truthy.',
  ['do'] = 'do...while: runs the body once, then repeats while the condition is truthy.',
  ['if'] = 'Conditionally executes a statement.',
  ['else'] = 'Branch executed when the `if` condition is falsy.',
  switch = 'Matches an expression against `case` clauses.',
  case = 'A branch of a `switch` statement.',
  default = 'Default `switch` branch, or the default export of a module.',
  ['break'] = 'Exits the enclosing loop, switch or labelled statement.',
  continue = 'Skips to the next iteration of the enclosing loop.',
  ['return'] = 'Ends function execution and optionally returns a value.',
  ['function'] = 'Declares a function.',
  async = 'Marks a function as asynchronous; it always returns a Promise and may use `await`.',
  await = 'Pauses an async function until a Promise settles, yielding its value.',
  yield = 'Pauses a generator and produces a value.',
  class = 'Declares a class.',
  extends = 'Class inheritance (`class A extends B`) or a generic/conditional-type constraint.',
  implements = 'Declares that a class satisfies an interface.',
  new = 'Creates an instance by calling a constructor.',
  this = 'The current execution context / instance.',
  super = 'Refers to the parent class constructor or its methods.',
  static = 'Declares a member that belongs to the class itself, not instances.',
  import = 'Imports bindings from another module (or `import()` for dynamic import).',
  export = 'Exposes bindings from a module.',
  from = 'Specifies the module in an `import`/`export` statement.',
  as = 'Renames an import/export, or asserts a type (`x as T`).',
  try = 'Starts a block whose exceptions can be handled by `catch`/`finally`.',
  catch = 'Handles exceptions thrown in the `try` block.',
  finally = 'Block that always runs after try/catch.',
  throw = 'Throws an exception.',
  typeof = 'Returns a type-name string at runtime; in type position gives the type of a value.',
  instanceof = 'Tests whether an object has a constructor in its prototype chain.',
  delete = 'Removes a property from an object.',
  void = 'Evaluates an expression and returns undefined.',
  type = 'Declares a type alias.',
  interface = 'Declares an object-shape type that can be extended and merged.',
  enum = 'Declares a set of named constants.',
  keyof = 'Produces a union of the keys of a type.',
  readonly = 'Marks a property as not assignable after initialisation.',
  satisfies = 'Checks an expression matches a type without widening its inferred type.',
  declare = 'Declares ambient types/values that exist elsewhere.',
  namespace = 'Declares a namespace (internal module).',
  abstract = 'Declares a class/member that must be implemented by subclasses.',
  infer = 'Introduces a type variable to capture a type inside a conditional type.',
  ['true'] = 'Boolean literal true.',
  ['false'] = 'Boolean literal false.',
  null = 'Intentional absence of a value.',
  undefined = 'Value of an uninitialised variable or missing property.',
}

local function show_keyword(word)
  local doc = docs[word]
  if not doc then
    return false
  end
  vim.lsp.util.open_floating_preview({ '**' .. word .. '** (keyword)', '', doc }, 'markdown', { border = 'rounded', focus_id = 'ts-keyword-hover' })
  return true
end

local function hover()
  local word = vim.fn.expand '<cword>'
  if docs[word] and vim.lsp.get_clients({ bufnr = 0, method = 'textDocument/hover' })[1] then
    local params = vim.lsp.util.make_position_params(0, 'utf-16')
    vim.lsp.buf_request_all(0, 'textDocument/hover', params, function(results)
      for _, r in pairs(results) do
        if r.result and r.result.contents and vim.trim(vim.inspect(r.result.contents)) ~= '""' then
          return vim.lsp.buf.hover()
        end
      end
      show_keyword(word)
    end)
    return
  end
  if not show_keyword(word) then
    vim.lsp.buf.hover()
  end
end

vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'typescript', 'typescriptreact', 'javascript', 'javascriptreact' },
  callback = function(ev)
    vim.keymap.set('n', 'K', hover, { buffer = ev.buf, desc = 'Hover (with keyword fallback)' })
  end,
})

return {}
