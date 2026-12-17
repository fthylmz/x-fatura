<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:cac="urn:oasis:names:specification:ubl:schema:xsd:CommonAggregateComponents-2"
  xmlns:cbc="urn:oasis:names:specification:ubl:schema:xsd:CommonBasicComponents-2"
  exclude-result-prefixes="#all">
  <xsl:template name="footer">
    <xsl:variable name="payments" select="cac:PaymentMeans[normalize-space(cbc:PaymentChannelCode)
      or cac:PayeeFinancialAccount/(cbc:ID | cbc:CurrencyCode)[normalize-space()]]"/>
    <xsl:variable name="notice" select="'İrsaliye yerine geçer.'"/>
    <xsl:variable name="show-notice" select="not($despatch-references or cbc:Note[normalize-space() = ($notice, 'İrsaliye yerine geçer')])"/>
    <xsl:if test="$payments or $show-notice">
      <footer class="document-footer">
        <xsl:if test="$payments">
          <section class="bank-accounts" aria-label="Banka bilgileri">
            <xsl:for-each select="$payments">
              <p class="bank-line">
                <span class="bank-label">BANKA BİLGİLERİ: </span>
                <xsl:value-of select="(cbc:PaymentChannelCode, cac:PayeeFinancialAccount/cbc:CurrencyCode,
                  cac:PayeeFinancialAccount/cbc:ID)[normalize-space()]" separator=" / "/>
              </p>
            </xsl:for-each>
          </section>
        </xsl:if>
        <xsl:if test="$show-notice">
          <p class="document-legal"><strong><xsl:value-of select="$notice"/></strong></p>
        </xsl:if>
      </footer>
    </xsl:if>
  </xsl:template>
</xsl:stylesheet>
