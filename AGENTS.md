# AGENTS.md

This repository covers e-Fatura only: TEMELFATURA, TICARIFATURA; SATIS, IADE and
TEVKIFAT.

## Philosophy

Simplicity, compliance and precision. In that order, without sacrificing any of them.

- Implement actual requirements. Prefer native language features over custom
  implementations; avoid unnecessary dependencies, configuration and redundant checks.
- Fail explicitly rather than hide broken functionality behind fallbacks.
- Introduce an abstraction only when it eliminates genuine duplication, isolates a
  distinct processing responsibility, or simplifies complexity. Never speculatively.

## Working principles

- Review the current branch, working tree and relevant pull requests before editing.
  Reuse valid context; do not repeat inspections without a reason.
- Resolve requirements against the current repository and supplied task context.
  Do not treat older examples, design proofs or superseded instructions as the
  current baseline. Keep each rule or fact in one authoritative location.
- Understand the existing implementation and preserve ongoing work. Clarify ambiguous
  requirements; discuss architecture and major visual changes first.
- Review and discussion are read-only unless explicitly authorized otherwise. Finish
  reviewing the requested file or subject before implementing the agreed batch.
- Treat preview, implementation, commit, push, pull request and merge as distinct
  scopes of authorization. Proceed within a clearly authorized batch; do not infer
  permission for additional actions or version bumps.
- Preserve approved behavior and presentation outside the requested change. Compare
  affected and neighboring content against the relevant accepted baseline. Do not
  perform unrelated formatting, refactoring, dependency updates or cleanup.
- Remove unused code, styles, modules and documentation within the authorized scope.

## Publication and data handling

- Verify the destination visibility and intended audience before publishing. Review
  the complete diff, commit message, PR text and other artifacts for sensitive material.
- Do not commit company-specific branding, private correspondence, decision records,
  credentials, confidential business information or authentic customer documents to
  the public repository. Use synthetic or explicitly approved, sanitized fixtures.

## Architecture

- Keep build and render separate. Bundle with XSLT 3.0; target XSLT 2.0 in the
  single self-contained distribution stylesheet. Keep build-time responsibilities
  in the build process; use XSLT for presentation. Do not add XML processors.
- Edit templates and data mappings in `src/xslt/` and presentation in `src/styles/`.
  Keep build and rendering utilities in `tools/`, test documents in `fixtures/`
  and tests in `test/`. Regenerate `dist/` and `output/`; do not edit them by hand.
- Prefer native XPath and XSLT: predicates for filtering, `xsl:if` for conditional
  output and `xsl:choose` for alternative presentation paths. Use namespace-qualified UBL
  paths, meaningful local variables and justified templates/functions.

## Data and presentation

- Follow current official GİB specifications and code lists over assumptions. Source
  values from XML; preserve precision, currencies and the distinction between missing
  and zero. Never recalculate financial amounts, invent values or silently repair data.
- Escape XML values as text. Preserve official descriptions and user-entered notes.
  Do not display missing-field warnings on invoices; report diagnostics separately.
- Never modify signed originals; use identified test copies. Do not change source
  mappings or conditional content to satisfy unrelated presentation changes.
- Use English for code and Turkish for document labels. Preserve existing layout,
  separators, conditional elements and independent sections; do not silently substitute
  fonts or assets.
- Keep output self-contained, offline-readable and free of external runtime resources.
  Target A4 print and GİB Viewer compatibility (Saxon-HE 9.5.1.5 and Trident 7.0);
  avoid unsupported CSS and JavaScript. Preserve content across page breaks.

## Verification

- Update tests when behavior changes. For an authorized batch of completed code changes,
  run `npm run check`, `npm run build` and `npm test` in order. Preserve required CI
  checks; run `npm run check` before merging.
- For isolated previews, run only authorized scenarios. Do not repeat unchanged
  checks without a reason. Report unexposed states as unverified.
- Verify local rendering, QR decoding and expected payload, integrator behavior,
  A4 printing and GİB Viewer separately. Render success does not establish official
  regulatory or signature validation.
- Report the exact revision, checks actually performed, failures and unverified items.
  Confirm CI results refer to the relevant commit.

## Git and handoff

- Use lowercase, hyphen-separated `type/short-description` branches. Types:
  `feature`, `bugfix`, `hotfix`, `release`, `docs`, `refactor`, `test`, `chore`, `perf`.
- Agree on changes before committing; keep one logical subject per commit.
  Review locally before opening a PR. Preserve individual commits when merging.
- Record significant public-safe technical decisions and their rationale in the pull
  request when authorized. Verify the destination after publication.
- For unfinished work, record the branch/commit, completed changes, results,
  pending decisions and next step; publish in the PR or issue only when authorized.
