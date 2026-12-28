# AGENTS.md

This repository covers e-Fatura only.

## Working principles

- Review the current branch, working tree and relevant pull requests before editing. Reuse adequate context unless the baseline changes.
- Read the canonical `ONX_PROJECT_KNOWLEDGE.md` before editing. Use latest approved decisions only within their scope; distinguish approved design, implemented behavior, and open validation.
- Understand the existing implementation and preserve ongoing work.
- Keep changes focused. Prefer simple, explicit code and reuse existing conventions.
- Clarify ambiguous requirements. Discuss architecture and major visual changes first. Clear routine authorized work needs no extra confirmation.
- Record the requested delta, affected paths, selected checks and existing behavior to preserve. Discussion or a Studio proof does not authorize implementation or publication; commit, push, PR and merge require explicitly granted scope.
- Compare relevant accepted output against the change. Preserve conditional content, source mappings, adjacent layout and page-specific internal and closing rules. Do not repair unrelated differences without authorization.

## Architecture

- Edit templates and data mappings in `src/xslt/` and presentation in `src/styles/`.
- Keep build and rendering utilities in `tools/`.
- Keep test documents in `fixtures/` and automated tests in `test/`.
- Regenerate files in `dist/` and `output/` instead of editing them.
- Keep mappings, presentation and optional interaction separate; use scoped namespace-qualified XPath, small named templates and explicit parameters. Avoid redundant wrappers, dead code, unused styles and duplicate logic.
- Use the current runtime/bundler and output compatibility baseline defined in the knowledge register. Do not introduce an additional integrator variant or speculative abstraction merely to accommodate a sample.

## Data and presentation

- Follow current GİB specifications and code lists. Use namespace-qualified XPath.
- Preserve XML values, precision and currencies. Distinguish missing values from zero.
- Never recalculate financial amounts or invent values. Report inconsistencies separately.
- Escape XML values as text. Never use raw HTML from notes, disable-output-escaping for data, eval or string-built executable code. Never execute embedded scripts extracted from sample XML during inspection. Never modify signed originals; use clearly identified test copies.
- Use English for code and Turkish for document labels.
- Keep output self-contained and readable offline; do not add CDN, remote fonts, runtime frameworks or unverified network dependencies. Preserve all content across A4 page breaks. Use semantic headings and tables. Do not rely on unsupported modern output layout for essential data.
- A presentation-only change does not authorize deleting production mappings, introducing invoice types or changing unrelated data. Preserve actual font and approved values; do not silently substitute them.

## Verification

- Update tests when behaviour changes.
- For an authorized batch of completed repository changes, run `npm run check`, `npm run build` and `npm test` in order. Do not rerun unchanged checks merely during review or discussion; rerun affected checks after a correction. Preserve required CI checks.
- For an explicitly requested isolated preview, render only the named scenario(s). Do not silently broaden a preview into the repository test suite. If relevant states are absent, report them as unverified.
- Verify QR decoding and payload, A4 printing and GİB Viewer compatibility separately. Record official schema, business-rule and signature validation separately where applicable.
- Report actual task scope, revision/fixture, executed checks, failures and pending evidence. Never substitute a generated file, browser render or screenshot for Viewer, physical print or regulatory evidence.

## Handoff

- Record significant decisions and their rationale in the pull request when authorized to create or update one.
- For unfinished work, leave the branch and commit, completed changes, test results, pending decisions and next step in the relevant pull request or issue when authorized; otherwise provide a handoff without claiming publication.
