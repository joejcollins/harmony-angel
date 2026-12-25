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
    <xsl:variable name="Meals" select="../../@meals"/>
    <xsl:text>
        In a </xsl:text>
    <utensil name="pan"/>
    <xsl:text> place
        </xsl:text>
    <grocery unit="g" name="couscous" quantity="{($Meals div 2) * 400}"/>
    <xsl:text>
        pour on
        </xsl:text>
    <water unit="ml" name="boiling water"
           quantity="{($Meals div 2) * 600}"/>
    <xsl:text>,
        and cover, leave to stand for 10 minutes.
      </xsl:text>
  </xsl:template>
  <!-- Noodles -->
  <xsl:template match="cml:staple[@name='noodles']">
    <xsl:variable name="Meals" select="../../@meals"/>
    <xsl:text>
        In a </xsl:text>
    <utensil name="pan"/>
    <xsl:text> place
        </xsl:text>
    <grocery unit="g" name="noodles" quantity="{($Meals div 2) * 400}"/>
    <xsl:text>
        pour on
        </xsl:text>
    <water unit="ml" name="boiling water"
           quantity="{($Meals div 2) * 800}"/>
    <xsl:text>,
        cover and simmer for 5 minutes, then drain.
      </xsl:text>
  </xsl:template>
  <!-- Pasta Shapes -->
  <xsl:template match="cml:staple[@name='pasta shapes']">
    <xsl:variable name="Meals" select="../../@meals"/>
    <xsl:text>
        In a </xsl:text>
    <utensil name="pan"/>
    <xsl:text> place
        </xsl:text>
    <grocery unit="g" name="pasta shapes"
             quantity="{($Meals div 2) * 400}"/>
    <xsl:text>
        pour on
        </xsl:text>
    <water unit="ml" name="boiling water"
           quantity="{($Meals div 2) * 800}"/>
    <xsl:text>,
        cover and simmer for 12 minutes, then drain.
      </xsl:text>
  </xsl:template>
  <!-- Rice White -->
  <xsl:template match="cml:staple[@name='rice white']">
    <xsl:variable name="Meals" select="../../@meals"/>
    <xsl:text>
        In a </xsl:text>
    <utensil name="pan"/>
    <xsl:text> place
        </xsl:text>
    <grocery unit="g" name="white rice"
             quantity="{($Meals div 2) * 400}"/>
    <xsl:text>
        pour on
        </xsl:text>
    <water unit="ml" name="cold water"
           quantity="{($Meals div 2) * 800}"/>
    <xsl:text>,
        bring to the boil then turn off, cover and stand for 25 minutes.
      </xsl:text>
  </xsl:template>
  <!-- Brown Rice -->
  <xsl:template match="cml:staple[@name='rice brown']">
    <xsl:variable name="Meals" select="../../@meals"/>
    <xsl:text>
        In a </xsl:text>
    <utensil name="pan"/>
    <xsl:text> place
        </xsl:text>
    <grocery unit="g" name="brown rice"
             quantity="{($Meals div 2) * 400}"/>
    <xsl:text>
        pour on
        </xsl:text>
    <water unit="ml" name="cold water"
           quantity="{($Meals div 2) * 800}"/>
    <xsl:text>,
        bring to the boil then cover and simmer for 15 minutes,
        then leave to stand for 10 minutes.
      </xsl:text>
  </xsl:template>
  <!-- Turmeric Rice -->
  <xsl:template match="cml:staple[@name='rice turmeric']">
    <xsl:variable name="Meals" select="../../@meals"/>
    <xsl:text>
        In a </xsl:text>
    <utensil name="pan"/>
    <xsl:text> place
        </xsl:text>
    <grocery unit="g" name="white rice" quantity="{($Meals div 2) * 400}"/>
    <xsl:text>
        </xsl:text>
    <check unit="tsp" name="ground turmeric"
           quantity="{($Meals div 2) * 1}"/>
    <xsl:text>
        and
        </xsl:text>
    <grocery unit="g" name="raisins" quantity="{($Meals div 2) * 50}"/>
    <xsl:text>
        pour on
        </xsl:text>
    <water unit="ml" name="cold water"
           quantity="{($Meals div 2) * 800}"/>
    <xsl:text>,
        bring to the boil then turn off, cover and stand for 25 minutes.
      </xsl:text>
  </xsl:template>
  <!-- Spaghetti -->
  <xsl:template match="cml:staple[@name='spaghetti']">
    <xsl:variable name="Meals" select="../../@meals"/>
    <xsl:text>
        In a </xsl:text>
    <utensil name="pan"/>
    <xsl:text> place
        </xsl:text>
    <grocery unit="g" name="spaghetti"
             quantity="{($Meals div 2) * 400}"/>
    <xsl:text>
        pour on
        </xsl:text>
    <water unit="ml" name="boiling water"
           quantity="{($Meals div 2) * 800}"/>
    <xsl:text>
        and continue boiling for 12 minutes then drain.
      </xsl:text>
  </xsl:template>
  <!-- Baked Potatoes -->
  <xsl:template match="cml:staple[@name='baked potatoes']">
    <xsl:variable name="Meals" select="../../@meals"/>
    <xsl:text>
        Bake
        </xsl:text>
    <vegetable process="washed" name="baking potatoes" unit="g"
               quantity="{($Meals div 2) * 1200}"/>
    <xsl:text>
        at </xsl:text>
    <temperature level="high"/>
    <xsl:text> for 40 minutes.
      </xsl:text>
  </xsl:template>
  <!-- Mashed Potatoes -->
  <xsl:template match="cml:staple[@name='mashed potatoes']">
    <xsl:variable name="Meals" select="../../@meals"/>
    <xsl:text>
        In a </xsl:text>
    <utensil name="pan"/>
    <xsl:text> place
        </xsl:text>
    <vegetable process="washed" name="potatoes" unit="g"
               quantity="{($Meals div 2) * 1200}"/>
    <xsl:text>
        bring to the boil and simmer for 20 minutes.
        Then mash with
        </xsl:text>
    <dairy quantity="25" unit="g" name="butter"/>
    <xsl:text>
        and
        </xsl:text>
    <dairy quantity="75" unit="g" name="milk"/>
    <xsl:text>.
      </xsl:text>
  </xsl:template>
  <!-- New Potatoes -->
  <xsl:template match="cml:staple[@name='new potatoes']">
    <xsl:variable name="Meals" select="../../@meals"/>
    <xsl:text>
        In a </xsl:text>
    <utensil name="pan"/>
    <xsl:text> place
        </xsl:text>
    <vegetable process="washed" name="new potatoes" unit="g"
               quantity="{($Meals div 2) * 1200}"/>
    <xsl:text>
        bring to the boil and simmer for 20 minutes.
      </xsl:text>
  </xsl:template>
  <!-- Tagliatelle -->
  <xsl:template match="cml:staple[@name='tagliatelle']">
    <xsl:variable name="Meals" select="../../@meals"/>
    <xsl:text>
        In a </xsl:text>
    <utensil name="pan"/>
    <xsl:text> place
        </xsl:text>
    <grocery unit="g" name="tagliatelle"
             quantity="{($Meals div 2) * 400}"/>
    <xsl:text>
        pour on
        </xsl:text>
    <water unit="ml" name="boiling water"
           quantity="{($Meals div 2) * 800}"/>
    <xsl:text>
        and continue boiling for 12 minutes then drain.
      </xsl:text>
  </xsl:template>
  <!-- Tortellini -->
  <xsl:template match="cml:staple[@name='tortellini']">
    <xsl:variable name="Meals" select="../../@meals"/>
    <xsl:text>
        In a </xsl:text>
    <utensil name="pan"/>
    <xsl:text> place
        </xsl:text>
    <grocery unit="g" name="tortellini"
             quantity="{($Meals div 2) * 400}"/>
    <xsl:text>
        pour on
        </xsl:text>
    <water unit="ml" name="boiling water"
           quantity="{($Meals div 2) * 800}"/>
    <xsl:text>
        boil for 5 minutes then drain.
      </xsl:text>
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
