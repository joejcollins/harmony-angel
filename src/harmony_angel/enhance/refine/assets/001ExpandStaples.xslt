<?xml version="1.0" encoding="utf-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:msxsl="urn:schemas-microsoft-com:xslt"
                xmlns:cml="https://joejcollins.github.io/CookML.xsd"
                exclude-result-prefixes="msxsl cml">
  <xsl:strip-space elements="*"/>
  <xsl:output method="xml" indent="yes"/>
  <!-- Use an explicit index subentry or the recipe title as its subentry. -->
  <xsl:template name="Index" match="cml:Index">
    <Index>
      <xsl:choose>
        <xsl:when test="cml:Sub">
          <xsl:value-of select="normalize-space(text()[1])"/>
          <Sub>
            <xsl:value-of select="cml:Sub"/>
          </Sub>
        </xsl:when>
        <xsl:otherwise>
          <xsl:value-of select="."/>
          <Sub>
            <xsl:value-of select="../@Title"/>
          </Sub>
        </xsl:otherwise>
      </xsl:choose>
    </Index>
  </xsl:template>
  <!--
	Expanding the staples is the first step because they use the utensils
  (which will be replaced with localized text) and because the staple
  tag will add other ingredients to the shopping lists.
	-->
  <!-- Couscous -->
  <xsl:template match="cml:Staple[@Name='couscous']">
    <xsl:variable name="Meals" select="../../@Meals" />
    In a
    <Utensil Name="pan" />
    place
    <Grocery Unit="g" Name="couscous">
      <xsl:attribute name="Quantity" >
        <xsl:value-of select="($Meals div 2) * 400"/>
      </xsl:attribute>
    </Grocery>
    pour on
    <Water Unit="ml" Name="boiling water">
      <xsl:attribute name="Quantity" >
        <xsl:value-of select="($Meals div 2) * 600"/>
      </xsl:attribute>
    </Water>,
    and cover, leave to stand for 10 minutes.
  </xsl:template>
  <!-- Noodles -->
  <xsl:template match="cml:Staple[@Name='noodles']">
    <xsl:variable name="Meals" select="../../@Meals" />
    In a
    <Utensil Name="pan" />
    place
    <Grocery Unit="g" Name="noodles">
      <xsl:attribute name="Quantity">
        <xsl:value-of select="($Meals div 2) * 400"/>
      </xsl:attribute>
    </Grocery>
    pour on
    <Water Unit="ml" Name="boiling water">
      <xsl:attribute name="Quantity">
        <xsl:value-of select="($Meals div 2) * 800"/>
      </xsl:attribute>
    </Water>,
    cover and simmer for 5 minutes, then drain.
  </xsl:template>
  <!-- Pasta Shapes -->
  <xsl:template match="cml:Staple[@Name='pasta shapes']">
    <xsl:variable name="Meals" select="../../@Meals" />
    In a
    <Utensil Name="pan" />
    place
    <Grocery Unit="g" Name="pasta shapes">
      <xsl:attribute name="Quantity" >
        <xsl:value-of select="($Meals div 2) * 400"/>
      </xsl:attribute>
    </Grocery>
    pour on
    <Water Unit="ml" Name="boiling water">
      <xsl:attribute name="Quantity" >
        <xsl:value-of select="($Meals div 2) * 800"/>
      </xsl:attribute>
    </Water>,
    cover and simmer for 12 minutes, then drain.
  </xsl:template>
  <!-- Rice White -->
  <xsl:template match="cml:Staple[@Name='rice white']">
    <xsl:variable name="Meals" select="../../@Meals" />
    In a
    <Utensil Name="pan" />
    place
    <Grocery Unit="g" Name="white rice">
      <xsl:attribute name="Quantity" >
        <xsl:value-of select="($Meals div 2) * 400"/>
      </xsl:attribute>
    </Grocery>
    pour on
    <Water Unit="ml" Name="cold water">
      <xsl:attribute name="Quantity" >
        <xsl:value-of select="($Meals div 2) * 800"/>
      </xsl:attribute>
    </Water>,
    bring to the boil then turn off, cover and stand for 25 minutes.
  </xsl:template>
  <!-- Brown Rice -->
  <xsl:template match="cml:Staple[@Name='rice brown']">
    <xsl:variable name="Meals" select="../../@Meals" />
    In a
    <Utensil Name="pan" />
    place
    <Grocery Unit="g" Name="brown rice">
      <xsl:attribute name="Quantity" >
        <xsl:value-of select="($Meals div 2) * 400"/>
      </xsl:attribute>
    </Grocery>
    pour on
    <Water Unit="ml" Name="cold water">
      <xsl:attribute name="Quantity" >
        <xsl:value-of select="($Meals div 2) * 800"/>
      </xsl:attribute>
    </Water>,
    bring to the boil then cover and simmer for 15 minutes,
    then leave to stand for 10 minutes.
  </xsl:template>
  <!-- Turmeric Rice -->
  <xsl:template match="cml:Staple[@Name='rice turmeric']">
    <xsl:variable name="Meals" select="../../@Meals" />
    In a
    <Utensil Name="pan" />
    place
    <Grocery Unit="g" Name="white rice">
      <xsl:attribute name="Quantity" >
        <xsl:value-of select="($Meals div 2) * 400"/>
      </xsl:attribute>
    </Grocery>,
    <Check Unit="tsp" Name="ground turmeric">
      <xsl:attribute name="Quantity">
        <xsl:value-of select="($Meals div 2) * 1"/>
      </xsl:attribute>
    </Check>
    and
    <Grocery Unit="g" Name="raisins">
      <xsl:attribute name="Quantity" >
        <xsl:value-of select="($Meals div 2) * 50"/>
      </xsl:attribute>
    </Grocery>
    pour on
    <Water Unit="ml" Name="cold water">
      <xsl:attribute name="Quantity" >
        <xsl:value-of select="($Meals div 2) * 800"/>
      </xsl:attribute>
    </Water>,
    bring to the boil then turn off, cover and stand for 25 minutes.
  </xsl:template>
  <!-- Spaghetti -->
  <xsl:template match="cml:Staple[@Name='spaghetti']">
    <xsl:variable name="Meals" select="../../@Meals" />
    In a
    <Utensil Name="pan" />
    place
    <Grocery Unit="g" Name="spaghetti">
      <xsl:attribute name="Quantity" >
        <xsl:value-of select="($Meals div 2) * 400"/>
      </xsl:attribute>
    </Grocery>
    pour on
    <Water Unit="ml" Name="boiling water">
      <xsl:attribute name="Quantity">
        <xsl:value-of select="($Meals div 2) * 800"/>
      </xsl:attribute>
    </Water> and continue boiling for 12 minutes then drain.
  </xsl:template>
  <!-- Baked Potatoes -->
  <xsl:template match="cml:Staple[@Name='baked potatoes']">
    <xsl:variable name="Meals" select="../../@Meals" />
    Bake
    <Vegetable Process="washed" Name="baking potatoes" Unit="g">
      <xsl:attribute name="Quantity" >
        <xsl:value-of select="($Meals div 2) * 1200"/>
      </xsl:attribute>
    </Vegetable>
    at
    <Temperature Level="high" /> for 40 minutes.
  </xsl:template>
  <!-- Mashed Potatoes -->
  <xsl:template match="cml:Staple[@Name='mashed potatoes']">
    <xsl:variable name="Meals" select="../../@Meals" />
    In a <Utensil Name="pan" /> place
    <Vegetable Process="washed" Name="potatoes" Unit="g">
      <xsl:attribute name="Quantity" >
        <xsl:value-of select="($Meals div 2) * 1200"/>
      </xsl:attribute>
    </Vegetable>
    bring to the boil and simmer for 20 minutes.
    Then mash with
    <Dairy Quantity="25" Unit="g" Name="butter" />
    and
    <Dairy Quantity="75" Unit="g" Name="milk" />.
  </xsl:template>
  <!-- New Potatoes -->
  <xsl:template match="cml:Staple[@Name='new potatoes']">
    <xsl:variable name="Meals" select="../../@Meals" />
    In a <Utensil Name="pan" /> place
    <Vegetable Process="washed" Name="new potatoes" Unit="g">
      <xsl:attribute name="Quantity" >
        <xsl:value-of select="($Meals div 2) * 1200"/>
      </xsl:attribute>
    </Vegetable>
    bring to the boil and simmer for 20 minutes.
  </xsl:template>
  <!-- Tagliatelle -->
  <xsl:template match="cml:Staple[@Name='tagliatelle']">
    <xsl:variable name="Meals" select="../../@Meals" />
    In a
    <Utensil Name="pan" />
    place
    <Grocery Unit="g" Name="tagliatelle">
      <xsl:attribute name="Quantity" >
        <xsl:value-of select="($Meals div 2) * 400"/>
      </xsl:attribute>
    </Grocery>
    pour on
    <Water Unit="ml" Name="boiling water">
      <xsl:attribute name="Quantity">
        <xsl:value-of select="($Meals div 2) * 800"/>
      </xsl:attribute>
    </Water> and continue boiling for 12 minutes then drain.
  </xsl:template>
  <!-- Tortellini -->
  <xsl:template match="cml:Staple[@Name='tortellini']">
    <xsl:variable name="Meals" select="../../@Meals" />
    In a
    <Utensil Name="pan" />
    place
    <Grocery Unit="g" Name="tortellini">
      <xsl:attribute name="Quantity" >
        <xsl:value-of select="($Meals div 2) * 400"/>
      </xsl:attribute>
    </Grocery>
    pour on
    <Water Unit="ml" Name="boiling water">
      <xsl:attribute name="Quantity">
        <xsl:value-of select="($Meals div 2) * 800"/>
      </xsl:attribute>
    </Water>
    boil for 5 minutes then drain.
  </xsl:template>
  <!--
  Remove source indentation after staples and keep the Stage boundary readable.
  -->
  <xsl:template match="text()[preceding-sibling::*[1][self::cml:Staple]]">
	  <xsl:text>      </xsl:text>
    <xsl:value-of select="normalize-space(.)"/>
    <xsl:if test="not(following-sibling::* or following-sibling::text()[normalize-space()])">
      <xsl:text>&#10;      </xsl:text>
    </xsl:if>
  </xsl:template>
  <!--
  Remove all the namespaces (to make it easier to read).  The namespace is
  really only there in the first place to get the editor to respond to the xsd.
  After this point there will be no editing by hand anyway.
	-->
  <xsl:template match="*">
    <!-- remove element prefix (if any) -->
    <xsl:element name="{local-name()}">
      <!-- process attributes -->
      <xsl:for-each select="@*">
        <!-- remove attribute prefix (if any) -->
        <xsl:attribute name="{local-name()}">
          <xsl:value-of select="."/>
        </xsl:attribute>
      </xsl:for-each>
      <xsl:apply-templates/>
    </xsl:element>
  </xsl:template>

</xsl:stylesheet>
