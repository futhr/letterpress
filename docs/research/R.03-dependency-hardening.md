# R.03 - Dependency hardening

Status: adopted with a deferred toolchain migration
Last reviewed: 2026-12-29

## Question

Which dependency updates improve Letterpress without changing its authoring
and delivery boundary or introducing an unsupported development toolchain?

## Evidence

- [Mint's changelog](https://github.com/elixir-mint/mint/blob/main/CHANGELOG.md)
  identifies 1.10.0 as the fix for CVE-2026-82728 and CVE-2026-82729. Letterpress
  receives Mint through development tooling; it is not a delivery dependency.
- [ExDoc's changelog](https://github.com/elixir-lang/ex_doc/blob/main/CHANGELOG.md)
  records documentation fixes in 0.40.4. The locked Dialyxir version also moves
  to 1.4.8; registry metadata confirmed that release, but the upstream changelog
  available during review did not describe its exact changes.
- [Solid's API](https://hexdocs.pm/solid/Solid.html) documents strict parsing,
  custom filters, and custom tags. Custom filters still fall back to standard
  filters, so Letterpress must enforce its own allow-list before rendering.
- [Jason's API](https://hexdocs.pm/jason/Jason.html) documents encoding failures
  and the risks of creating atoms from decoded input. JSON boundaries must
  reject invalid UTF-8 and retain string keys.
- [NimbleOptions](https://hexdocs.pm/nimble_options/NimbleOptions.html) validates
  keyword options against a schema. Letterpress checks the keyword-list shape
  before handing arbitrary public inputs to that validator.
- The installed CodeMirror changelogs for state 6.7.4, view 6.43.11, and search
  6.7.2 include range mapping, browser input, scrolling, and search-dialog fixes.
  Exact package changelogs were used where upstream default branches lagged
  registry releases. The [CodeMirror release log](https://codemirror.net/docs/changelog/)
  provides the upstream history.
- [Vitest's migration guide](https://vitest.dev/guide/migration/) documents the
  Node/Vite requirements and changed mock defaults in version 5. Letterpress's
  pinned Node 24 and Vite 8 toolchain meets those requirements; the compiler,
  language, and Svelte suites passed with Vitest and coverage-v8 5.0.0.
- Svelte checker 4.7.7 still documents TypeScript 7 through an npm alias.
  Its experimental migration requires TypeScript 6 alongside an aliased
  TypeScript 7 installation. See the
  [language-tools releases](https://github.com/sveltejs/language-tools/releases).

## Decision

Adopt the Mint security release, the available Hex tooling updates, compatible
npm updates, Vitest 5, and MJML 5 type declarations. Keep Node declarations on
the development runtime's major version. Regenerate the compiler bundle from
the lockfile and validate the browser packages and exact release artifacts.

Defer TypeScript 7 until the Svelte checker supports the intended toolchain
without an experimental dual-compiler setup. TypeScript 6.0.3 remains locked
and passes the complete typecheck. No delivery runtime dependency is added.

The October refresh adopts ExCheck 0.17.1 and the compatible CodeMirror,
Svelte packaging/checking, Vitest, Vite, and Happy DOM updates. Happy DOM
21.0.4 fixes ESM compiler injection and opaque-origin iframe isolation; see
its [release notes](https://github.com/capricorn86/happy-dom/releases/tag/v21.0.4).

Two additional updates remain deferred. `@types/mjml` 5.4.0 requires
`@types/mjml-core ~5.4`, which the npm registry does not provide; the existing
5.0.0 declarations remain locked. Biome 2.6.2 introduces enabled Markdown and
YAML formatting that rejects GitOps' generated changelog and pnpm's generated
lockfile formatting. Keep Biome 2.5.15 until those ownership boundaries have
a coordinated migration. No dependency patches, overrides, formatter
exclusions, or weaker checks are introduced for these deferrals.

The repository quality gate owns dependency audits, generated contract checks,
and regression coverage. A clean audit reports known advisories at the time
of execution; it does not establish that dependencies have no vulnerabilities.

## December 2026 review

The worker includes parsers that MJML brings in indirectly. The old lockfile
selected domutils 2 and 3 and parse5 7.3.0. The workspace now selects
domutils 4.1.2 and replaces the affected parse5 7 range with 8.1.1. Other
major versions of parse5 stay on their original dependency paths. See the
[domutils advisory](https://github.com/advisories/GHSA-42h4-gpjh-8xhf)
and the [parse5 advisory](https://github.com/advisories/GHSA-wp8c-jm64-5g84).
Cheerio Select and css-select still use `isTag` on their DOM adapter.
[domutils 4](https://github.com/fb55/domutils/releases/tag/v4.0.0) dropped
the re-export. Without it, MJML rejects inline CSS such as `.greeting > div`.
A [pnpm patch](https://pnpm.io/cli/patch) re-exports `isTag` from the installed
domhandler in both the module and its type declarations. Remove it once
the selectors no longer need the old export. The compiler tests exercise
the selector in TypeScript and through the bundled worker.

One optional peer warning remains. MJML core 5.4.1 requires cssnano 7,
while htmlnano 3.3.1 declares an optional peer on cssnano 8. Letterpress
passes `minify: false` to MJML. Revisit this before enabling minification.
The lockfile no longer includes deepmerge. The audit runs without exceptions.

Mint 1.12.2 addresses [the HTTP body advisory](https://github.com/elixir-mint/mint/security/advisories/GHSA-342q-p7p7-qqcm)
in the development toolchain. Delivery still runs on the BEAM without Node.
