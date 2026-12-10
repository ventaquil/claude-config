---
paths:
  - "**/*.go"
  - "**/*.{py,pyi}"
  - "**/*.rs"
  - "**/*.{ts,tsx,mts,cts,js,jsx,mjs,cjs}"
  - "**/*.{c,cc,cpp,cxx,h,hh,hpp,hxx}"
---
# Code navigation

Symbol questions → LSP. Text + file lookup → Grep/Glob. Language servers (clangd, pyright, gopls, rust-analyzer) resolve templates/generics, overloads, macros, aliases; text search matches spelling — misses some uses, counts unrelated ones. Precedence: for code symbols this file refines working-discipline.md "Grep every referenced file/function/flag/API" — an LSP query satisfies the look-it-up duty; files, flags, text still go to Grep.

## Which tool

| question | LSP operation |
| --- | --- |
| where a symbol is defined | `goToDefinition` |
| every use | `findReferences` |
| who calls a function | `incomingCalls` |
| what a function calls | `outgoingCalls` |
| type, signature, overload that applies | `hover` |
| implementations/overrides of an interface, trait, virtual | `goToImplementation` |
| symbol, file unknown | `workspaceSymbol` |

- Grep/Glob only for text: string literals, comments, config keys, log messages, file names, and files no language server covers (docs, config files, shell scripts). Never answer a symbol question from Grep while a server covers the file — run the operation from the table instead.

## Loading LSP

- Main session: LSP is a deferred tool → `ToolSearch` with `select:LSP` before the session's first symbol question. ToolSearch returns no LSP tool → handle as "no server" below.

## No server / no results

- No server for the file, LSP tool unavailable, or empty result for a symbol Grep does find (typical: missing project setup the server needs, e.g. clangd without compile database; sparse clone; fresh worktree before first build) → state it in the answer, fall back to Grep, mark every Grep result `text-matched`. Never present text matches as resolved references.

## Fresh index

- First use in a fresh tree or new session: server index may still be building; until done, `findReferences`/`incomingCalls` see only opened files. Cross-check first answers with Grep. Grep finds uses LSP missed → state index incomplete, list the extra hits marked `text-matched`.

## Briefs

- Brief for an agent that reads, edits or reviews code: name the LSP query (operation + symbol + file), not a grep pattern. Add the fallback line: no LSP → Grep, results marked `text-matched`.
