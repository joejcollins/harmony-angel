<?xml version="1.0" encoding="utf-8"?>
<xsl:stylesheet version="2.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:increment="urn:Increment"><!-- using an external class for incrementing -->
  <xsl:strip-space elements="*"/>
  <xsl:output method="xml" omit-xml-declaration="no" indent="yes"/>
  <!--
  Copy everything that has no other pattern defined
  -->
  <xsl:template match="book">
    <book>
      <xsl:apply-templates select="menu" />
    </book>
  </xsl:template>
  <!--
  Format the Menu and select the ingredients into separate shopping lists.
  The vegetables are listed twice so they can be filtered at a later stage
  into lists for the first and second week.
	-->
  <xsl:template match="menu">
    <xsl:element name="menu">
      <xsl:attribute name="title">
        <xsl:value-of select="@title" />
      </xsl:attribute>
      <recipeList>
        <xsl:for-each select="recipe">
          <xsl:element name="title">
            <xsl:attribute name="mealsLabel">
              <xsl:value-of select="@mealsLabel" />
            </xsl:attribute>
            <xsl:value-of select="@title" />
          </xsl:element>
        </xsl:for-each>
      </recipeList>
      <shoppingLists>
        <shopping title="Vegetables">
          <xsl:call-template name="ShoppingList" >
            <xsl:with-param name="List" select="'vegetable'"/>
          </xsl:call-template>
        </shopping>
        <shopping title="Groceries">
          <xsl:call-template name="ShoppingList" >
            <xsl:with-param name="List" select="'grocery'"/>
          </xsl:call-template>
        </shopping>
        <shopping title="Meat">
          <xsl:call-template name="ShoppingList" >
            <xsl:with-param name="List" select="'meat'"/>
          </xsl:call-template>
        </shopping>
        <shopping title="Dairy">
          <xsl:call-template name="ShoppingList" >
            <xsl:with-param name="List" select="'dairy'"/>
          </xsl:call-template>
        </shopping>
        <shopping title="Check">
          <xsl:call-template name="ShoppingList" >
            <xsl:with-param name="List" select="'check'"/>
          </xsl:call-template>
        </shopping>
        <shopping title="Extra Vegetables">
          <xsl:call-template name="ShoppingList" >
            <xsl:with-param name="List" select="'vegetable'"/>
          </xsl:call-template>
        </shopping>
      </shoppingLists>
      <xsl:apply-templates select="recipe" />
    </xsl:element>
  </xsl:template>

  <!--
  Shopping List
  -->
  <xsl:template name="ShoppingList">
    <xsl:param name="List" />
        <xsl:for-each select="recipe/stage/*[name() = $List]">
          <xsl:sort select="@name" />
          <xsl:element name="item">
            <xsl:attribute name="name">
              <xsl:value-of select="@name" />
            </xsl:attribute>
            <xsl:attribute name="quantity">
              <xsl:value-of select="@quantity" />
            </xsl:attribute>
            <xsl:attribute name="unit">
              <xsl:value-of select="@unit" />
            </xsl:attribute>
            <xsl:attribute name="meal">
              <xsl:value-of select="../../@title" />
            </xsl:attribute>
            <xsl:attribute name="mealsCounter">
              <xsl:value-of select="../../@mealsCounter" />
            </xsl:attribute>
            <xsl:attribute name="mealsLabel">
              <xsl:value-of select="../../@mealsLabel" />
            </xsl:attribute>
          </xsl:element>
        </xsl:for-each>
  </xsl:template>

  <!--
  Recipe layout
	-->
  <xsl:template match="recipe">
    <recipe title="{@title}" meals="{@meals}">
      <xsl:apply-templates select="index" />
      <xsl:element name="ingredients">
        <xsl:for-each select="stage/vegetable|stage/grocery|stage/dairy|stage/meat|stage/check">
          <item quantity="{@quantity}" unit="{@unit}" name="{@name}" calories="{@calories}">
            <xsl:if test ="(@process != '')">
              <xsl:attribute name="process">
                <xsl:value-of select="@process" />
              </xsl:attribute>
            </xsl:if>
          </item>
        </xsl:for-each>
      </xsl:element>
      <xsl:apply-templates select="stage" />
    </recipe>
  </xsl:template>

  <!--
	The contents of the stage can be copied without any transformations.
	-->
  <xsl:template match="stage">
    <xsl:copy-of select="." />
  </xsl:template>

  <!--
	The contents of the index tag can be copied without any transformations.
	-->
  <xsl:template match="index">
    <xsl:copy-of select="." />
  </xsl:template>

</xsl:stylesheet>
