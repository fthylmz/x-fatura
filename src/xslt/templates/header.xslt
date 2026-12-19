<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:asset="urn:x-fatura:asset" exclude-result-prefixes="#all">
  <xsl:template name="header">
    <div class="document-header">
      <div class="brand">
        <div class="header-mark">
          <div class="header-mark-content">
            <svg asset:href="local/logo.svg"/>
          </div>
        </div>
      </div>
      <div class="authority-brand">
        <div class="header-mark">
          <div class="header-mark-content">
            <svg asset:href="src/assets/gib.svg"/>
          </div>
        </div>
        <h1>E-FATURA</h1>
      </div>
      <div class="header-qr">
        <div id="invoice-qr"></div>
        <xsl:call-template name="qr-fields"/>
      </div>
    </div>
  </xsl:template>
</xsl:stylesheet>
