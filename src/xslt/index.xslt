<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:asset="urn:x-fatura:asset"
  xmlns:inv="urn:oasis:names:specification:ubl:schema:xsd:Invoice-2"
  xmlns:cac="urn:oasis:names:specification:ubl:schema:xsd:CommonAggregateComponents-2"
  xmlns:cbc="urn:oasis:names:specification:ubl:schema:xsd:CommonBasicComponents-2"
  exclude-result-prefixes="#all">
  <xsl:output method="html" version="5.0" include-content-type="no" encoding="UTF-8" indent="no"/>
  <xsl:include href="templates/formatting.xslt"/>
  <xsl:include href="templates/header.xslt"/>
  <xsl:include href="templates/parties.xslt"/>
  <xsl:include href="templates/metadata.xslt"/>
  <xsl:include href="templates/lines.xslt"/>
  <xsl:include href="templates/summary.xslt"/>
  <xsl:include href="templates/footer.xslt"/>

  <xsl:variable name="units" asset:href="src/data/ubl-tr-codes.xml"/>

  <xsl:variable name="despatch-references" select="/inv:Invoice/cac:DespatchDocumentReference[normalize-space(cbc:ID) or normalize-space(cbc:IssueDate)]"/>
  <xsl:variable name="line-discounts" select="/inv:Invoice/cac:InvoiceLine/cac:AllowanceCharge
    [normalize-space(cbc:ChargeIndicator) = ('false', '0')][cbc:Amount[normalize-space() and number(.) != 0]]"/>
  <xsl:variable name="invoice-objection-notice" select="'İşbu faturaya 7 gün içinde itiraz edilmediği takdirde kabul edilmiş sayılır.'"/>
  <xsl:variable name="invoice-notice" select="concat('İrsaliye yerine geçerlidir. ', $invoice-objection-notice)"/>

  <xsl:template match="/">
    <xsl:if test="not(inv:Invoice)">
      <xsl:message terminate="yes">Expected a UBL Invoice document.</xsl:message>
    </xsl:if>
    <xsl:apply-templates select="inv:Invoice"/>
  </xsl:template>

  <xsl:template match="inv:Invoice">
    <html lang="tr">
      <head>
        <meta charset="UTF-8"/>
        <meta name="viewport" content="width=device-width, initial-scale=1"/>
        <title><xsl:value-of select="('e-Fatura', cbc:ID[normalize-space()])" separator=" | "/></title>
        <style asset:href="src/styles/invoice.css"/>
      </head>
      <body>
        <main class="document">
          <xsl:call-template name="header"/>
          <xsl:call-template name="parties"/>
          <xsl:call-template name="metadata"/>
          <xsl:call-template name="lines"/>
          <xsl:call-template name="summary"/>
          <xsl:call-template name="footer"/>
        </main>
        <script asset:href="src/vendor/qrcode.js"/>
      </body>
    </html>
  </xsl:template>
</xsl:stylesheet>
