import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { mkdtempDisposableSync, readFileSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { test } from "node:test";
import SaxonJS from "saxon-js";

test("renders the multipage invoice and its QR fields", async () => {
  using dir = mkdtempDisposableSync(join(tmpdir(), "x-fatura-"));
  const source = readFileSync("fixtures/invoice-multipage.xml");
  const input = join(dir.path, "invoice.xml");
  const output = join(dir.path, "invoice.html");
  writeFileSync(input, source);
  execFileSync(process.execPath, ["tools/render.js", input, "--out", output]);
  assert.ok(
    readFileSync(input).equals(source),
    "Renderer changed the input XML",
  );

  const html = readFileSync(output, "utf8");
  const css = html.match(/<style\b[^>]*>(.*?)<\/style>/s)?.[1];
  assert.match(css, /body\s*\{[^}]*\scolor:\s*#202d35\b/i);
  assert.match(css, /\.document-header\s*\{[^}]*border-bottom:[^;]*#c52437\b/i);
  const cells = css
    .replace(/\/\*.*?\*\//gs, "")
    .match(/(?:^|})\s*\.document-lines\s+td\s*\{([^}]*)}/i);
  assert.match(
    cells?.[1] ?? "",
    /(?:^|;)\s*border-bottom:\s*1px\s+solid\s+#dce0e2\s*(?:;|$)/i,
    "Missing line-item cell separator declaration",
  );

  // Adapt this fixture's HTML void elements and boolean attribute for SaxonJS.
  const main = html.match(/<main\b.*?<\/main>/s)?.[0];
  assert.ok(main, "Missing invoice body");
  const invoice = await SaxonJS.getResource({
    type: "xml",
    text: main
      .replace(/<(input|col)\b([^>]*)>/g, "<$1$2/>")
      .replace(/ hidden>/g, ' hidden="hidden">'),
  });
  const xml = await SaxonJS.getResource({
    type: "xml",
    text: source.toString(),
  });
  const namespaceContext = {
    inv: "urn:oasis:names:specification:ubl:schema:xsd:Invoice-2",
    cac: "urn:oasis:names:specification:ubl:schema:xsd:CommonAggregateComponents-2",
    cbc: "urn:oasis:names:specification:ubl:schema:xsd:CommonBasicComponents-2",
  };
  function select(node, path) {
    return SaxonJS.XPath.evaluate(path, node, {
      namespaceContext,
      resultForm: "array",
    });
  }
  function section(name, parent) {
    const nodes = select(invoice, `//*[contains-token(@class, '${name}')]`);
    assert.equal(nodes.length, 1, `Expected one ${name}`);
    if (parent) assert.ok(nodes[0].parentNode === parent, `Misplaced ${name}`);
    return nodes[0];
  }

  const closing = section("document-closing");
  const context = section("document-context", closing);
  const summary = section("document-summary", closing);
  assert.ok(
    context !== summary,
    "Notes and totals must have separate containers",
  );
  const notes = section("document-notes", context);
  const totals = section("totals-table", section("totals-frame", summary));
  assert.deepEqual(select(notes, "h2/string()"), ["NOTLAR"]);
  assert.deepEqual(
    select(notes, "p/string()"),
    [
      ...select(xml, "/inv:Invoice/cbc:Note/string()"),
      "SON ÖDEME TARİHİ: 18.01.2027",
    ],
    "Invoice notes or due date differ from source",
  );
  assert.deepEqual(select(totals, "caption/string()"), ["TUTAR ÖZETİ"]);
  assert.deepEqual(select(totals, "tbody/tr[@class='payable']/th/string()"), [
    "ÖDENECEK TUTAR",
  ]);

  const text = html.replace(/<[^>]+>/g, " ").replace(/\s+/g, " ");
  const no = "TST2026000000003";
  const ettn = "a7ae8852-e38c-48ca-baae-4e6e032b9f30";
  assert.ok(text.includes(`FATURA NO ${no}`));
  assert.ok(text.includes(`ETTN: ${ettn}`));
  const rows = select(totals, "tbody/tr/string-join((th, td), ' ')").map(
    (row) => row.replace(/\s+/g, " "),
  );
  for (const expected of [
    "KDV %1 TUTARI 58,55 ₺",
    "KDV %10 TUTARI 1.798,10 ₺",
    "KDV %20 TUTARI 45.630,68 ₺",
    "ÖDENECEK TUTAR 299.476,73 ₺",
  ]) {
    assert.ok(rows.includes(expected), `Missing total: ${expected}`);
  }

  const lines = section("document-lines");
  assert.deepEqual(
    select(lines, "tbody/tr[1]/td/p[@class='line-note'][1]/string()"),
    select(xml, "/inv:Invoice/cac:InvoiceLine[1]/cbc:Note/string()"),
    "First line note differs from source",
  );
  assert.deepEqual(
    select(lines, "tbody/tr/td[1]/number()"),
    Array.from({ length: 36 }, (_, i) => i + 1),
  );

  const qr = html.match(/<div\b[^>]*id="qr-fields"[^>]*>(.*?)<\/div>/s);
  assert.ok(qr, "Missing QR fields");
  const inputs = qr[1].match(/<input\b[^>]*>/g) ?? [];
  const fields = Object.fromEntries(
    inputs.map((input) => [
      input.match(/\bname="([^"]+)"/)?.[1],
      input.match(/\bvalue="([^"]*)"/)?.[1],
    ]),
  );
  assert.equal(inputs.length, Object.keys(fields).length, "Duplicate QR field");
  assert.deepEqual(fields, {
    vkntckn: "1111111111",
    avkntckn: "2222222222",
    senaryo: "TICARIFATURA",
    tip: "SATIS",
    tarih: "2026-12-19",
    no,
    ettn,
    parabirimi: "TRY",
    malhizmettoplam: "274547.70",
    "kdvmatrah(1)": "5855.05",
    "hesaplanankdv(1)": "58.55",
    "kdvmatrah(10)": "17980.95",
    "hesaplanankdv(10)": "1798.10",
    "kdvmatrah(20)": "228153.40",
    "hesaplanankdv(20)": "45630.68",
    vergidahil: "299476.73",
    odenecek: "299476.73",
  });
});
