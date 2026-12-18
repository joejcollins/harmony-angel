<?xml version="1.0" encoding="utf-8"?>
<xsl:stylesheet version="1.0"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
  <xsl:strip-space elements="*"/>
  <xsl:output method="text" encoding="utf-8"/>

  <xsl:template match="/Book">
    <xsl:apply-templates select="Menu"/>
  </xsl:template>

  <xsl:template match="Menu">
    <xsl:text>\begin{menu}{</xsl:text>
    <xsl:value-of select="@Title"/>
    <xsl:text>}&#10;</xsl:text>
    <xsl:apply-templates select="RecipeList"/>
    <xsl:apply-templates select="Recipe"/>
    <xsl:text>\end{menu}&#10;</xsl:text>
  </xsl:template>

  <xsl:template match="RecipeList">
    <xsl:text>\begin{recipelist}&#10;</xsl:text>
    <xsl:for-each select="Title[position() &lt; 5]">
      <xsl:text>{\scriptsize[</xsl:text>
      <xsl:value-of select="@MealsLabel"/>
      <xsl:text>]} </xsl:text>
      <xsl:value-of select="."/>
      <xsl:text>\\&#10;</xsl:text>
    </xsl:for-each>
    <xsl:text>\end{recipelist}%&#10;\begin{recipelist}&#10;</xsl:text>
    <xsl:for-each select="Title[position() &gt; 4]">
      <xsl:text>{\scriptsize[</xsl:text>
      <xsl:value-of select="@MealsLabel"/>
      <xsl:text>]} </xsl:text>
      <xsl:value-of select="."/>
      <xsl:text>\\&#10;</xsl:text>
    </xsl:for-each>
    <xsl:text>\end{recipelist}\par%&#10;</xsl:text>
  </xsl:template>

  <xsl:template match="Recipe">
    <xsl:text>\begin{recipe}{</xsl:text>
    <xsl:choose>
      <xsl:when test="@Meals != ''"><xsl:value-of select="@Meals"/></xsl:when>
      <xsl:otherwise>0</xsl:otherwise>
    </xsl:choose>
    <xsl:text>}{</xsl:text>
    <xsl:value-of select="@Title"/>
    <xsl:text>}&#10;</xsl:text>
    <xsl:if test="Ingredients/Item">
      <xsl:text>\begin{ingredients}&#10;</xsl:text>
      <xsl:for-each select="Ingredients/Item">
        <xsl:value-of select="@Quantity"/>
        <xsl:if test="@Unit"><xsl:text>~</xsl:text></xsl:if>
        <xsl:value-of select="@Unit"/>
        <xsl:text> </xsl:text>
        <xsl:value-of select="@Name"/>
        <xsl:if test="@Process != ''">
          <xsl:text> (</xsl:text>
          <xsl:value-of select="@Process"/>
          <xsl:text>)</xsl:text>
        </xsl:if>
        <xsl:text> \\&#10;</xsl:text>
      </xsl:for-each>
      <xsl:text>\end{ingredients}&#10;</xsl:text>
    </xsl:if>
    <xsl:text>\index{</xsl:text>
    <xsl:value-of select="@Title"/>
    <xsl:text>}&#10;</xsl:text>
    <xsl:apply-templates select="Index"/>
    <xsl:text>\begin{instructions}&#10;</xsl:text>
    <xsl:apply-templates select="Stage"/>
    <xsl:text>\end{instructions}&#10;</xsl:text>
    <xsl:text>\end{recipe}&#10;</xsl:text>
  </xsl:template>

  <xsl:template match="Index">
    <xsl:text>\index{</xsl:text>
    <xsl:value-of select="normalize-space(text())"/>
    <xsl:if test="Sub">
      <xsl:text>!</xsl:text>
      <xsl:value-of select="normalize-space(Sub)"/>
    </xsl:if>
    <xsl:text>}&#10;</xsl:text>
  </xsl:template>

  <xsl:template match="Stage">
    <xsl:text>\item </xsl:text>
    <xsl:apply-templates/>
    <xsl:text>&#10;</xsl:text>
  </xsl:template>

  <xsl:template match="Vegetable|Grocery|Meat|Dairy|Check|Water|Staple">
    <xsl:value-of select="@Quantity"/>
    <xsl:if test="@Unit"><xsl:text>~</xsl:text></xsl:if>
    <xsl:value-of select="@Unit"/>
    <xsl:text> </xsl:text>
    <xsl:value-of select="@Process"/>
    <xsl:text> </xsl:text>
    <xsl:value-of select="@Name"/>
  </xsl:template>

  <xsl:template match="Utensil">
    <xsl:choose>
      <xsl:when test="@Name='bowl'">mixing bowl</xsl:when>
      <xsl:when test="@Name='casserole'">casserole dish</xsl:when>
      <xsl:when test="@Name='frying'">frying pan</xsl:when>
      <xsl:when test="@Name='pan'">sauce pan</xsl:when>
      <xsl:when test="@Name='wok'">large wok</xsl:when>
      <xsl:otherwise><xsl:value-of select="@Name"/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template match="Temperature">
    <xsl:if test="@Level='low'">(160$^{\circ}$C, Gas 3, 325$^{\circ}$F)</xsl:if>
    <xsl:if test="@Level='medium'">(200$^{\circ}$C, Gas 5, 380$^{\circ}$F)</xsl:if>
    <xsl:if test="@Level='high'">(240$^{\circ}$C, Gas 9, 475$^{\circ}$F)</xsl:if>
  </xsl:template>
</xsl:stylesheet>
