<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:cac="urn:oasis:names:specification:ubl:schema:xsd:CommonAggregateComponents-2"
  xmlns:cbc="urn:oasis:names:specification:ubl:schema:xsd:CommonBasicComponents-2"
  exclude-result-prefixes="#all">
  <xsl:template name="parties">
    <div class="document-parties">
      <xsl:call-template name="party">
        <xsl:with-param name="party" select="cac:AccountingSupplierParty/cac:Party"/>
        <xsl:with-param name="label" select="'DÜZENLEYEN'"/>
      </xsl:call-template>
      <xsl:call-template name="party">
        <xsl:with-param name="party" select="cac:AccountingCustomerParty/cac:Party"/>
        <xsl:with-param name="label" select="'SAYIN'"/>
      </xsl:call-template>
    </div>
  </xsl:template>

  <xsl:template name="party">
    <xsl:param name="party"/>
    <xsl:param name="label"/>
    <section class="document-party">
      <h2 class="eyebrow"><xsl:value-of select="$label"/></h2>
      <xsl:for-each select="$party">
        <xsl:variable name="name" select="(cac:PartyName/cbc:Name[normalize-space()],
          string-join((cac:Person/cbc:FirstName, cac:Person/cbc:FamilyName)[normalize-space()], ' '))[1]"/>
        <p class="party-name"><xsl:value-of select="translate($name, $display-lower, $display-upper)"/></p>
        <xsl:for-each select="cac:Contact/cbc:ElectronicMail[normalize-space()]">
          <p class="party-email"><xsl:value-of select="."/></p>
        </xsl:for-each>
        <xsl:for-each select="cac:PostalAddress">
          <xsl:variable name="street" select="(cbc:StreetName, cbc:BuildingName, cbc:BuildingNumber, cac:AddressLine/cbc:Line)[normalize-space()]"/>
          <xsl:variable name="city" select="(cbc:CitySubdivisionName, cbc:CityName, cbc:PostalZone, cac:Country/cbc:Name)[normalize-space()]"/>
          <xsl:if test="$street">
            <p class="address"><xsl:value-of select="translate(string-join($street, ' '), $display-lower, $display-upper)"/></p>
          </xsl:if>
          <xsl:if test="$city">
            <p class="address"><xsl:value-of select="translate(string-join($city, ' / '), $display-lower, $display-upper)"/></p>
          </xsl:if>
        </xsl:for-each>
        <div class="party-details">
          <xsl:variable name="ids" select="cac:PartyIdentification/cbc:ID[normalize-space()]"/>
          <xsl:variable name="tax-ids" select="$ids[@schemeID = ('VKN', 'TCKN')]"/>
          <xsl:variable name="offices" select="cac:PartyTaxScheme/cac:TaxScheme/cbc:Name[normalize-space()]"/>
          <xsl:if test="$tax-ids or $offices">
            <p class="party-tax-details">
              <xsl:for-each select="$tax-ids">
                <xsl:if test="position() gt 1"><xsl:text> · </xsl:text></xsl:if>
                <span class="field-label"><xsl:value-of select="@schemeID"/>: </span>
                <xsl:value-of select="."/>
              </xsl:for-each>
              <xsl:for-each select="$offices">
                <xsl:if test="$tax-ids or position() gt 1"><xsl:text> · </xsl:text></xsl:if>
                <span class="field-label">VD: </span>
                <xsl:value-of select="translate(., $display-lower, $display-upper)"/>
              </xsl:for-each>
            </p>
          </xsl:if>
          <xsl:for-each select="$ids[@schemeID = 'MERSISNO']">
            <xsl:call-template name="field">
              <xsl:with-param name="label" select="'MERSİS NO'"/>
              <xsl:with-param name="value" select="."/>
            </xsl:call-template>
          </xsl:for-each>
        </div>
      </xsl:for-each>
    </section>
  </xsl:template>
</xsl:stylesheet>
