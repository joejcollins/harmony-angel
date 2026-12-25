<?xml version="1.0" encoding="UTF-8" ?>
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" >
  <xsl:output method="xml" indent="yes"/>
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
  Add up the shopping list items and concatenate the meal labels,
  so the shopping lists are slightly shorter.
	-->
  <xsl:template match="shopping">
    <shopping title="{@title}">
      <xsl:for-each select="item">
        <xsl:variable name="key" select="@name" />
        <xsl:if test="not(preceding-sibling::item[@name=$key])">
          <item name="{@name}"  unit="{@unit}">
            <xsl:for-each select="../item[@name=$key]">
              <quantity>
                <xsl:value-of select="@quantity"/>
              </quantity>
              <mealsLabel>
                <xsl:value-of select="@mealsLabel"/>
              </mealsLabel>
            </xsl:for-each>
          </item>
        </xsl:if>
      </xsl:for-each>
    </shopping>
  </xsl:template>

</xsl:stylesheet>
