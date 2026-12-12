# Browser editor

Install the framework-neutral language package, or the Svelte shell plus its
peer dependencies:

```bash
pnpm add @letterpress/language @letterpress/svelte svelte \
  @codemirror/autocomplete @codemirror/commands @codemirror/lang-css \
  @codemirror/lang-html @codemirror/lang-liquid @codemirror/language \
  @codemirror/lint @codemirror/search @codemirror/state @codemirror/view \
  @lezer/highlight
```

`@letterpress/language` combines CodeMirror's HTML, Liquid, and CSS parsers.
MJML tags and attributes come from the generated backend contract. It provides
folding, matching, indentation, closing tags, snippets, typed variable
completion, contract-aware local diagnostics, and deterministic formatting.

The Svelte component owns CodeMirror lifecycle and standard editor behavior:
line numbers, folding, lint markers, matching, indentation, completion, search,
line wrapping, save/format keys, and controlled updates. The host owns layout,
persistence, backend calls, draft state, AI actions, and publication.

## Layout and theme

Keep the same editor mounted when moving the preview or diagnostics panel.
Remounting restores controlled props but loses the selection and undo
history. Check that keyboard focus stays in the editor across layout changes
and that users can still reach diagnostics and retry a failed save.

Letterpress supplies a complete light/dark reference theme. Use it directly,
override its `--letterpress-editor-*` custom properties, or create a paired host
theme with `createLetterpressEditorTheme`. Palette values may reference host CSS
variables, which is the preferred way to inherit a product design system.
Pass the current mode through `colorScheme`; mode changes preserve document
history and selection.

The component creates CodeMirror extensions internally, which keeps linked
local consumers on one runtime identity. Reserve raw `extensions` for advanced
behavior and deduplicate CodeMirror peers when using them.

## Backend diagnostics

Send the source exactly as it was hashed. Each CRLF pair, lone CR or LF
starts a new line. Lines and columns start at 1, columns count UTF-16 code
units, and the end position is exclusive.

Pass the source hash and document version with the diagnostics. Invalidate
both the old hash and diagnostics on every edit, increment the version and
discard responses for older versions. The extension compares the values you
supply. Your application computes the hash and tracks the version.

```svelte
<script lang="ts">
  import type { ServerDiagnostic } from "@letterpress/language"
  import { LetterpressEditor } from "@letterpress/svelte"

  let source = $state("<mjml><mj-body /></mjml>")
  let diagnostics = $state<ServerDiagnostic[]>([])
  let sourceHash = $state("")
  let documentVersion = $state(0)
  const schema = { version: 1 as const, variables: {} }
</script>

<LetterpressEditor
  bind:source
  profile="email/mjml-liquid@1"
  {schema}
  {diagnostics}
  {sourceHash}
  {documentVersion}
  colorScheme="dark"
  onChange={() => {
    documentVersion += 1
    sourceHash = ""
    diagnostics = []
  }}
/>
```

Local diagnostics are deliberately advisory. A product must call the backend
compiler before publishing and persist only the returned immutable artifact.
