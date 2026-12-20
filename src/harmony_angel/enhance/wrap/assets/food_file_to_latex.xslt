<?xml version="1.0" encoding="utf-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:msxsl="urn:schemas-microsoft-com:xslt"
                exclude-result-prefixes="msxsl">
  <xsl:strip-space elements="*"/>
  <xsl:output omit-xml-declaration="yes" method="text" media-type="text/plain" indent="no"  />
  <!--
  Global parameter
  -->
	<xsl:param name="MealCount" select="0" />

	<!--
	Format for the book, and introduction
	-->
	<xsl:template match="book">
    <xsl:text>% Content Begins&#10;</xsl:text>
    <xsl:apply-templates select="menu" />
    <xsl:text>% Content Ends&#10;</xsl:text>
	</xsl:template>

	<!--
  Format for the menu
	-->
	<xsl:template match="menu">
		\begin{menu}{<xsl:value-of select="@title" />}
    <xsl:apply-templates />
    \clearpage
    \end{menu}
	</xsl:template>

  <!--
  Recipe List
  -->
  <xsl:template match="recipeList">
    \begin{recipelist}
    <xsl:for-each select="./title">
      <xsl:if test="(position() > 0 and position() &lt; 5)">
        {\scriptsize[<xsl:value-of select="@mealsLabel" />]} <xsl:value-of select="." />\\<xsl:if test="position() = 4">%</xsl:if>
      </xsl:if>
    </xsl:for-each>
    \end{recipelist}%
    \begin{recipelist}
    <xsl:for-each select="./title">
      <xsl:if test="position() > 4">
        {\scriptsize[<xsl:value-of select="@mealsLabel" />]} <xsl:value-of select="." />\\<xsl:if test="position() = 8">%</xsl:if>
      </xsl:if>
    </xsl:for-each>
    \end{recipelist}\par%
  </xsl:template>

  <!--
	Format shopping list.
  Be aware that LaTeX is sensitive to white space, specifically there must be no
  new paragraphs between the minipages, for them to end up side by side.
	-->
  <xsl:template match="shoppingLists">
    \subsection*{Shopping Lists}
    <xsl:for-each select="./shopping">%
      \begin{shoppinglist}{<xsl:value-of select="@title" />}
      <xsl:for-each select="./item">
        <xsl:if test="number(sum(./quantity)) = number(sum(./quantity))"><!-- Sometimes there isn't an amount -->
          <xsl:value-of select="sum(./quantity)" />
          <xsl:text> </xsl:text>
        </xsl:if>
        <xsl:value-of select="@unit" /><xsl:text> </xsl:text>
        <xsl:value-of select="@name" /><xsl:text> </xsl:text>
        <xsl:if test="../@title != 'check'">{\scriptsize[<xsl:call-template name="join"><xsl:with-param name="valueList" select="./mealsLabel"/></xsl:call-template>]}</xsl:if>\\
      </xsl:for-each>%
      \end{shoppinglist}%
      <xsl:if test="(position() mod 2) != 1">\par\vfil </xsl:if>%
      <xsl:if test="position() = 4">\vfil\clearpage </xsl:if>%
    </xsl:for-each>%
    \othershoppinglist{Other Shopping}%
    \othershoppinglist{Extra Other Shopping}%
    \vfil\clearpage
  </xsl:template>

  <!--
  The template 'join' accepts valueList and separator.  This can be done
  easily with XPATH 2.0 fn:string-join(sequence, delimiter). However .NET
  only supports XSLT 1.0, XPATH 1.0.
  -->
  <xsl:template name="join" >
    <xsl:param name="valueList" select="''"/>
    <xsl:param name="separator" select="','"/>
    <xsl:for-each select="$valueList">
      <xsl:choose>
        <xsl:when test="position() = 1">
          <xsl:value-of select="."/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:value-of select="concat(', ', .) "/>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:for-each>
  </xsl:template>

  <!--
	Format for the recipe using the recipe environment, if it is an odd
	number in the menu then clear the page before you begin.
	-->
	<xsl:template match="recipe">
    \begin{recipe}{<xsl:value-of select="@meals" />}{<xsl:value-of select="@title" />}% Calories: <xsl:value-of select="format-number(sum(./ingredients/item/@calories),'##0' )" />
    <xsl:apply-templates select="ingredients" />
    <xsl:apply-templates select="index" />
    \begin{instructions}
    <xsl:apply-templates select="stage" />
    \end{instructions}
    \end{recipe}%
  </xsl:template>

  <!--
		Format for the index markers
	-->
  <xsl:template match="index">
		\index{<xsl:value-of select="normalize-space(text())" /><xsl:if test="./sub != ''">!<xsl:value-of select="./sub" /></xsl:if>}
	</xsl:template>

  <!--
		Format for the ingredients list in the ingredients environment
	-->
	<xsl:template match="ingredients">
		\begin{ingredients}
		<xsl:apply-templates select="item" />
		\end{ingredients}
	</xsl:template>
	<xsl:template match="item">
		<xsl:value-of select="@quantity" /><xsl:text> </xsl:text>
		<xsl:value-of select="@unit" /><xsl:text> </xsl:text>
		<xsl:value-of select="@name" /><xsl:text> </xsl:text>
		<xsl:if test="@process != ''">(<xsl:value-of select="@process" />)</xsl:if> \\
	</xsl:template>

  <!--
		Format for the stage and layout the ingredient within the stage
	-->
	<xsl:template match="stage">\item <xsl:apply-templates /></xsl:template>
	<xsl:template match="vegetable|grocery|meat|dairy|check|water">
		<xsl:value-of select="@quantity" />
    <xsl:if test="@unit">
      <xsl:text>~</xsl:text>
    </xsl:if>
		<xsl:value-of select="@unit" /><xsl:text> </xsl:text>
		<xsl:value-of select="@process" /><xsl:text> </xsl:text>
		<xsl:value-of select="@name" />
	</xsl:template>
  <xsl:template match="temperature">
    <xsl:if test="@level='low'">(160$^{\circ}$C, Gas 3, 325$^{\circ}$F)</xsl:if>
    <xsl:if test="@level='medium'">(200$^{\circ}$C, Gas 5, 380$^{\circ}$F)</xsl:if>
    <xsl:if test="@level='high'">(240$^{\circ}$C, Gas 9, 475$^{\circ}$F)</xsl:if>
  </xsl:template>

</xsl:stylesheet>
