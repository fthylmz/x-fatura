<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:cac="urn:oasis:names:specification:ubl:schema:xsd:CommonAggregateComponents-2"
  xmlns:cbc="urn:oasis:names:specification:ubl:schema:xsd:CommonBasicComponents-2"
  exclude-result-prefixes="#all">
  <xsl:template name="summary">
    <div class="document-closing">
      <div class="document-context">
        <xsl:call-template name="invoice-orders"/>
        <xsl:call-template name="invoice-notes"/>
      </div>
      <div class="document-summary">
        <div class="totals-frame">
          <table class="totals-table">
            <caption>TUTAR ÖZETİ</caption>
            <tbody>
              <xsl:variable name="totals" select="cac:LegalMonetaryTotal"/>
              <xsl:variable name="discount" select="$totals/cbc:AllowanceTotalAmount[normalize-space() and number(.) != 0]"/>
              <xsl:apply-templates select="$totals/cbc:LineExtensionAmount" mode="total"/>
              <xsl:if test="$discount or $line-discounts">
                <xsl:apply-templates select="$discount" mode="total"/>
                <xsl:apply-templates select="$totals/cbc:TaxExclusiveAmount" mode="total"/>
              </xsl:if>
              <xsl:apply-templates select="cac:TaxTotal/cac:TaxSubtotal/cbc:TaxAmount" mode="total"/>
              <xsl:if test="count(cac:TaxTotal/cac:TaxSubtotal) != 1">
                <xsl:apply-templates select="cac:TaxTotal/cbc:TaxAmount" mode="total"/>
              </xsl:if>
              <xsl:apply-templates select="$totals/cbc:TaxInclusiveAmount" mode="total"/>
              <xsl:apply-templates select="cac:WithholdingTaxTotal" mode="withholding">
                <xsl:with-param name="summary" select="true()"/>
              </xsl:apply-templates>
              <xsl:apply-templates select="$totals/cbc:PayableAmount" mode="total"/>
            </tbody>
          </table>
        </div>
      </div>
    </div>
  </xsl:template>

  <xsl:template match="*" mode="total">
    <xsl:if test="normalize-space()">
      <tr>
        <xsl:if test="self::cbc:PayableAmount"><xsl:attribute name="class">payable</xsl:attribute></xsl:if>
        <th scope="row">
          <xsl:choose>
            <xsl:when test="self::cbc:LineExtensionAmount">MAL/HİZMET TOPLAMI</xsl:when>
            <xsl:when test="self::cbc:AllowanceTotalAmount">İSKONTO</xsl:when>
            <xsl:when test="self::cbc:TaxExclusiveAmount">ARA TOPLAM</xsl:when>
            <xsl:when test="parent::cac:TaxSubtotal">
              <xsl:call-template name="invoice-tax-name">
                <xsl:with-param name="scheme" select="../cac:TaxCategory/cac:TaxScheme"/>
                <xsl:with-param name="uppercase" select="true()"/>
              </xsl:call-template>
              <xsl:if test="normalize-space(../cbc:Percent)">
                <xsl:text> %</xsl:text>
                <xsl:call-template name="decimal"><xsl:with-param name="value" select="../cbc:Percent"/></xsl:call-template>
              </xsl:if>
              <xsl:text> TUTARI</xsl:text>
            </xsl:when>
            <xsl:when test="parent::cac:TaxTotal">VERGİ TOPLAMI</xsl:when>
            <xsl:when test="self::cbc:TaxInclusiveAmount">VERGİLER DAHİL TUTAR</xsl:when>
            <xsl:when test="self::cbc:PayableAmount">ÖDENECEK TUTAR</xsl:when>
          </xsl:choose>
        </th>
        <td><xsl:call-template name="amount"><xsl:with-param name="node" select="."/></xsl:call-template></td>
      </tr>
    </xsl:if>
  </xsl:template>

  <xsl:template name="invoice-tax-name">
    <xsl:param name="scheme"/>
    <xsl:param name="uppercase" select="false()"/>
    <xsl:choose>
      <xsl:when test="normalize-space($scheme/cbc:TaxTypeCode) = '0015'">KDV</xsl:when>
      <xsl:when test="$uppercase"><xsl:value-of select="translate($scheme/cbc:Name, $display-lower, $display-upper)"/></xsl:when>
      <xsl:otherwise><xsl:value-of select="$scheme/cbc:Name"/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template match="cac:WithholdingTaxTotal" mode="withholding">
    <xsl:param name="summary" select="false()"/>
    <xsl:variable name="total" select="cbc:TaxAmount[normalize-space()]"/>
    <xsl:variable name="subtotals" select="cac:TaxSubtotal/cbc:TaxAmount[normalize-space()]"/>
    <xsl:for-each select="if (($summary and $total) or not($subtotals)) then $total else $subtotals">
      <xsl:variable name="rate" select="(../self::cac:TaxSubtotal/cbc:Percent | ../self::cac:WithholdingTaxTotal[count(cac:TaxSubtotal) = 1]/cac:TaxSubtotal/cbc:Percent)[normalize-space()]"/>
      <xsl:variable name="amount"><xsl:call-template name="amount"><xsl:with-param name="node" select="."/></xsl:call-template></xsl:variable>
      <xsl:choose>
        <xsl:when test="$summary">
          <tr>
            <th scope="row">
              <xsl:text>KDV TEVKİFAT</xsl:text>
              <xsl:if test="$rate">
                <xsl:text> (%</xsl:text>
                <xsl:call-template name="decimal"><xsl:with-param name="value" select="$rate"/></xsl:call-template>
                <xsl:text>)</xsl:text>
              </xsl:if>
            </th>
            <td><xsl:value-of select="$amount"/></td>
          </tr>
        </xsl:when>
        <xsl:otherwise>
          <p><xsl:value-of select="$amount"/></p>
          <p class="cell-detail">TEVKİFAT<xsl:if test="$rate"><xsl:text> (%</xsl:text><xsl:call-template name="decimal"><xsl:with-param name="value" select="$rate"/></xsl:call-template><xsl:text>)</xsl:text></xsl:if></p>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:for-each>
  </xsl:template>

  <xsl:template name="invoice-orders">
    <xsl:variable name="orders" select="cac:OrderReference[normalize-space(cbc:ID) or normalize-space(cbc:IssueDate)]"/>
    <xsl:if test="$orders">
      <section class="document-orders">
        <h2 class="eyebrow">SİPARİŞ BİLGİLERİ</h2>
        <xsl:for-each select="$orders">
          <p class="note order-reference">
            <xsl:if test="normalize-space(cbc:ID)">
              <span class="field-label">SİPARİŞ NO: </span>
              <xsl:value-of select="cbc:ID"/>
            </xsl:if>
            <xsl:if test="normalize-space(cbc:IssueDate)">
              <xsl:if test="normalize-space(cbc:ID)">
                <xsl:text> / </xsl:text>
              </xsl:if>
              <span class="field-label">SİPARİŞ TARİHİ: </span>
              <xsl:call-template name="date">
                <xsl:with-param name="value" select="cbc:IssueDate"/>
              </xsl:call-template>
            </xsl:if>
          </p>
        </xsl:for-each>
      </section>
    </xsl:if>
  </xsl:template>

  <xsl:template name="invoice-notes">
    <xsl:variable name="notes" select="cbc:Note[normalize-space() and not(normalize-space() = ($invoice-notice, $invoice-objection-notice))]"/>
    <xsl:variable name="balance" select="$notes[starts-with(normalize-space(), 'Cari Bakiye Bilgisi:')]"/>
    <xsl:variable name="due" select="cac:PaymentTerms/cbc:PaymentDueDate[normalize-space() and normalize-space() != normalize-space(current()/cbc:IssueDate)]"/>
    <xsl:if test="$notes or $due">
      <section class="document-notes">
        <h2 class="eyebrow">NOTLAR</h2>
        <xsl:for-each select="$notes except $balance">
          <p class="note"><xsl:value-of select="."/></p>
        </xsl:for-each>
        <xsl:for-each select="$balance">
          <p class="note balance-note"><xsl:call-template name="balance-note"/></p>
        </xsl:for-each>
        <xsl:for-each select="$due">
          <p class="note payment-due-date">
            <span class="field-label">SON ÖDEME TARİHİ: </span>
            <xsl:call-template name="date"><xsl:with-param name="value" select="."/></xsl:call-template>
          </p>
        </xsl:for-each>
      </section>
    </xsl:if>
  </xsl:template>

  <!-- Keep free text intact when the decimal separator is ambiguous. -->
  <xsl:template name="balance-note">
    <xsl:variable name="tail" select="normalize-space(substring-after(., 'Cari Bakiye Bilgisi:'))"/>
    <xsl:variable name="currency" select="substring($tail, string-length($tail) - 2)"/>
    <xsl:variable name="amount" select="normalize-space(substring($tail, 1, string-length($tail) - 3))"/>
    <xsl:variable name="turkish" select="matches($amount, '^[+-]?([0-9]+|[0-9]{1,3}(\.[0-9]{3})+),[0-9]+$')"/>
    <xsl:variable name="plain" select="matches($amount, '^[+-]?[0-9]+(\.[0-9]+)?$') and not(matches($amount, '\.[0-9]{3}$'))"/>
    <xsl:choose>
      <xsl:when test="$currency = ('TRY', 'USD', 'EUR') and ($turkish or $plain)">
        <xsl:text>Cari Bakiye Bilgisi: </xsl:text>
        <xsl:call-template name="number">
          <xsl:with-param name="value" select="if ($turkish) then translate(translate($amount, '.', ''), ',', '.') else $amount"/>
        </xsl:call-template>
        <xsl:text> </xsl:text>
        <xsl:call-template name="currency-label"><xsl:with-param name="code" select="$currency"/></xsl:call-template>
      </xsl:when>
      <xsl:otherwise><xsl:value-of select="."/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>
</xsl:stylesheet>
