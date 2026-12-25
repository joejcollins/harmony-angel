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
	The vegetable shopping lists are duplicates so winnow out the
  vegetables based on the MealCounter.  If the MealCounter is 7
  or less then it is the first set of meals.  If the MealCounter
  is 8 or more then the vegetables are for the second set of
  meals.
	  -->
  <xsl:template match="shopping">
    <shopping title="{@title}">
      <!-- First Week Vegetables -->
      <xsl:if test="@title = 'Vegetables'">
        <xsl:for-each select="item">
          <xsl:if test="@mealsCounter &lt; 8">
            <xsl:apply-templates select="."  />
          </xsl:if>
        </xsl:for-each>
      </xsl:if>
      <!-- Second Week Vegetables -->
      <xsl:if test="@title = 'Extra Vegetables'">
        <xsl:for-each select="item">
          <xsl:if test="@mealsCounter &gt; 7">
            <xsl:apply-templates select="."  />
          </xsl:if>
        </xsl:for-each>
      </xsl:if>
      <!-- Other Groceries -->
      <xsl:if test="not(contains(@title, 'Vegetables'))">
        <xsl:for-each select="item">
          <xsl:apply-templates select="."  />
        </xsl:for-each>
      </xsl:if>
    </shopping>
  </xsl:template>

  <!--
  Output each item
  -->
  <xsl:template match="item">
    <xsl:copy>
      <xsl:copy-of select="node() | @*"/>
    </xsl:copy>
  </xsl:template>
</xsl:stylesheet>
