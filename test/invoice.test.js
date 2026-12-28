import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { mkdtempDisposableSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { test } from "node:test";

test("renders the multipage invoice and its QR fields", () => {
  using dir = mkdtempDisposableSync(join(tmpdir(), "x-fatura-"));
  const output = join(dir.path, "invoice.html");
  execFileSync(process.execPath, [
    "tools/render.js",
    "fixtures/invoice-multipage.xml",
    "--out",
    output,
  ]);

  const html = readFileSync(output, "utf8");
  const css = html.match(/<style\b[^>]*>(.*?)<\/style>/s)?.[1];
  assert.match(css, /body\s*\{[^}]*\scolor:\s*#202d35\b/i);
  assert.match(css, /\.document-header\s*\{[^}]*border-bottom:[^;]*#c52437\b/i);

  const text = html.replace(/<[^>]+>/g, " ").replace(/\s+/g, " ");
  const no = "TST2026000000003";
  const ettn = "a7ae8852-e38c-48ca-baae-4e6e032b9f30";
  for (const expected of [
    `FATURA NO ${no}`,
    `ETTN: ${ettn}`,
    "KDV %1 TUTARI 58,55 ₺",
    "KDV %10 TUTARI 1.798,10 ₺",
    "KDV %20 TUTARI 45.630,68 ₺",
    "ÖDENECEK TUTAR 299.476,73 ₺",
  ]) {
    assert.ok(text.includes(expected), `Missing invoice text: ${expected}`);
  }

  const lineIds = Array.from(
    html.matchAll(/<tr\b[^>]*>\s*<td\b[^>]*>\s*(\d+)\s*<\/td>/g),
    ([, id]) => Number(id),
  );
  assert.deepEqual(
    lineIds,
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
