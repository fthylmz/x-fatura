<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:fmt="urn:x-fatura:formatting"
  xmlns:cac="urn:oasis:names:specification:ubl:schema:xsd:CommonAggregateComponents-2"
  xmlns:cbc="urn:oasis:names:specification:ubl:schema:xsd:CommonBasicComponents-2"
  exclude-result-prefixes="#all">
  <xsl:template name="parties">
    <div class="document-parties">
      <xsl:apply-templates mode="party" select="
        cac:AccountingSupplierParty/cac:Party,
        cac:AccountingCustomerParty/cac:Party
      "/>
    </div>
  </xsl:template>

  <xsl:template match="cac:Party" mode="party">
    <section class="document-party">
      <h2 class="eyebrow">
        <xsl:choose>
          <xsl:when test="parent::cac:AccountingSupplierParty">DÜZENLEYEN</xsl:when>
          <xsl:otherwise>SAYIN</xsl:otherwise>
        </xsl:choose>
      </h2>

      <xsl:variable name="name" select="(cac:PartyName/cbc:Name[normalize-space()])[1]"/>
      <p class="party-name">
        <xsl:choose>
          <xsl:when test="$name">
            <xsl:value-of select="fmt:uppercase($name)"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:value-of select="fmt:uppercase(string-join(
              (cac:Person/cbc:FirstName, cac:Person/cbc:FamilyName)[normalize-space()], ' '))"/>
          </xsl:otherwise>
        </xsl:choose>
      </p>

      <xsl:variable name="email" select="cac:Contact/cbc:ElectronicMail"/>
      <xsl:if test="normalize-space($email)">
        <p class="party-email"><xsl:value-of select="$email"/></p>
      </xsl:if>

      <xsl:for-each select="cac:PostalAddress">
        <xsl:variable name="street" select="(
          cbc:StreetName[normalize-space()],
          cbc:BuildingName[normalize-space()],
          cbc:BuildingNumber[normalize-space()]/concat('NO: ', .),
          cbc:Room[normalize-space()]/concat('KAPI NO: ', .)
        )"/>
        <xsl:variable name="city" select="(
          cbc:CitySubdivisionName, cbc:CityName, cbc:PostalZone, cac:Country/cbc:Name
        )[normalize-space()]"/>
        <xsl:if test="exists($street)">
          <p><xsl:value-of select="fmt:uppercase(string-join($street, ' '))"/></p>
        </xsl:if>
        <xsl:if test="$city">
          <p><xsl:value-of select="fmt:uppercase(string-join($city, ' / '))"/></p>
        </xsl:if>
      </xsl:for-each>

      <xsl:variable name="ids" select="cac:PartyIdentification/cbc:ID[normalize-space()]"/>
      <xsl:variable name="tax-id" select="$ids[@schemeID = ('VKN', 'TCKN')]"/>
      <xsl:variable name="office" select="cac:PartyTaxScheme/cac:TaxScheme/cbc:Name[normalize-space()]"/>
      <xsl:variable name="mersis" select="$ids[@schemeID = 'MERSISNO']"/>
      <xsl:variable name="trade-registry" select="$ids[@schemeID = 'TICARETSICILNO']"/>
      <xsl:if test="$tax-id or $office or $mersis or $trade-registry">
        <div class="party-details">
          <xsl:if test="$tax-id or $office">
            <p>
              <xsl:if test="$tax-id">
                <span class="field-label"><xsl:value-of select="$tax-id/@schemeID"/>: </span>
                <xsl:value-of select="$tax-id"/>
              </xsl:if>
              <xsl:if test="$tax-id and $office"><xsl:text> · </xsl:text></xsl:if>
              <xsl:if test="$office">
                <span class="field-label">VD: </span>
                <xsl:value-of select="fmt:uppercase($office)"/>
              </xsl:if>
            </p>
          </xsl:if>
          <xsl:if test="$mersis or $trade-registry">
            <p>
              <xsl:if test="$mersis">
                <span class="field-label">MERSİS NO: </span><xsl:value-of select="$mersis"/>
              </xsl:if>
              <xsl:if test="$mersis and $trade-registry"><xsl:text> · </xsl:text></xsl:if>
              <xsl:if test="$trade-registry">
                <span class="field-label">TİCARET SİCİL NO: </span><xsl:value-of select="$trade-registry"/>
              </xsl:if>
            </p>
          </xsl:if>
        </div>
      </xsl:if>
    </section>
  </xsl:template>
</xsl:stylesheet>
