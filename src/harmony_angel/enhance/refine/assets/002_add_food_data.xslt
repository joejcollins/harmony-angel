<?xml version="1.0" encoding="UTF-8" ?>
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:ingredient="urn:Ingredient"
                xmlns:increment="urn:Increment">
  <xsl:output method="xml" omit-xml-declaration="no" indent="yes"/>
  <!--
  Copy everything that has no other pattern defined
  -->
  <xsl:template match="*">
    <xsl:copy>
      <xsl:copy-of select="@*"/>
      <xsl:apply-templates />
    </xsl:copy>
  </xsl:template>

  <!--
	Expand the utensils, this is in the second step so they can get added to
  the expanded staples.
	-->
  <xsl:template match="utensil">
    <xsl:if test="@name='bowl'">mixing bowl</xsl:if>
    <xsl:if test="@name='casserole'">casserole dish</xsl:if>
    <xsl:if test="@name='frying'">frying pan</xsl:if>
    <xsl:if test="@name='pan'">sauce pan</xsl:if>
    <xsl:if test="@name='wok'">large wok</xsl:if>
  </xsl:template>

  <!--
  Reset the meal counter for each of the menus.  This is so that the
  vegetable shopping list can be split between the first and second
  week.  The counter is provided by an extension function (increment).
  -->
  <xsl:template match="menu">
    <xsl:element name="menu">
      <xsl:attribute name="title">
        <xsl:value-of select="@title" />
      </xsl:attribute>
      <xsl:variable name="reset" select="increment:Reset(0)" />
      <xsl:apply-templates select="recipe" />
    </xsl:element>
  </xsl:template>

  <!--
	Replace the Meals value with and incrementing value, then apply
  any other templates.
	-->
  <xsl:template match="recipe">
    <xsl:copy>
      <xsl:attribute name="title">
        <xsl:value-of select="@title" />
      </xsl:attribute>
      <xsl:attribute name="meals">
        <xsl:value-of select="@meals" />
      </xsl:attribute>
      <xsl:variable name="MealsCounter" select="increment:Counter(@meals)" />
      <xsl:attribute name="mealsCounter">
        <xsl:value-of select="$MealsCounter" />
      </xsl:attribute>
      <xsl:attribute name="mealsLabel">
        <xsl:choose>
          <xsl:when test="@meals = 2">
            <xsl:value-of select="$MealsCounter - 1" />-<xsl:value-of select="$MealsCounter" />
          </xsl:when>
          <xsl:otherwise>
            <xsl:value-of select="$MealsCounter" />
          </xsl:otherwise>
        </xsl:choose>
      </xsl:attribute>
      <xsl:apply-templates />
    </xsl:copy>
  </xsl:template>

  <!--
  Add the calorie and fat values to each ingredient so they can be summed
  later on.
  -->
  <xsl:template match="check|dairy|grocery|meat|vegetable">
    <xsl:element name="{name(.)}">
      <!-- copy the other attributes -->
      <xsl:for-each select="@*">
        <xsl:attribute name="{name(.)}">
          <xsl:value-of select="."/>
        </xsl:attribute>
      </xsl:for-each>
      <!-- add data attributes -->
      <xsl:attribute name="calories">
        <xsl:value-of select="ingredient:portionCalories(@quantity, @unit, @name)"/>
      </xsl:attribute>
      <xsl:attribute name="fat">
        <xsl:value-of select="ingredient:portionFat(@quantity, @unit, @name)"/>
      </xsl:attribute>
    </xsl:element>
  </xsl:template>

</xsl:stylesheet>
