import { execFileSync } from "node:child_process";
import {
  mkdirSync,
  mkdtempSync,
  readFileSync,
  renameSync,
  rmSync,
  statSync,
  writeFileSync,
} from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import { parseArgs } from "node:util";
import SaxonJS from "saxon-js";

const namespaceContext = {
  inv: "urn:oasis:names:specification:ubl:schema:xsd:Invoice-2",
  cac: "urn:oasis:names:specification:ubl:schema:xsd:CommonAggregateComponents-2",
  cbc: "urn:oasis:names:specification:ubl:schema:xsd:CommonBasicComponents-2",
};

function timestamp(date) {
  const pad = (n) => String(n).padStart(2, "0");
  const day = [
    date.getFullYear(),
    pad(date.getMonth() + 1),
    pad(date.getDate()),
  ];
  const time = [date.getHours(), date.getMinutes(), date.getSeconds()];
  return `${day.join("-")}_${time.map(pad).join("")}`;
}

function defaultOutput(invoice, modified, suffix) {
  const id = SaxonJS.XPath.evaluate("string(/inv:Invoice/cbc:ID)", invoice, {
    namespaceContext,
  }).trim();
  if (!id || /[<>:"/\\|?*\p{Cc}]/u.test(id))
    throw new Error(
      `Missing or invalid invoice number. Specify --out <file.${suffix}>.`,
    );

  return join("output", timestamp(modified), `${id}.${suffix}`);
}

function renderHtml(input, stylesheet, file) {
  const cli = fileURLToPath(import.meta.resolve("xslt3"));
  execFileSync(
    process.execPath,
    [cli, `-s:${input}`, `-xsl:${stylesheet}`, `-o:${file}`],
    { stdio: ["inherit", process.stderr, "inherit"] },
  );
}

function prepareViewerXml(invoice, stylesheet, file) {
  // Some integrators identify the stylesheet only by its attachment filename.
  const attachment = SaxonJS.XPath.evaluate(
    `exactly-one(
      /inv:Invoice/cac:AdditionalDocumentReference/cac:Attachment/cbc:EmbeddedDocumentBinaryObject[
        ../../cbc:DocumentType = 'XSLT' or ends-with(lower-case(@filename), '.xslt')
      ]
    )`,
    invoice,
    { namespaceContext },
  );
  attachment.textContent = readFileSync(stylesheet, "base64");
  writeFileSync(file, SaxonJS.serialize(invoice));
}

function protectSources(output, sources) {
  const target = statSync(output, { bigint: true, throwIfNoEntry: false });
  if (!target) return;
  for (const source of sources) {
    const original = statSync(source, { bigint: true });
    if (target.dev === original.dev && target.ino === original.ino)
      throw new Error(
        "Output must be separate from the invoice and stylesheet.",
      );
  }
}

async function render() {
  const { positionals, values } = parseArgs({
    allowPositionals: true,
    options: {
      viewer: { type: "boolean", default: false },
      xslt: { type: "string" },
      out: { type: "string" },
    },
  });
  if (positionals.length !== 1)
    throw new Error(
      "Usage: npm run render -- <invoice.xml> [--viewer] [--xslt <file.xslt>] [--out <file>]",
    );

  const input = resolve(positionals[0]);
  const stylesheet = resolve(values.xslt ?? "dist/e-fatura.xslt");
  const info = statSync(stylesheet, { throwIfNoEntry: false });
  if (!info?.isFile())
    throw new Error(
      values.xslt
        ? `Stylesheet not found: ${stylesheet}`
        : "Run npm run build first or specify --xslt.",
    );

  const invoice =
    values.viewer || !values.out
      ? await SaxonJS.getResource({
          type: "xml",
          location: pathToFileURL(input).href,
        })
      : null;
  const suffix = values.viewer ? "viewer.xml" : "html";
  const output = values.out ?? defaultOutput(invoice, info.mtime, suffix);
  if (values.viewer ? !/\.xml$/i.test(output) : !/\.html?$/i.test(output))
    throw new Error(
      `--out must name an ${values.viewer ? "XML" : "HTML"} file.`,
    );
  protectSources(output, [input, stylesheet]);

  const dir = dirname(output);
  mkdirSync(dir, { recursive: true });
  const stage = mkdtempSync(join(dir, ".render-"));
  try {
    const file = resolve(stage, `invoice.${suffix}`);
    if (values.viewer) prepareViewerXml(invoice, stylesheet, file);
    else renderHtml(input, stylesheet, file);
    renameSync(file, output);
  } finally {
    rmSync(stage, { recursive: true, force: true });
  }
  console.log(resolve(output));
}

render().catch((error) => {
  console.error(error.message);
  process.exitCode = 1;
});
