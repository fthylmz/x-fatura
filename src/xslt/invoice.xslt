<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:build="urn:x-fatura:build"
  xmlns:inv="urn:oasis:names:specification:ubl:schema:xsd:Invoice-2"
  xmlns:cac="urn:oasis:names:specification:ubl:schema:xsd:CommonAggregateComponents-2"
  xmlns:cbc="urn:oasis:names:specification:ubl:schema:xsd:CommonBasicComponents-2"
  exclude-result-prefixes="#all">
  <xsl:output method="html" encoding="UTF-8" indent="no"/>
  <xsl:include href="templates/formatting.xslt"/>

  <xsl:variable name="document-css">
    <build:text href="../styles/invoice.css"/>
  </xsl:variable>
  <xsl:variable name="gib-logo-uri">
    <build:image name="gib" type="image/jpeg"/>
  </xsl:variable>
  <xsl:variable name="logo-uri">
    <build:image name="logo" type="image/png"/>
  </xsl:variable>
  <xsl:variable name="qr-browser-library">/*&#10;<build:text href="../vendor/LICENSE"/>&#10;*/&#10;<build:text href="../vendor/qrcode.js"/></xsl:variable>
  <xsl:variable name="units">
    <build:xml href="../data/ubl-tr-codes.xml"/>
  </xsl:variable>

  <!-- Build preview only, until the invoice layout is added. -->
  <xsl:template match="/">
    <html lang="tr">
      <head>
        <title>e-Fatura · Derleme testi</title>
        <style type="text/css"><xsl:value-of select="$document-css"/></style>
      </head>
      <body>
        <main class="document">
          <xsl:if test="string($logo-uri)">
            <img class="brand-logo" src="{$logo-uri}" alt="Firma logosu"/>
          </xsl:if>
          <img class="gib-logo" src="{$gib-logo-uri}" alt="Gelir İdaresi Başkanlığı"/>
          <h1>Derleme testi · Mali değeri yoktur</h1>
          <p><xsl:value-of select="inv:Invoice/cbc:ID"/></p>
          <xsl:for-each select="inv:Invoice/cac:InvoiceLine/cbc:InvoicedQuantity">
            <p>
              <xsl:call-template name="number">
                <xsl:with-param name="value" select="."/>
              </xsl:call-template>
              <xsl:text> </xsl:text>
              <xsl:call-template name="unit-label">
                <xsl:with-param name="code" select="@unitCode"/>
              </xsl:call-template>
            </p>
          </xsl:for-each>
        </main>
        <script type="text/javascript"><xsl:value-of select="$qr-browser-library"/></script>
      </body>
    </html>
  </xsl:template>
</xsl:stylesheet>
