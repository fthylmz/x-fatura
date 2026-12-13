import { execFileSync } from "node:child_process";
import {
  existsSync,
  mkdirSync,
  mkdtempSync,
  readFileSync,
  renameSync,
  rmSync,
  writeFileSync,
} from "node:fs";
import { resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { parseArgs } from "node:util";
import SaxonJS from "saxon-js";

process.chdir(resolve(import.meta.dirname, ".."));

const { values } = parseArgs({
  options: { minify: { type: "boolean", default: false } },
});

function compile(file, output) {
  const compiler = fileURLToPath(import.meta.resolve("xslt3"));
  const args = [compiler, `-xsl:${file}`, "-nogo"];
  if (output) args.push(`-export:${output}`);
  execFileSync(process.execPath, args, { stdio: "inherit" });
}

const images = {
  gib: readFileSync("src/assets/gib.jpg", "base64"),
  logo: existsSync("local/logo.png")
    ? readFileSync("local/logo.png", "base64")
    : "",
};

mkdirSync("dist", { recursive: true });
const stage = mkdtempSync("dist/.build-");
try {
  const bundler = resolve(stage, "bundle.sef.json");
  const invoice = resolve(stage, "invoice.xslt");
  compile("tools/bundle.xslt", bundler);

  const { principalResult } = await SaxonJS.transform(
    {
      stylesheetFileName: bundler,
      sourceFileName: resolve("src/xslt/invoice.xslt"),
      stylesheetParams: { images, minify: values.minify },
      destination: "serialized",
    },
    "async",
  );

  // Keep meaningful line breaks (including the QR license) as XML character references.
  const stylesheet = values.minify
    ? principalResult.replaceAll("\n", "&#10;")
    : principalResult;
  writeFileSync(invoice, stylesheet);
  compile(invoice);
  renameSync(invoice, "dist/invoice.xslt");
  console.log("Built dist/invoice.xslt");
} finally {
  rmSync(stage, { recursive: true, force: true });
}
