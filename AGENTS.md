# AGENTS.md

This repository covers e-Fatura only.

## Working principles

- Review the current branch, working tree and relevant pull requests before editing.
- Understand the existing implementation and preserve ongoing work.
- Keep changes focused. Prefer simple, explicit code and reuse existing conventions.
- Clarify ambiguous requirements. Discuss architecture and major visual changes first.

## Architecture

- Edit templates and data mappings in `src/xslt/` and presentation in `src/styles/`.
- Keep build and rendering utilities in `tools/`.
- Keep test documents in `fixtures/` and automated tests in `test/`.
- Regenerate files in `dist/` and `output/` instead of editing them.

## Data and presentation

- Follow current GİB specifications and code lists. Use namespace-qualified XPath.
- Preserve XML values, precision and currencies. Distinguish missing values from zero.
- Never recalculate financial amounts or invent values. Report inconsistencies separately.
- Escape XML values as text. Never modify signed originals.
- Use English for code and Turkish for document labels.
- Keep output self-contained and readable offline. Preserve all content across A4 page breaks.

## Verification

- Update tests when behaviour changes.
- Run `npm run check`, `npm run build` and `npm test` in order.
- Verify QR decoding, A4 printing and GİB Viewer compatibility separately.
- Report failures and identify any checks that remain unverified.

## Handoff

- Record significant decisions and their rationale in the pull request.
- For unfinished work, leave the branch and commit, completed changes, test results,
  pending decisions and next step in the relevant pull request or issue.
