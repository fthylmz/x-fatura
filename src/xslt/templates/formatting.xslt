<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:cbc="urn:oasis:names:specification:ubl:schema:xsd:CommonBasicComponents-2"
  exclude-result-prefixes="#all">

  <xsl:decimal-format name="tr" decimal-separator="," grouping-separator="."/>
  <xsl:variable name="display-lower" select="'abcdefghijklmnopqrstuvwxyzçğıöşüâîû'"/>
  <xsl:variable name="display-upper" select="'ABCDEFGHİJKLMNOPQRSTUVWXYZÇĞIÖŞÜÂÎÛ'"/>

  <xsl:template name="unit-label">
    <xsl:param name="code"/>
    <xsl:variable name="unit" select="$units/units/unit[@code = $code]"/>
    <xsl:value-of select="($unit/@display[normalize-space()], $unit/@abbreviation, $code)[1]"/>
  </xsl:template>

  <xsl:template name="decimal">
    <xsl:param name="value"/>
    <xsl:value-of select="translate(string($value), '.', ',')"/>
  </xsl:template>

  <!-- Group only the whole part. Pad the fraction without rounding source digits. -->
  <xsl:template name="number">
    <xsl:param name="value"/>
    <xsl:variable name="raw" select="normalize-space($value)"/>
    <xsl:choose>
      <xsl:when test="$raw castable as xs:decimal">
        <xsl:variable name="unsigned" select="replace($raw, '^[+-]', '')"/>
        <xsl:variable name="whole" select="substring-before(concat($unsigned, '.'), '.')"/>
        <xsl:variable name="fraction" select="substring-after($unsigned, '.')"/>
        <xsl:if test="$raw != $unsigned">
          <xsl:value-of select="substring($raw, 1, 1)"/>
        </xsl:if>
        <xsl:value-of select="format-number(xs:integer(concat('0', $whole)), '#.##0', 'tr')"/>
        <xsl:text>,</xsl:text>
        <xsl:value-of select="concat($fraction, substring('00', 1, 2 - string-length($fraction)))"/>
      </xsl:when>
      <xsl:otherwise><xsl:value-of select="$value"/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template name="currency-label">
    <xsl:param name="code"/>
    <xsl:choose>
      <xsl:when test="$code = 'TRY'">₺</xsl:when>
      <xsl:when test="$code = 'USD'">$</xsl:when>
      <xsl:when test="$code = 'EUR'">€</xsl:when>
      <xsl:otherwise><xsl:value-of select="$code"/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template name="amount">
    <xsl:param name="node"/>
    <xsl:choose>
      <xsl:when test="$node/self::cbc:PriceAmount[normalize-space()]">
        <xsl:value-of select="format-number(xs:decimal($node), '#.##0,00', 'tr')"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:call-template name="number">
          <xsl:with-param name="value" select="$node"/>
        </xsl:call-template>
      </xsl:otherwise>
    </xsl:choose>
    <xsl:if test="normalize-space($node) and normalize-space($node/@currencyID)">
      <xsl:text> </xsl:text>
      <xsl:call-template name="currency-label">
        <xsl:with-param name="code" select="$node/@currencyID"/>
      </xsl:call-template>
    </xsl:if>
  </xsl:template>

  <!-- A UBL multiplier of 0.05 is displayed as %5. -->
  <xsl:template name="discount-rate">
    <xsl:param name="value"/>
    <xsl:variable name="raw" select="normalize-space($value)"/>
    <xsl:choose>
      <xsl:when test="$raw castable as xs:decimal">
        <xsl:variable name="unsigned" select="replace($raw, '^[+-]', '')"/>
        <xsl:variable name="whole" select="substring-before(concat($unsigned, '.'), '.')"/>
        <xsl:variable name="fraction" select="substring-after($unsigned, '.')"/>
        <xsl:variable name="percent" select="concat($whole, substring(concat($fraction, '00'), 1, 2))"/>
        <xsl:text>%</xsl:text>
        <xsl:if test="$raw != $unsigned">
          <xsl:value-of select="substring($raw, 1, 1)"/>
        </xsl:if>
        <xsl:value-of select="replace($percent, '^0+([0-9])', '$1')"/>
        <xsl:if test="string-length($fraction) gt 2">
          <xsl:value-of select="concat(',', substring($fraction, 3))"/>
        </xsl:if>
      </xsl:when>
      <xsl:otherwise><xsl:value-of select="$value"/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template name="date">
    <xsl:param name="value"/>
    <xsl:value-of select="replace(string($value), '^([0-9]{4})-([0-9]{2})-([0-9]{2})$', '$3.$2.$1')"/>
  </xsl:template>

  <xsl:template name="field">
    <xsl:param name="label"/>
    <xsl:param name="value"/>
    <xsl:param name="uppercase-value" select="false()"/>
    <xsl:if test="normalize-space($value)">
      <p class="detail">
        <span class="field-label">
          <xsl:value-of select="translate($label, $display-lower, $display-upper)"/>
          <xsl:text>: </xsl:text>
        </span>
        <xsl:value-of select="if ($uppercase-value) then translate($value, $display-lower, $display-upper) else $value"/>
      </p>
    </xsl:if>
  </xsl:template>
</xsl:stylesheet>
