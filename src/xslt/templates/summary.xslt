<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:fmt="urn:x-fatura:formatting"
  xmlns:inv="urn:oasis:names:specification:ubl:schema:xsd:Invoice-2"
  xmlns:cac="urn:oasis:names:specification:ubl:schema:xsd:CommonAggregateComponents-2"
  xmlns:cbc="urn:oasis:names:specification:ubl:schema:xsd:CommonBasicComponents-2"
  exclude-result-prefixes="#all">
  <xsl:template name="summary">
    <div class="document-closing">
      <div class="document-context">
        <xsl:for-each select="cac:OrderReference[normalize-space(cbc:ID)]">
          <section class="document-orders">
            <h2 class="eyebrow">SİPARİŞ BİLGİLERİ</h2>
            <p class="note">
              <span class="field-label">SİPARİŞ NO: </span>
              <xsl:value-of select="cbc:ID"/>
              <xsl:if test="normalize-space(cbc:IssueDate)">
                <xsl:text> / </xsl:text>
                <span class="field-label">SİPARİŞ TARİHİ: </span>
                <xsl:value-of select="format-date(xs:date(cbc:IssueDate), $date-pattern)"/>
              </xsl:if>
            </p>
          </section>
        </xsl:for-each>
        <xsl:variable name="notes" select="cbc:Note[normalize-space()]"/>
        <xsl:variable name="due" select="cac:PaymentTerms/cbc:PaymentDueDate[normalize-space()][xs:date(.) ne xs:date(current()/cbc:IssueDate)]"/>
        <xsl:if test="$notes or $due">
          <section class="document-notes">
            <h2 class="eyebrow">NOTLAR</h2>
            <xsl:for-each select="$notes">
              <p class="note"><xsl:value-of select="."/></p>
            </xsl:for-each>
            <xsl:for-each select="$due">
              <p class="note">
                <span class="field-label">SON ÖDEME TARİHİ: </span>
                <xsl:value-of select="format-date(xs:date(.), $date-pattern)"/>
              </p>
            </xsl:for-each>
          </section>
        </xsl:if>
      </div>
      <div class="document-summary">
        <div class="totals-frame">
          <table class="totals-table">
            <caption>TUTAR ÖZETİ</caption>
            <tbody>
              <xsl:variable name="totals" select="cac:LegalMonetaryTotal"/>
              <xsl:variable name="discount" select="$totals/cbc:AllowanceTotalAmount[normalize-space()][xs:decimal(.) ne 0]"/>
              <xsl:variable name="taxes" select="cac:TaxTotal/cac:TaxSubtotal"/>
              <xsl:for-each select="$totals/cbc:LineExtensionAmount[normalize-space()]">
                <tr>
                  <th scope="row">MAL/HİZMET TOPLAMI</th>
                  <td><xsl:value-of select="fmt:amount(.)"/></td>
                </tr>
              </xsl:for-each>
              <xsl:if test="$discount">
                <tr>
                  <th scope="row">İSKONTO</th>
                  <td><xsl:value-of select="fmt:amount($discount)"/></td>
                </tr>
                <xsl:for-each select="$totals/cbc:TaxExclusiveAmount[normalize-space()]">
                  <tr>
                    <th scope="row">ARA TOPLAM</th>
                    <td><xsl:value-of select="fmt:amount(.)"/></td>
                  </tr>
                </xsl:for-each>
              </xsl:if>
              <xsl:for-each select="$taxes[normalize-space(cbc:TaxAmount)]">
                <tr>
                  <th scope="row">
                    <xsl:value-of select="fmt:uppercase(fmt:tax-name(cac:TaxCategory/cac:TaxScheme))"/>
                    <xsl:if test="normalize-space(cbc:Percent)">
                      <xsl:value-of select="concat(' %', format-number(xs:decimal(cbc:Percent), '0,####'))"/>
                    </xsl:if>
                    <xsl:text> TUTARI</xsl:text>
                  </th>
                  <td><xsl:value-of select="fmt:amount(cbc:TaxAmount)"/></td>
                </tr>
              </xsl:for-each>
              <xsl:if test="count($taxes) ne 1">
                <xsl:for-each select="cac:TaxTotal/cbc:TaxAmount[normalize-space()]">
                  <tr>
                    <th scope="row">VERGİ TOPLAMI</th>
                    <td><xsl:value-of select="fmt:amount(.)"/></td>
                  </tr>
                </xsl:for-each>
              </xsl:if>
              <xsl:for-each select="$totals/cbc:TaxInclusiveAmount[normalize-space()]">
                <tr>
                  <th scope="row">VERGİLER DAHİL TUTAR</th>
                  <td><xsl:value-of select="fmt:amount(.)"/></td>
                </tr>
              </xsl:for-each>
              <xsl:apply-templates select="cac:WithholdingTaxTotal"/>
              <xsl:for-each select="$totals/cbc:PayableAmount[normalize-space()]">
                <tr class="payable">
                  <th scope="row">ÖDENECEK TUTAR</th>
                  <td><xsl:value-of select="fmt:amount(.)"/></td>
                </tr>
              </xsl:for-each>
            </tbody>
          </table>
        </div>
      </div>
    </div>
  </xsl:template>

  <xsl:template match="inv:Invoice/cac:WithholdingTaxTotal">
    <xsl:variable name="total" select="cbc:TaxAmount[normalize-space()]"/>
    <xsl:for-each select="if ($total) then $total else cac:TaxSubtotal/cbc:TaxAmount[normalize-space()]">
      <tr>
        <th scope="row">
          <xsl:text>KDV TEVKİFAT</xsl:text>
          <xsl:apply-templates select="../cbc:Percent | ../cac:TaxSubtotal[last() = 1]/cbc:Percent"/>
        </th>
        <td><xsl:value-of select="fmt:amount(.)"/></td>
      </tr>
    </xsl:for-each>
  </xsl:template>
</xsl:stylesheet>
