<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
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
        <xsl:call-template name="number">
          <xsl:with-param name="value" select="cbc:InvoicedQuantity"/>
        </xsl:call-template>
        <span class="cell-detail">
          <xsl:call-template name="unit-label">
            <xsl:with-param name="code" select="cbc:InvoicedQuantity/@unitCode"/>
          </xsl:call-template>
        </span>
      </td>
      <td class="numeric">
        <xsl:call-template name="amount">
          <xsl:with-param name="node" select="cac:Price/cbc:PriceAmount"/>
        </xsl:call-template>
      </td>
      <xsl:if test="$line-discounts">
        <td class="numeric line-discount">
          <xsl:for-each select="cac:AllowanceCharge intersect $line-discounts">
            <p><xsl:call-template name="amount"><xsl:with-param name="node" select="cbc:Amount"/></xsl:call-template></p>
            <xsl:if test="normalize-space(cbc:MultiplierFactorNumeric)">
              <p class="cell-detail">
                <xsl:call-template name="discount-rate">
                  <xsl:with-param name="value" select="cbc:MultiplierFactorNumeric"/>
                </xsl:call-template>
              </p>
            </xsl:if>
          </xsl:for-each>
        </td>
      </xsl:if>
      <td class="numeric">
        <xsl:for-each select="cac:TaxTotal/cac:TaxSubtotal">
          <p>
            <xsl:call-template name="amount">
              <xsl:with-param name="node" select="cbc:TaxAmount"/>
            </xsl:call-template>
          </p>
          <p class="cell-detail">
            <xsl:call-template name="invoice-tax-name"><xsl:with-param name="scheme" select="cac:TaxCategory/cac:TaxScheme"/></xsl:call-template>
            <xsl:if test="normalize-space(cbc:Percent)">
              <xsl:text> (%</xsl:text>
              <xsl:call-template name="decimal">
                <xsl:with-param name="value" select="cbc:Percent"/>
              </xsl:call-template>
              <xsl:text>)</xsl:text>
            </xsl:if>
          </p>
        </xsl:for-each>
        <xsl:apply-templates select="cac:WithholdingTaxTotal" mode="withholding"/>
      </td>
      <td class="numeric">
        <xsl:call-template name="amount">
          <xsl:with-param name="node" select="cbc:LineExtensionAmount"/>
        </xsl:call-template>
      </td>
    </tr>
  </xsl:template>
</xsl:stylesheet>
