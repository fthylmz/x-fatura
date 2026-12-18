// ES5 for the GİB e-Belge viewer.
(function renderInvoiceQr() {
  var fields = document.querySelectorAll("#qr-fields input");
  var payload = Object.create(null);
  var i, field;
  for (i = 0; i < fields.length; i++) {
    field = fields[i];
    if (field.name in payload)
      throw new Error("Duplicate QR field: ".concat(field.name));
    payload[field.name] = field.value;
  }

  var target = document.getElementById("invoice-qr");
  new QRCode(target, {
    text: JSON.stringify(payload),
    // Render at 4x for print; CSS keeps the header slot at 140px.
    width: 560,
    height: 560,
    correctLevel: QRCode.CorrectLevel.L,
  });
  target.removeAttribute("title");
})();
