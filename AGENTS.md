# AGENTS.md

This repository covers e-Fatura only.

## Working principles

- Review the current branch, working tree and relevant pull requests before editing.
- Resolve requirements against the current repository and supplied task context. Do not
  treat older examples, design proofs or superseded instructions as the current baseline.
- Understand the existing implementation and preserve ongoing work.
- Keep changes focused. Prefer simple, explicit code and reuse existing conventions.
- Clarify ambiguous requirements. Discuss architecture and major visual changes first.
- Treat discussion, preview, implementation, commit, push, pull request and merge as
  distinct scopes of authorization. Proceed within a clearly authorized batch; do not
  infer permission for additional actions.
- Preserve approved behavior and presentation outside the requested change. Compare
  affected and neighboring content against the relevant accepted baseline.

## Publication and data handling

- Verify the destination visibility and intended audience before publishing.
- Review the proposed diff, commit message and pull request text for sensitive material.
- Do not publish private correspondence, decision records, credentials, confidential
  business information or authentic customer documents in a public repository.
- Use synthetic or explicitly approved, appropriately sanitized test data.

## Architecture

- Edit templates and data mappings in `src/xslt/` and presentation in `src/styles/`.
- Keep build and rendering utilities in `tools/`.
- Keep test documents in `fixtures/` and automated tests in `test/`.
- Regenerate files in `dist/` and `output/` instead of editing them.

## Data and presentation

- Follow current GİB specifications and code lists. Use namespace-qualified XPath.
- Preserve XML values, precision and currencies. Distinguish missing values from zero.
- Never recalculate financial amounts or invent values. Report inconsistencies separately.
- Escape XML values as text. Never modify signed originals; use identified test copies.
- Do not delete or alter source mappings, conditional content or unrelated design
  elements to satisfy a presentation-only change.
- Use English for code and Turkish for document labels.
- Keep output self-contained and readable offline. Preserve all content across A4 page breaks.

## Verification

- Update tests when behaviour changes.
- For an authorized batch of completed code changes, run `npm run check`,
  `npm run build` and `npm test` in order. Preserve required CI checks.
- During discussion or isolated previews, run only the requested or explicitly
  applicable checks. Do not repeat unchanged checks without a reason.
- Verify QR decoding and expected payload, A4 printing and GİB Viewer compatibility
  separately. Do not treat a render as regulatory, signature or viewer validation.
- Report the exact revision, checks actually performed, failures and unverified items.

## Handoff

- Record significant public-safe technical decisions and their rationale in the pull
  request when authorized. Verify the destination after publication.
- For unfinished work, leave the branch and commit, completed changes, test results,
  pending decisions and next step in the relevant pull request or issue when authorized.
