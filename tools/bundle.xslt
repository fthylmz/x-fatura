<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="3.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:build="urn:x-fatura:build"
  exclude-result-prefixes="#all">
  <xsl:output method="xml" encoding="UTF-8" indent="no"/>
  <xsl:strip-space elements="xsl:variable"/>
  <xsl:mode on-no-match="shallow-copy"/>
  <xsl:mode name="data" on-no-match="shallow-copy"/>
  <xsl:param name="images" as="map(*)" required="yes"/>
  <xsl:param name="minify" as="xs:boolean" select="false()"/>

  <xsl:template match="comment()" mode="#all">
    <xsl:if test="not($minify)">
      <xsl:copy/>
    </xsl:if>
  </xsl:template>

  <xsl:template match="text()[not(normalize-space())]" mode="#all">
    <xsl:if test="not($minify) or parent::xsl:text or ancestor::*[@xml:space][1]/@xml:space = 'preserve'">
      <xsl:copy/>
    </xsl:if>
  </xsl:template>

  <!-- Keep prefixes used by XPath expressions, including those declared on a module root. -->
  <xsl:template match="*">
    <xsl:copy copy-namespaces="no">
      <xsl:copy-of select="namespace::*[. ne 'urn:x-fatura:build']"/>
      <xsl:apply-templates select="@*, node()"/>
    </xsl:copy>
  </xsl:template>

  <xsl:template match="xsl:include">
    <xsl:variable name="module" as="element(xsl:stylesheet)" select="document(@href)/xsl:stylesheet"/>
    <xsl:apply-templates select="$module/*"/>
  </xsl:template>

  <xsl:template match="build:text">
    <xsl:variable name="text" select="unparsed-text(resolve-uri(@href, base-uri(.)), 'UTF-8')"/>
    <xsl:choose>
      <xsl:when test="$minify and ends-with(@href, '.css')">
        <!-- Keep CSS strings, escapes and license comments intact. -->
        <xsl:analyze-string select="$text" regex="&quot;([^&quot;\\]|\\.)*&quot;|'([^'\\]|\\.)*'|\\.|/\*.*?\*/" flags="s">
          <xsl:matching-substring>
            <xsl:if test="not(starts-with(., '/*')) or starts-with(., '/*!')">
              <xsl:value-of select="."/>
            </xsl:if>
          </xsl:matching-substring>
          <xsl:non-matching-substring>
            <xsl:value-of select="replace(replace(., '\s+', ' '), '\s*([{},;])\s*|(:)\s+', '$1$2')"/>
          </xsl:non-matching-substring>
        </xsl:analyze-string>
      </xsl:when>
      <xsl:otherwise>
        <xsl:value-of select="$text"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template match="build:xml">
    <xsl:apply-templates select="document(@href)/*" mode="data"/>
  </xsl:template>

  <xsl:template match="build:image">
    <xsl:variable name="data" as="xs:string" select="$images(string(@name))"/>
    <xsl:if test="$data ne ''">
      <xsl:value-of select="concat('data:', @type, ';base64,', $data)"/>
    </xsl:if>
  </xsl:template>

  <xsl:template match="xsl:import | xsl:result-document | build:*">
    <xsl:message terminate="yes">Unsupported element: <xsl:value-of select="name()"/></xsl:message>
  </xsl:template>
</xsl:stylesheet>
