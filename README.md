# x-fatura

ON-X e-Fatura templates transform UBL-TR invoice XML into self-contained HTML.

## Quick start

Use Node.js 26 or later and npm. From the repository root, run

```sh
npm ci --ignore-scripts
npm run build
npm run render -- fixtures/invoice-multipage.xml
```

Open the HTML file at the path printed by the last command.

## How it works

The build starts at `src/xslt/index.xslt` and bundles templates and styles
into `dist/e-fatura.xslt`. Rendering and tests use the built stylesheet.
Rebuild after editing templates or styles.

## Commands

| Command                           | Purpose                                     |
| --------------------------------- | ------------------------------------------- |
| `npm run build`                   | Build and compile the standalone stylesheet |
| `npm run render -- <invoice.xml>` | Render an invoice into `output/`            |
| `npm run check`                   | Check formatting and linting                |
| `npm run format`                  | Format source files                         |
| `npm run lint`                    | Run the linter                              |
| `npm test`                        | Check invoice rendering and QR fields       |

## Render options

| Option          | Purpose                                                                |
| --------------- | ---------------------------------------------------------------------- |
| `--out <file>`  | Choose the output path                                                 |
| `--xslt <file>` | Use a custom stylesheet                                                |
| `--viewer`      | Replace the existing XSLT attachment in a test XML copy for GİB Viewer |

Rendering does not validate signatures or regulatory compliance.
