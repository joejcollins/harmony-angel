<?xml version="1.0" encoding="utf-8"?>
<xsl:stylesheet version="1.0"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:cml="https://joejcollins.github.io/CookML.xsd"
                exclude-result-prefixes="cml">
  <xsl:strip-space elements="*"/>
  <xsl:output method="text" encoding="utf-8"/>

  <xsl:template match="/cml:Book">
    <xsl:apply-templates select="cml:Menu"/>
  </xsl:template>

  <xsl:template match="cml:Menu">
    <xsl:text>\begin{menu}{</xsl:text>
    <xsl:value-of select="@Title"/>
    <xsl:text>}&#10;</xsl:text>
    <xsl:apply-templates select="cml:Recipe"/>
    <xsl:text>\end{menu}&#10;</xsl:text>
  </xsl:template>

  <xsl:template match="cml:Recipe">
    <xsl:text>\begin{recipe}{</xsl:text>
    <xsl:choose>
      <xsl:when test="@Meals"><xsl:value-of select="@Meals"/></xsl:when>
      <xsl:otherwise>0</xsl:otherwise>
    </xsl:choose>
    <xsl:text>}{</xsl:text>
    <xsl:value-of select="@Title"/>
    <xsl:text>}&#10;</xsl:text>
    <xsl:if test="cml:Stage/cml:Vegetable
                  | cml:Stage/cml:Grocery
                  | cml:Stage/cml:Meat
                  | cml:Stage/cml:Dairy
                  | cml:Stage/cml:Check
                  | cml:Stage/cml:Water
                  | cml:Stage/cml:Staple">
      <xsl:text>\begin{ingredients}&#10;</xsl:text>
      <xsl:for-each select="cml:Stage/cml:Vegetable
                            | cml:Stage/cml:Grocery
                            | cml:Stage/cml:Meat
                            | cml:Stage/cml:Dairy
                            | cml:Stage/cml:Check
                            | cml:Stage/cml:Water
                            | cml:Stage/cml:Staple">
        <xsl:value-of select="@Quantity"/>
        <xsl:if test="@Unit"><xsl:text>~</xsl:text></xsl:if>
        <xsl:value-of select="@Unit"/>
        <xsl:text> </xsl:text>
        <xsl:value-of select="@Process"/>
        <xsl:text> </xsl:text>
        <xsl:value-of select="@Name"/>
        <xsl:text> \\&#10;</xsl:text>
      </xsl:for-each>
      <xsl:text>\end{ingredients}&#10;</xsl:text>
    </xsl:if>
    <xsl:text>\index{</xsl:text>
    <xsl:value-of select="@Title"/>
    <xsl:text>}&#10;</xsl:text>
    <xsl:apply-templates select="cml:Index"/>
    <xsl:text>\begin{instructions}&#10;</xsl:text>
    <xsl:apply-templates select="cml:Stage"/>
    <xsl:text>\end{instructions}&#10;</xsl:text>
    <xsl:text>\end{recipe}&#10;</xsl:text>
  </xsl:template>

  <xsl:template match="cml:Index">
    <xsl:text>\index{</xsl:text>
    <xsl:value-of select="normalize-space(text())"/>
    <xsl:if test="cml:Sub">
      <xsl:text>!</xsl:text>
      <xsl:value-of select="normalize-space(cml:Sub)"/>
    </xsl:if>
    <xsl:text>}&#10;</xsl:text>
  </xsl:template>

  <xsl:template match="cml:Stage">
    <xsl:text>\item </xsl:text>
    <xsl:apply-templates/>
    <xsl:text>&#10;</xsl:text>
  </xsl:template>

  <xsl:template match="cml:Vegetable|cml:Grocery|cml:Meat|cml:Dairy|cml:Check|cml:Water|cml:Staple">
    <xsl:value-of select="@Quantity"/>
    <xsl:if test="@Unit"><xsl:text>~</xsl:text></xsl:if>
    <xsl:value-of select="@Unit"/>
    <xsl:text> </xsl:text>
    <xsl:value-of select="@Process"/>
    <xsl:text> </xsl:text>
    <xsl:value-of select="@Name"/>
  </xsl:template>

  <xsl:template match="cml:Utensil">
    <xsl:choose>
      <xsl:when test="@Name='bowl'">mixing bowl</xsl:when>
      <xsl:when test="@Name='casserole'">casserole dish</xsl:when>
      <xsl:when test="@Name='frying'">frying pan</xsl:when>
      <xsl:when test="@Name='pan'">sauce pan</xsl:when>
      <xsl:when test="@Name='wok'">large wok</xsl:when>
      <xsl:otherwise><xsl:value-of select="@Name"/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template match="cml:Temperature">
    <xsl:if test="@Level='low'">(160$^{\circ}$C, Gas 3, 325$^{\circ}$F)</xsl:if>
    <xsl:if test="@Level='medium'">(200$^{\circ}$C, Gas 5, 380$^{\circ}$F)</xsl:if>
    <xsl:if test="@Level='high'">(240$^{\circ}$C, Gas 9, 475$^{\circ}$F)</xsl:if>
  </xsl:template>
</xsl:stylesheet>
