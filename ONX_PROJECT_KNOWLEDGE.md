# ON-X e-Belge — Decision Register
Proposed canonical decision register, 2026-12-28. Covers x-fatura (e-Fatura). Review in the governance draft PR before merging.

## Status and precedence

This is the proposed canonical project knowledge record. The September 27 starter knowledge remains a historical reference, not the current baseline. Keep its historical source/mapping/reference material separately; do not silently apply superseded architecture or design statements. In a future committed version, use the repository commit to identify the exact revision. A Project attachment is a reference snapshot, not a second authority.

- **Approved:** explicit owner decision; scope stated.
- **Implemented:** observed in a named repository revision; does not mean validated.
- **Reported:** evidence reported historically; do not generalize.
- **Open:** unresolved or not yet verified.
- **Superseded:** historical information retained as context only.

Sources: [Stage 1 evidence-linked register](https://chatgpt.com/space/page_c21741de54148191b8da748aced5ff9a), [audited x-fatura revision e65e6d0](https://github.com/fthylmz/x-fatura/commit/e65e6d04b4640f2bca6e44e4349e394ed330d89b). This register is not an official regulatory reference. For this proposal, main was resolved to [1cc632e](https://github.com/fthylmz/x-fatura/commit/1cc632e3ee724caf8d7d98ebee1123e7338cd38b) (merge of PR #14). The audit remains a historical snapshot. Existing source code is not changed by this governance proposal; the decision record does not grant implementation permission.

## D01 — Scope and architecture

**Approved:** ON-X own-use Turkish e-Fatura, not a universal system. Active repo `fthylmz/x-fatura`; e-İrsaliye belongs in a separate repository. The earlier `e-fatura` repo is historical only, unless specifically requested. Use one self-contained stylesheet, not a separate integrator version. Keep data mappings/templates, styles, assets, references and utilities separate; no speculative services or one-use abstractions without a concrete benefit.

**Implemented at audited revision:** Node.js 26+, npm, SaxonJS/xslt3 2.7.0, Biome 2.6.12 (dependency versions are snapshot facts; use package.json/lockfile for present versions). Build-time XSLT 3.0 bundles runtime XSLT 2.0. Entry `src/xslt/index.xslt`; build/render `tools/`; source styles `src/styles/`; tests `test/`; fixtures `fixtures/`; generated standalone stylesheet `dist/e-fatura.xslt`; HTML previews `output/`. `asset:href` denotes build-time resource embedding. Generated files are not edited by hand. HTML5, UTF-8; final output self-contained, readable offline.

**Superseded:** shared invoice/despatch repository, XSLT 1.0/lxml starter proposal, older e-fatura architecture, Python build/lint assumptions, old Prettier/ESLint/Stylelint workflow. Do not use those to guide x-fatura.

Evidence: [repository split](https://chatgpt.com/c/6ab90bae-cc78-83eb-82f6-adbc643b5117?messageId=6d6117b7-756f-47b7-a607-86fa84f0192e), [build decision](https://chatgpt.com/c/6ab90bae-cc78-83eb-82f6-adbc643b5117?messageId=d90ddf2d-00e2-4065-b769-84a9975c4eef), [source entry](https://github.com/fthylmz/x-fatura/blob/e65e6d04b4640f2bca6e44e4349e394ed330d89b/src/xslt/index.xslt), [bundler](https://github.com/fthylmz/x-fatura/blob/e65e6d04b4640f2bca6e44e4349e394ed330d89b/tools/build.xslt), [toolchain](https://github.com/fthylmz/x-fatura/blob/e65e6d04b4640f2bca6e44e4349e394ed330d89b/package.json).

## D02 — Runtime and acceptance

**Reported:** Windows GİB Viewer Eclipse SWT, Saxon-HE 9.5.1.5 for transformations, Trident 7/IE11 standards mode for HTML. Use conservative output CSS and ES5.1; modern build tools are fine. Confirm actual installed version and Windows display scaling (100%) when testing. Browser render, QR equality/decode, integrator, Viewer, official validation, and physical A4 results are separate. Historical samples do not prove new revisions. An embedded WOFF 1 two-weight font probe was reported successful; optimized Montserrat subset still requires Viewer confirmation. Dense return QR is a candidate test, not a confirmed production print failure.

**Open:** actual final font subset, dense return QR, browser/Viewer print and physical A4. Capture target/version, exact stylesheet/source fixture, paper/scale and result. Avoid fixed-height containers and clipping; repeat table headers where supported, preserve long names/IDs/notes/rows, and do not hide legal content. Keep essential output in ordinary block/table flow; do not assume support for grid, flex, CSS variables or modern JS without target evidence. Use actual document data for required content; do not hide it behind optional interaction. Document QR runtime behavior and any remaining JS-disabled QR limitation as a separate acceptance question, not an implied pass.

Evidence: [Viewer baseline](https://chatgpt.com/c/6ab90bae-cc78-83eb-82f6-adbc643b5117?messageId=ce625047-d6d0-53fe-bf35-ddf6cd34ce5c), [user Viewer result](https://chatgpt.com/c/6ab90bae-cc78-83eb-82f6-adbc643b5117?messageId=22fbd449-d3a8-4313-b0dd-c5ca83d08b10), [font probe](https://chatgpt.com/c/6ab90bae-cc78-83eb-82f6-adbc643b5117?messageId=b09cef76-c572-55ff-93cf-06f73e7773fa), [QR PR #8](https://github.com/fthylmz/x-fatura/pull/8).

## D03 — Approved brand and typography

- Industrial Premium: technical document with personality, no decorative X signature; white background, ON-X original artwork and restrained accents.
- Pantone 200 CP: #C52437; RGB 197, 36, 55; CMYK 15.49, 96.12, 74.54, 5.28.
- Pantone 433 CP: #202D35; RGB 32, 45, 53; CMYK 85.60, 65.66, 53.53, 63.14.
- Montserrat 400 Regular and 700 Bold; item names Regular. Studio uses actual Montserrat, not a substitute. Development owns embedded WOFF 1 Base64 and compatibility; no remote fonts.
- Independently control spacing and line height. Do not substitute font or approximate owner-supplied colors.

**Implementation:** the audited revision e65e6d0 used Arial/Helvetica and the old palette. The latest checked main revision 1cc632e incorporates [PR #14](https://github.com/fthylmz/x-fatura/pull/14): the primary text and accent colours are now #202D35 and #C52437 in invoice.css, with corresponding test assertions. Arial/Helvetica remains in the current source; Montserrat and the broader approved Studio layout still need separately authorized implementation and verification. No automatic CSS change or claim of runtime/Viewer validation.

Evidence: [exact brand](https://chatgpt.com/c/6ab90bae-cc78-83eb-82f6-adbc643b5117?messageId=dead6d10-cf91-4a80-828a-2e73c3455758), [weights](https://chatgpt.com/c/6ab90bae-cc78-83eb-82f6-adbc643b5117?messageId=5f16b5a1-0d0a-4957-aee0-ae19667d5c23), [Regular item names](https://chatgpt.com/c/6b26dc30-7384-83eb-8434-a9d82ed51dc7?messageId=8b1c3024-274b-482a-bde2-574e693463df), [main CSS at audit](https://github.com/fthylmz/x-fatura/blob/e65e6d04b4640f2bca6e44e4349e394ed330d89b/src/styles/invoice.css).

## D04 — Approved design decisions, scoped to Studio unless implementation separately authorized

- Header B: larger ON-X, centered GİB emblem, integrated E-FATURA divider, no decorative QR frame. B proof dimensions: ON-X 50 mm, GİB 26 mm, QR 34 mm; retain quiet zone and verify actual scan size. Proof dimensions do not establish runtime validation.
- Line items A: units/percentages stacked with values, available width to description. Retain body separators (prior design 0.37 pt #D7DEE1) and separate final dark closing rule (0.9 pt). Explicit removal of table-header red accent did not remove body separators. Count separators from actual page row counts, not a predetermined pagination.
- Metadata: optically center SENARYO; consistent date/type/currency and labels. Apply current selective casing: headings/table heads, party abbreviations/codes as specified, sentence-case items, lowercase units, natural-case tax office names. Lowercase l ambiguity was a proposal, not final redesign. No email in current design. Do not reapply earlier blanket uppercase policy to the current Studio proof.
- Notes and totals grow independently; preserve one notes section when applicable and separate totals. References, notes, totals and payable in flow; bank/footer bottom aligned only. Rule above payable spans totals only; payable red. One bank, currency after branch, aligned bank/branch; design may abbreviate names. Studio hides due date temporarily; production mapping remains.
- Preserve approved details outside the current preview. Approval of one proof is not production deployment approval. Verify restored T04 separators and actual applicable states separately.

Evidence: [Header B](https://chatgpt.com/c/6b26dc30-7384-83eb-8434-a9d82ed51dc7?messageId=fef50a21-e419-4299-9f6e-144e4f6de052), [Items A](https://chatgpt.com/c/6b26dc30-7384-83eb-8434-a9d82ed51dc7?messageId=cea3034c-ba02-4a9b-a969-15653ec4802f), [divider incident](https://chatgpt.com/c/6b26dc30-7384-83eb-8434-a9d82ed51dc7?messageId=40979498-fcbf-4acb-842f-aa47fe9bc543), [header accent removal](https://chatgpt.com/c/6b26dc30-7384-83eb-8434-a9d82ed51dc7?messageId=a9981c3f-1f9f-4dd5-9ebd-441159aaaef6), [case rules](https://chatgpt.com/c/6b26dc30-7384-83eb-8434-a9d82ed51dc7?messageId=9b59e78a-7968-4488-b8ce-16c4479df62e), [footer flow](https://chatgpt.com/c/6b26dc30-7384-83eb-8434-a9d82ed51dc7?messageId=2c5d4ad3-c16e-4c2f-a4c7-8d0309444f4f), [due-date preview](https://chatgpt.com/c/6b26dc30-7384-83eb-8434-a9d82ed51dc7?messageId=80002035-f077-449b-8f84-51b2e3f08267).

## D05 — Data, business and regulatory boundaries

- Preserve supplied XML, identifiers, monetary values, precision, currencies and signed originals. XML source is authoritative; no recalculation, inference or repairing inconsistent amounts. Separate exact underlying source values from approved formatting (unit price display up to four decimals); missing is not zero. Use namespace-qualified paths, current scoped row context and native XSLT. Natural person: use scoped Person first/family name when PartyName is absent. Keep notes as supplied, escaped text, never executable content. Unknown applicable codes remain explicit with diagnostic rather than invented mappings.
- Keep VERGİ showing KDV/TEVKİFAT where supplied; optional discount column only when present. Preserve separate line/tax totals. Withholding line data and summary tax base must remain scoped to approved presentation; do not rewrite official wording. Proposal of up to three references is not authorization to discard actual XML references.
- Exclude İSTİSNA, Cari Bakiye and automatic “İrsaliye yerine geçer” handling in ON-X scope; no automatic type additions. This is a project scope decision, not a general GİB prohibition. Manual notes remain untouched.
- Actual source mapping and official code lists govern display. Latest observed QR guide identified as v1.2; extract correct fields in XSLT and serialize in JS. Do not infer mapping from draft/missing-invoice-number or idealized integrator examples. QR rendering alone does not prove correct payload.
- Production due-date mapping remains in summary.xslt, suppressed if missing/same-date. Studio's temporary hide does not authorize deleting mapping.
- **Open:** EUR/USD line items with lower summary in TRY at invoice-date TCMB buying rate for ON-X. Real integrator XML and paired render required to determine exact source mapping ([issue #9](https://github.com/fthylmz/x-fatura/issues/9)); do not compute exchange amounts in XSLT or parse free text by assumption.

Evidence: [VERGİ](https://chatgpt.com/c/6ab90bae-cc78-83eb-82f6-adbc643b5117?messageId=5405735c-28d1-4a73-b0ff-3e6d3b5d4e92), [withholding correction](https://chatgpt.com/c/6ab90bae-cc78-83eb-82f6-adbc643b5117?messageId=8a86dfa9-3181-4f52-b7c4-a3156ec89430), [summary tax base](https://chatgpt.com/c/6b26dc30-7384-83eb-8434-a9d82ed51dc7?messageId=8b37bf2f-7689-4e72-9dd0-cb6d665e1776), [excluded scope](https://chatgpt.com/c/6b26dc30-7384-83eb-8434-a9d82ed51dc7?messageId=825b555c-b842-4ee1-9900-23050ab9968b), [manual notes](https://chatgpt.com/c/6b26dc30-7384-83eb-8434-a9d82ed51dc7?messageId=12683ab9-008d-4d82-87a8-fec4c42ca085), [current line mapping](https://github.com/fthylmz/x-fatura/blob/e65e6d04b4640f2bca6e44e4349e394ed330d89b/src/xslt/templates/lines.xslt), [summary mapping](https://github.com/fthylmz/x-fatura/blob/e65e6d04b4640f2bca6e44e4349e394ed330d89b/src/xslt/templates/summary.xslt).

## D06 — Governance and verification expectations

Use Project Instructions for working authority and AGENTS.md for coding/testing. Design Studio owns visuals; Development owns compatibility and implementation; Command Center audits. No extra scenarios for discussion or recall; T04 only means T04 only. Full repository verification is performed at the authorized batch boundary. Retain current release evidence separately by exact revision, fixture, command/target and status. No test claims from a screenshot, filename or prose.

The documented R04 incident had 36 rows split 9/17/10. Earlier accepted internal rules: 8/16/9. Failed proof: 0/0/0. Closing rule remained 1 per page. The 33 missing dividers were unauthorized. Reproduction in the synthetic evaluation is not production validation.

Evidence: [audit F01–F10](https://chatgpt.com/space/page_c21741de54148191b8da748aced5ff9a), [batch approval](https://chatgpt.com/c/6ab90bae-cc78-83eb-82f6-adbc643b5117?messageId=16bab975-15bb-4fb8-8182-c56a7d70308f), [T04 scope](https://chatgpt.com/c/6b26dc30-7384-83eb-8434-a9d82ed51dc7?messageId=a0801c26-fbe5-48b6-a41d-f1df1586cc07).

## Official authorities and unresolved regulatory evidence

Use current official GİB family packages and guidance before making legal claims; version, effective date, retrieval date, source URL and checksum where applicable. Reference indices: [GİB announcements](https://ebelge.gib.gov.tr/anasayfa.html), [e-Fatura mevzuat](https://ebelge.gib.gov.tr/efaturamevzuat.html). The mounted UBL-TR 1.2.1 package is available, but has not been freshly certified as the complete current release by this draft. XSD, business rules, signature, QR comparison, Viewer/print must each have direct evidence; rendering does not establish legal validity. Historical starter reference links and sample descriptions remain archived for research, not current architecture.
