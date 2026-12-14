<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:fmt="urn:x-fatura:formatting"
  xmlns:cac="urn:oasis:names:specification:ubl:schema:xsd:CommonAggregateComponents-2"
  xmlns:cbc="urn:oasis:names:specification:ubl:schema:xsd:CommonBasicComponents-2"
  exclude-result-prefixes="#all">
  <xsl:template name="lines">
    <table class="document-lines">
      <caption>MAL / HİZMET BİLGİLERİ</caption>
      <colgroup>
        <col class="col-index"/>
        <col class="{if ($line-discounts) then 'col-description-discount' else 'col-description'}"/>
        <col class="col-quantity"/>
        <col class="col-price"/>
        <xsl:if test="$line-discounts"><col class="col-discount"/></xsl:if>
        <col class="col-tax"/>
        <col class="col-amount"/>
      </colgroup>
      <thead>
        <tr>
          <th scope="col">#</th>
          <th scope="col">MAL / HİZMET</th>
          <th scope="col" class="numeric">MİKTAR</th>
          <th scope="col" class="numeric">BİRİM FİYAT</th>
          <xsl:if test="$line-discounts"><th scope="col" class="numeric">İSKONTO</th></xsl:if>
          <th scope="col" class="numeric">VERGİ</th>
          <th scope="col" class="numeric">TUTAR</th>
        </tr>
      </thead>
      <tbody>
        <xsl:apply-templates select="cac:InvoiceLine" mode="invoice-row"/>
      </tbody>
    </table>
  </xsl:template>
  <xsl:template match="cac:InvoiceLine" mode="invoice-row">
    <tr>
      <td class="row-index">
        <xsl:value-of select="cbc:ID"/>
      </td>
      <td>
        <p class="item-name">
          <xsl:value-of select="cac:Item/cbc:Name"/>
        </p>
        <xsl:if test="cac:Item/cac:SellersItemIdentification/cbc:ID">
          <p class="item-code">
            <xsl:value-of select="cac:Item/cac:SellersItemIdentification/cbc:ID"/>
          </p>
        </xsl:if>
        <xsl:for-each select="cbc:Note | cac:Item/cbc:Description">
          <p class="line-note">
            <xsl:value-of select="."/>
          </p>
        </xsl:for-each>
        <xsl:variable name="withholding" select="cac:WithholdingTaxTotal"/>
        <xsl:variable name="descriptions" select="$withholding/cac:TaxSubtotal/cac:TaxCategory/cac:TaxScheme[cbc:TaxTypeCode[normalize-space()] or cbc:Name[normalize-space()]]"/>
        <xsl:for-each select="$descriptions">
          <p class="cell-detail">
            <xsl:text>TEVKİFAT SEBEBİ: </xsl:text>
            <xsl:value-of select="for $part in (cbc:TaxTypeCode, cbc:Name)[normalize-space()] return normalize-space($part)" separator=" — "/>
          </p>
        </xsl:for-each>
      </td>
      <td class="numeric">
        <xsl:for-each select="cbc:InvoicedQuantity[normalize-space()]">
          <xsl:value-of select="format-number(xs:decimal(.), $number-pattern)"/>
          <xsl:variable name="code" select="@unitCode"/>
          <span class="cell-detail">
            <xsl:value-of select="($data/codes/units/unit[@code = $code], $code)[1]"/>
          </span>
        </xsl:for-each>
      </td>
      <td class="numeric">
        <xsl:value-of select="fmt:amount(cac:Price/cbc:PriceAmount)"/>
      </td>
      <xsl:if test="$line-discounts">
        <td class="numeric line-discount">
          <xsl:for-each select="cac:AllowanceCharge intersect $line-discounts">
            <p><xsl:value-of select="fmt:amount(cbc:Amount)"/></p>
            <xsl:if test="normalize-space(cbc:MultiplierFactorNumeric)">
              <p class="cell-detail">
                <xsl:value-of select="concat('%', format-number(xs:decimal(cbc:MultiplierFactorNumeric) * 100, '0,####'))"/>
              </p>
            </xsl:if>
          </xsl:for-each>
        </td>
      </xsl:if>
      <td class="numeric">
        <xsl:for-each select="cac:TaxTotal/cac:TaxSubtotal">
          <p><xsl:value-of select="fmt:amount(cbc:TaxAmount)"/></p>
          <p class="cell-detail">
            <xsl:call-template name="invoice-tax-name"><xsl:with-param name="scheme" select="cac:TaxCategory/cac:TaxScheme"/></xsl:call-template>
            <xsl:if test="normalize-space(cbc:Percent)">
              <xsl:value-of select="concat(' (%', format-number(xs:decimal(cbc:Percent), '0,####'), ')')"/>
            </xsl:if>
          </p>
        </xsl:for-each>
        <xsl:apply-templates select="cac:WithholdingTaxTotal" mode="withholding"/>
      </td>
      <td class="numeric">
        <xsl:value-of select="fmt:amount(cbc:LineExtensionAmount)"/>
      </td>
    </tr>
  </xsl:template>
</xsl:stylesheet>
