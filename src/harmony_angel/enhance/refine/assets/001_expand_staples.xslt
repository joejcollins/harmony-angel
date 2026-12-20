<?xml version="1.0" encoding="utf-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:msxsl="urn:schemas-microsoft-com:xslt"
                xmlns:cml="https://joejcollins.github.io/CookML.xsd"
                exclude-result-prefixes="msxsl cml">
  <xsl:strip-space elements="*"/>
  <xsl:output method="xml" indent="yes"/>
  <!-- Use an explicit index subentry or the recipe title as its subentry. -->
  <xsl:template name="Index" match="cml:index">
    <index>
      <xsl:choose>
        <xsl:when test="cml:sub">
          <xsl:value-of select="normalize-space(text()[1])"/>
          <sub>
            <xsl:value-of select="cml:sub"/>
          </sub>
        </xsl:when>
        <xsl:otherwise>
          <xsl:value-of select="."/>
          <sub>
            <xsl:value-of select="../@title"/>
          </sub>
        </xsl:otherwise>
      </xsl:choose>
    </index>
  </xsl:template>
  <!--
	Expanding the staples is the first step because they use the utensils
  (which will be replaced with localized text) and because the staple
  tag will add other ingredients to the shopping lists.
	-->
  <!-- Couscous -->
  <xsl:template match="cml:staple[@name='couscous']">
    <xsl:variable name="Meals" select="../../@meals" />
    In a
    <utensil name="pan" />
    place
    <grocery unit="g" name="couscous">
      <xsl:attribute name="quantity" >
        <xsl:value-of select="($Meals div 2) * 400"/>
      </xsl:attribute>
    </grocery>
    pour on
    <water unit="ml" name="boiling water">
      <xsl:attribute name="quantity" >
        <xsl:value-of select="($Meals div 2) * 600"/>
      </xsl:attribute>
    </water>,
    and cover, leave to stand for 10 minutes.
  </xsl:template>
  <!-- Noodles -->
  <xsl:template match="cml:staple[@name='noodles']">
    <xsl:variable name="Meals" select="../../@meals" />
    In a
    <utensil name="pan" />
    place
    <grocery unit="g" name="noodles">
      <xsl:attribute name="quantity">
        <xsl:value-of select="($Meals div 2) * 400"/>
      </xsl:attribute>
    </grocery>
    pour on
    <water unit="ml" name="boiling water">
      <xsl:attribute name="quantity">
        <xsl:value-of select="($Meals div 2) * 800"/>
      </xsl:attribute>
    </water>,
    cover and simmer for 5 minutes, then drain.
  </xsl:template>
  <!-- Pasta Shapes -->
  <xsl:template match="cml:staple[@name='pasta shapes']">
    <xsl:variable name="Meals" select="../../@meals" />
    In a
    <utensil name="pan" />
    place
    <grocery unit="g" name="pasta shapes">
      <xsl:attribute name="quantity" >
        <xsl:value-of select="($Meals div 2) * 400"/>
      </xsl:attribute>
    </grocery>
    pour on
    <water unit="ml" name="boiling water">
      <xsl:attribute name="quantity" >
        <xsl:value-of select="($Meals div 2) * 800"/>
      </xsl:attribute>
    </water>,
    cover and simmer for 12 minutes, then drain.
  </xsl:template>
  <!-- Rice White -->
  <xsl:template match="cml:staple[@name='rice white']">
    <xsl:variable name="Meals" select="../../@meals" />
    In a
    <utensil name="pan" />
    place
    <grocery unit="g" name="white rice">
      <xsl:attribute name="quantity" >
        <xsl:value-of select="($Meals div 2) * 400"/>
      </xsl:attribute>
    </grocery>
    pour on
    <water unit="ml" name="cold water">
      <xsl:attribute name="quantity" >
        <xsl:value-of select="($Meals div 2) * 800"/>
      </xsl:attribute>
    </water>,
    bring to the boil then turn off, cover and stand for 25 minutes.
  </xsl:template>
  <!-- Brown Rice -->
  <xsl:template match="cml:staple[@name='rice brown']">
    <xsl:variable name="Meals" select="../../@meals" />
    In a
    <utensil name="pan" />
    place
    <grocery unit="g" name="brown rice">
      <xsl:attribute name="quantity" >
        <xsl:value-of select="($Meals div 2) * 400"/>
      </xsl:attribute>
    </grocery>
    pour on
    <water unit="ml" name="cold water">
      <xsl:attribute name="quantity" >
        <xsl:value-of select="($Meals div 2) * 800"/>
      </xsl:attribute>
    </water>,
    bring to the boil then cover and simmer for 15 minutes,
    then leave to stand for 10 minutes.
  </xsl:template>
  <!-- Turmeric Rice -->
  <xsl:template match="cml:staple[@name='rice turmeric']">
    <xsl:variable name="Meals" select="../../@meals" />
    In a
    <utensil name="pan" />
    place
    <grocery unit="g" name="white rice">
      <xsl:attribute name="quantity" >
        <xsl:value-of select="($Meals div 2) * 400"/>
      </xsl:attribute>
    </grocery>,
    <check unit="tsp" name="ground turmeric">
      <xsl:attribute name="quantity">
        <xsl:value-of select="($Meals div 2) * 1"/>
      </xsl:attribute>
    </check>
    and
    <grocery unit="g" name="raisins">
      <xsl:attribute name="quantity" >
        <xsl:value-of select="($Meals div 2) * 50"/>
      </xsl:attribute>
    </grocery>
    pour on
    <water unit="ml" name="cold water">
      <xsl:attribute name="quantity" >
        <xsl:value-of select="($Meals div 2) * 800"/>
      </xsl:attribute>
    </water>,
    bring to the boil then turn off, cover and stand for 25 minutes.
  </xsl:template>
  <!-- Spaghetti -->
  <xsl:template match="cml:staple[@name='spaghetti']">
    <xsl:variable name="Meals" select="../../@meals" />
    In a
    <utensil name="pan" />
    place
    <grocery unit="g" name="spaghetti">
      <xsl:attribute name="quantity" >
        <xsl:value-of select="($Meals div 2) * 400"/>
      </xsl:attribute>
    </grocery>
    pour on
    <water unit="ml" name="boiling water">
      <xsl:attribute name="quantity">
        <xsl:value-of select="($Meals div 2) * 800"/>
      </xsl:attribute>
    </water> and continue boiling for 12 minutes then drain.
  </xsl:template>
  <!-- Baked Potatoes -->
  <xsl:template match="cml:staple[@name='baked potatoes']">
    <xsl:variable name="Meals" select="../../@meals" />
    Bake
    <vegetable process="washed" name="baking potatoes" unit="g">
      <xsl:attribute name="quantity" >
        <xsl:value-of select="($Meals div 2) * 1200"/>
      </xsl:attribute>
    </vegetable>
    at
    <temperature level="high" /> for 40 minutes.
  </xsl:template>
  <!-- Mashed Potatoes -->
  <xsl:template match="cml:staple[@name='mashed potatoes']">
    <xsl:variable name="Meals" select="../../@meals" />
    In a <utensil name="pan" /> place
    <vegetable process="washed" name="potatoes" unit="g">
      <xsl:attribute name="quantity" >
        <xsl:value-of select="($Meals div 2) * 1200"/>
      </xsl:attribute>
    </vegetable>
    bring to the boil and simmer for 20 minutes.
    Then mash with
    <dairy quantity="25" unit="g" name="butter" />
    and
    <dairy quantity="75" unit="g" name="milk" />.
  </xsl:template>
  <!-- New Potatoes -->
  <xsl:template match="cml:staple[@name='new potatoes']">
    <xsl:variable name="Meals" select="../../@meals" />
    In a <utensil name="pan" /> place
    <vegetable process="washed" name="new potatoes" unit="g">
      <xsl:attribute name="quantity" >
        <xsl:value-of select="($Meals div 2) * 1200"/>
      </xsl:attribute>
    </vegetable>
    bring to the boil and simmer for 20 minutes.
  </xsl:template>
  <!-- Tagliatelle -->
  <xsl:template match="cml:staple[@name='tagliatelle']">
    <xsl:variable name="Meals" select="../../@meals" />
    In a
    <utensil name="pan" />
    place
    <grocery unit="g" name="tagliatelle">
      <xsl:attribute name="quantity" >
        <xsl:value-of select="($Meals div 2) * 400"/>
      </xsl:attribute>
    </grocery>
    pour on
    <water unit="ml" name="boiling water">
      <xsl:attribute name="quantity">
        <xsl:value-of select="($Meals div 2) * 800"/>
      </xsl:attribute>
    </water> and continue boiling for 12 minutes then drain.
  </xsl:template>
  <!-- Tortellini -->
  <xsl:template match="cml:staple[@name='tortellini']">
    <xsl:variable name="Meals" select="../../@meals" />
    In a
    <utensil name="pan" />
    place
    <grocery unit="g" name="tortellini">
      <xsl:attribute name="quantity" >
        <xsl:value-of select="($Meals div 2) * 400"/>
      </xsl:attribute>
    </grocery>
    pour on
    <water unit="ml" name="boiling water">
      <xsl:attribute name="quantity">
        <xsl:value-of select="($Meals div 2) * 800"/>
      </xsl:attribute>
    </water>
    boil for 5 minutes then drain.
  </xsl:template>
  <!--
  Remove source indentation after staples and keep the Stage boundary readable.
  -->
  <xsl:template match="text()[preceding-sibling::*[1][self::cml:staple]]">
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
