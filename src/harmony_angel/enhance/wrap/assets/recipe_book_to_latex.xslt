<?xml version="1.0" encoding="utf-8"?>
<xsl:stylesheet version="1.0"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
  <xsl:strip-space elements="*"/>
  <xsl:output method="text" encoding="utf-8"/>

  <xsl:template match="/book">
    <xsl:apply-templates select="menu"/>
  </xsl:template>

  <xsl:template match="menu">
    <xsl:text>\begin{menu}{</xsl:text>
    <xsl:value-of select="@title"/>
    <xsl:text>}&#10;</xsl:text>
    <xsl:apply-templates select="recipeList"/>
    <xsl:apply-templates select="recipe"/>
    <xsl:text>\end{menu}&#10;</xsl:text>
  </xsl:template>

  <xsl:template match="recipeList">
    <xsl:text>\begin{recipelist}&#10;</xsl:text>
    <xsl:for-each select="title[position() &lt; 5]">
      <xsl:text>{\scriptsize[</xsl:text>
      <xsl:value-of select="@mealsLabel"/>
      <xsl:text>]} </xsl:text>
      <xsl:value-of select="."/>
      <xsl:text>\\&#10;</xsl:text>
    </xsl:for-each>
    <xsl:text>\end{recipelist}%&#10;\begin{recipelist}&#10;</xsl:text>
    <xsl:for-each select="title[position() &gt; 4]">
      <xsl:text>{\scriptsize[</xsl:text>
      <xsl:value-of select="@mealsLabel"/>
      <xsl:text>]} </xsl:text>
      <xsl:value-of select="."/>
      <xsl:text>\\&#10;</xsl:text>
    </xsl:for-each>
    <xsl:text>\end{recipelist}\par%&#10;</xsl:text>
  </xsl:template>

  <xsl:template match="recipe">
    <xsl:text>\begin{recipe}{</xsl:text>
    <xsl:choose>
      <xsl:when test="@meals != ''"><xsl:value-of select="@meals"/></xsl:when>
      <xsl:otherwise>0</xsl:otherwise>
    </xsl:choose>
    <xsl:text>}{</xsl:text>
    <xsl:value-of select="@title"/>
    <xsl:text>}&#10;</xsl:text>
    <xsl:if test="ingredients/item">
      <xsl:text>\begin{ingredients}&#10;</xsl:text>
      <xsl:for-each select="ingredients/item">
        <xsl:value-of select="@quantity"/>
        <xsl:if test="@unit"><xsl:text>~</xsl:text></xsl:if>
        <xsl:value-of select="@unit"/>
        <xsl:text> </xsl:text>
        <xsl:value-of select="@name"/>
        <xsl:if test="@process != ''">
          <xsl:text> (</xsl:text>
          <xsl:value-of select="@process"/>
          <xsl:text>)</xsl:text>
        </xsl:if>
        <xsl:text> \\&#10;</xsl:text>
      </xsl:for-each>
      <xsl:text>\end{ingredients}&#10;</xsl:text>
    </xsl:if>
    <xsl:text>\index{</xsl:text>
    <xsl:value-of select="@title"/>
    <xsl:text>}&#10;</xsl:text>
    <xsl:apply-templates select="index"/>
    <xsl:text>\begin{instructions}&#10;</xsl:text>
    <xsl:apply-templates select="stage"/>
    <xsl:text>\end{instructions}&#10;</xsl:text>
    <xsl:text>\end{recipe}&#10;</xsl:text>
  </xsl:template>

  <xsl:template match="index">
    <xsl:text>\index{</xsl:text>
    <xsl:value-of select="normalize-space(text())"/>
    <xsl:if test="sub">
      <xsl:text>!</xsl:text>
      <xsl:value-of select="normalize-space(sub)"/>
    </xsl:if>
    <xsl:text>}&#10;</xsl:text>
  </xsl:template>

  <xsl:template match="stage">
    <xsl:text>\item </xsl:text>
    <xsl:apply-templates/>
    <xsl:text>&#10;</xsl:text>
  </xsl:template>

  <xsl:template match="vegetable|grocery|meat|dairy|check|water|staple">
    <xsl:value-of select="@quantity"/>
    <xsl:if test="@unit"><xsl:text>~</xsl:text></xsl:if>
    <xsl:value-of select="@unit"/>
    <xsl:text> </xsl:text>
    <xsl:value-of select="@process"/>
    <xsl:text> </xsl:text>
    <xsl:value-of select="@name"/>
  </xsl:template>

  <xsl:template match="utensil">
    <xsl:choose>
      <xsl:when test="@name='bowl'">mixing bowl</xsl:when>
      <xsl:when test="@name='casserole'">casserole dish</xsl:when>
      <xsl:when test="@name='frying'">frying pan</xsl:when>
      <xsl:when test="@name='pan'">sauce pan</xsl:when>
      <xsl:when test="@name='wok'">large wok</xsl:when>
      <xsl:otherwise><xsl:value-of select="@name"/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template match="temperature">
    <xsl:if test="@level='low'">(160$^{\circ}$C, Gas 3, 325$^{\circ}$F)</xsl:if>
    <xsl:if test="@level='medium'">(200$^{\circ}$C, Gas 5, 380$^{\circ}$F)</xsl:if>
    <xsl:if test="@level='high'">(240$^{\circ}$C, Gas 9, 475$^{\circ}$F)</xsl:if>
  </xsl:template>
</xsl:stylesheet>
