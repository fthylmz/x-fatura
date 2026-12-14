<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
  <xsl:template name="header">
    <div class="document-header">
      <div class="brand">
        <xsl:if test="string($logo-uri)">
          <div class="header-mark">
            <div class="header-mark-content">
              <img class="brand-logo" src="{$logo-uri}" alt="Firma logosu"/>
            </div>
          </div>
        </xsl:if>
      </div>
      <div class="authority-brand">
        <div class="header-mark">
          <div class="header-mark-content">
            <img class="gib-logo" src="{$gib-logo-uri}" alt="Gelir İdaresi Başkanlığı"/>
          </div>
        </div>
        <h1 class="document-title">E-FATURA</h1>
      </div>
      <div class="header-qr">
        <div class="invoice-qr" id="invoice-qr"></div>
      </div>
    </div>
  </xsl:template>
</xsl:stylesheet>
