<?xml version="1.0" encoding="UTF-8" ?>
<xsl:stylesheet version="3.0"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:xs="http://www.w3.org/2001/XMLSchema"
                xmlns:ditamsg="http://dita-ot.sourceforge.net/ns/200704/ditamsg"
                xmlns:related-links="http://dita-ot.sourceforge.net/ns/200709/related-links"
                xmlns:dita-ot="http://dita-ot.sourceforge.net/ns/201007/dita-ot"
                xmlns:js="js"
                xmlns:util="util"
                xmlns:ast="com.elovirta.dita.markdown"
                exclude-result-prefixes="xs js util ast ditamsg related-links dita-ot">

  <xsl:import href="plugin:org.lwdita:xsl/dita2mdx.xsl"/>

  <xsl:template name="ast-attibutes"/>

  <xsl:variable name="codeblock-languge-prefix" as="xs:string?" select="'syntax-'"/>

  <xsl:template match="*" mode="chapterHead">
    <xsl:call-template name="getMeta"/>
  </xsl:template>

  <xsl:template name="getMeta">
    <xsl:variable name="fields" as="element()*">
      <xsl:call-template name="get-value">
        <xsl:with-param name="values" select="*[contains(@class, ' topic/title ')]"/>
      </xsl:call-template>
      <xsl:for-each select="*[contains(@class, ' topic/prolog ')] | /dita/*[1]/*[contains(@class, ' topic/prolog ')]">
        <xsl:call-template name="get-value">
          <xsl:with-param name="values" select="*[contains(@class, ' topic/author ')]"/>
        </xsl:call-template>
        <xsl:call-template name="get-value">
          <xsl:with-param name="values" select="*[contains(@class, ' topic/source ')]"/>
        </xsl:call-template>
        <xsl:call-template name="get-value">
          <xsl:with-param name="values" select="*[contains(@class, ' topic/publisher ')]"/>
        </xsl:call-template>
        <xsl:call-template name="get-value">
          <xsl:with-param name="values" select="*[contains(@class, ' topic/permissions ')]/@view"/>
          <xsl:with-param name="key" select="'permissions'"/>
        </xsl:call-template>
        <xsl:for-each select="*[contains(@class, ' topic/metadata ')]">
          <xsl:call-template name="get-value">
            <xsl:with-param name="values" select="*[contains(@class, ' topic/audience ')]"/>
          </xsl:call-template>
          <xsl:call-template name="get-value">
            <xsl:with-param name="values" select="*[contains(@class, ' topic/category ')]"/>
          </xsl:call-template>
          <xsl:call-template name="get-value">
            <xsl:with-param name="values" select="*[contains(@class, ' topic/keywords ')]/*[contains(@class, ' topic/keyword ')]"/>
          </xsl:call-template>
        </xsl:for-each>
        <xsl:call-template name="get-value">
          <xsl:with-param name="values" select="*[contains(@class, ' topic/resourceid ')]/@appid"/>
          <xsl:with-param name="key" select="'resourceid'"/>
        </xsl:call-template>
      </xsl:for-each>
    </xsl:variable>
    <xsl:if test="exists($fields)">
      <head>
        <map>
          <xsl:copy-of select="$fields"/>
        </map>
      </head>
    </xsl:if>
  </xsl:template>

  <xsl:template match="*[contains(@class, ' topic/topic ')]/*[contains(@class, ' topic/title ')]">
    <xsl:param name="headinglevel" as="xs:integer">
      <xsl:choose>
        <xsl:when test="count(ancestor::*[contains(@class, ' topic/topic ')]) > 6">6</xsl:when>
        <xsl:otherwise><xsl:sequence select="count(ancestor::*[contains(@class, ' topic/topic ')])"/></xsl:otherwise>
      </xsl:choose>
    </xsl:param>
    <xsl:if test="$headinglevel gt 1">
      <header level="{$headinglevel}">
        <xsl:call-template name="commonattributes">
<!--          <xsl:with-param name="default-output-class">-->
<!--            <xsl:if test="$headinglevel eq 1 and name(..) ne 'topic'">-->
<!--              <xsl:value-of select="name(..)"/>-->
<!--            </xsl:if>-->
<!--          </xsl:with-param>-->
        </xsl:call-template>
        <xsl:attribute name="id" select="../@id"/>
        <xsl:apply-templates/>
      </header>
    </xsl:if>
  </xsl:template>

  <xsl:template match="*[@audience | @product | @platform | @otherprops]" priority="1000">
    <xsl:param name="profile" as="xs:boolean" select="true()" tunnel="yes"/>
    <xsl:variable name="content" as="node()*">
      <xsl:next-match/>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="$profile">
        <xsl:variable name="props" as="element(prop)+">
          <xsl:for-each select="@audience | @product | @platform | @otherprops">
            <prop name="{name()}">
              <js:array>
                <xsl:for-each select="tokenize(normalize-space(.), '\s+')">
                  <js:string>
                    <xsl:value-of select="."/>
                  </js:string>
                </xsl:for-each>
              </js:array>
            </prop>
          </xsl:for-each>
        </xsl:variable>
        <xsl:call-template name="add-profile">
          <xsl:with-param name="content" select="$content"/>
          <xsl:with-param name="props" select="$props"/>
        </xsl:call-template>
      </xsl:when>
      <xsl:otherwise>
        <xsl:sequence select="$content"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- Wrap content in a Profile component. Elements whose parent only allows
       specific children, such as list items, get the component inside them. -->
  <xsl:template name="add-profile">
    <xsl:param name="content" as="node()*"/>
    <xsl:param name="props" as="element(prop)+"/>
    <xsl:choose>
      <xsl:when test="empty($content)"/>
      <xsl:when test="exists($content[util:is-structural(.)])">
        <xsl:apply-templates select="$content" mode="add-profile">
          <xsl:with-param name="props" select="$props"/>
        </xsl:apply-templates>
      </xsl:when>
      <xsl:otherwise>
        <component name="Profile">
          <xsl:if test="every $node in $content satisfies not(ast:is-block($node))">
            <xsl:attribute name="inline" select="'true'"/>
          </xsl:if>
          <xsl:copy-of select="$props"/>
          <xsl:copy-of select="$content"/>
        </component>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template match="node()" mode="add-profile">
    <xsl:copy-of select="."/>
  </xsl:template>

  <xsl:template match="*[util:is-structural(.)]" mode="add-profile">
    <xsl:param name="props" as="element(prop)+"/>
    <xsl:copy>
      <xsl:copy-of select="@* | prop | head"/>
      <xsl:call-template name="add-profile">
        <xsl:with-param name="content" select="node() except (prop | head)"/>
        <xsl:with-param name="props" select="$props"/>
      </xsl:call-template>
    </xsl:copy>
  </xsl:template>

  <xsl:function name="util:is-structural" as="xs:boolean">
    <xsl:param name="node" as="node()"/>
    <xsl:sequence select="exists($node/(self::pandoc | self::header | self::li | self::dlentry | self::dt | self::dd |
                                        self::thead | self::tbody | self::tr | self::tablecell |
                                        self::component[@name = ('Step', 'dt', 'dd')]))"/>
  </xsl:function>

  <xsl:template match="*[contains(@class, ' topic/note ')]" name="topic.note">
    <xsl:variable name="type" as="xs:string" select="(@type, 'note')[1]"/>
    <xsl:variable name="component" as="xs:string" select="util:note-component($type)"/>
    <component name="{$component}">
      <xsl:if test="lower-case($component) ne $type">
        <strong>
          <xsl:choose>
            <xsl:when test="$type = 'other'">
              <xsl:value-of select="(@othertype, $type)[1]"/>
            </xsl:when>
            <xsl:otherwise>
              <xsl:call-template name="getVariable">
                <xsl:with-param name="id" select="util:capitalize($type)"/>
              </xsl:call-template>
            </xsl:otherwise>
          </xsl:choose>
          <xsl:call-template name="getVariable">
            <xsl:with-param name="id" select="'ColonSymbol'"/>
          </xsl:call-template>
        </strong>
        <xsl:text> </xsl:text>
      </xsl:if>
      <xsl:apply-templates/>
    </component>
  </xsl:template>

  <!-- Closest Mintlify callout component for a DITA note type -->
  <xsl:function name="util:note-component" as="xs:string">
    <xsl:param name="type" as="xs:string"/>
    <xsl:choose>
      <xsl:when test="$type = ('tip', 'fastpath')">Tip</xsl:when>
      <xsl:when test="$type = ('important', 'notice')">Info</xsl:when>
      <xsl:when test="$type = ('attention', 'caution', 'restriction', 'trouble', 'warning')">Warning</xsl:when>
      <xsl:when test="$type = 'danger'">Danger</xsl:when>
      <xsl:otherwise>Note</xsl:otherwise>
    </xsl:choose>
  </xsl:function>

  <xsl:template match="*[contains(@class, ' topic/pre ')]" name="topic.pre">
    <xsl:apply-templates select="*[contains(@class, ' ditaot-d/ditaval-startprop ')]" mode="out-of-line"/>
    <xsl:call-template name="spec-title-nospace"/>
    <codeblock>
      <xsl:attribute name="xml:space">preserve</xsl:attribute>
      <xsl:call-template name="commonattributes"/>
      <xsl:call-template name="setscale"/>
      <xsl:call-template name="setidaname"/>
      <xsl:apply-templates mode="text-only"/>
    </codeblock>
    <xsl:apply-templates select="*[contains(@class, ' ditaot-d/ditaval-endprop ')]" mode="out-of-line"/>
  </xsl:template>

  <!-- definition list -->

  <!-- MDX doesn't support Markdown definition lists, use HTML elements -->
  <xsl:template match="*[contains(@class, ' topic/dl ')]" name="topic.dl">
    <xsl:apply-templates select="*[contains(@class, ' ditaot-d/ditaval-startprop ')]" mode="out-of-line"/>
    <component name="dl">
      <xsl:apply-templates select="@id" mode="id-prop"/>
      <xsl:apply-templates select="*[contains(@class, ' topic/dlhead ') or contains(@class, ' topic/dlentry ')]"/>
    </component>
    <xsl:apply-templates select="*[contains(@class, ' ditaot-d/ditaval-endprop ')]" mode="out-of-line"/>
  </xsl:template>

  <xsl:template match="*[contains(@class, ' topic/dlhead ')]" name="topic.dlhead">
    <xsl:apply-templates select="*[contains(@class, ' topic/dthd ') or contains(@class, ' topic/ddhd ')]"/>
  </xsl:template>

  <xsl:template match="*[contains(@class, ' topic/dlentry ')]" name="topic.dlentry">
    <xsl:apply-templates select="*[contains(@class, ' topic/dt ') or contains(@class, ' topic/dd ')]"/>
  </xsl:template>

  <xsl:template match="*[contains(@class, ' topic/dt ')]" name="topic.dt">
    <component name="dt" inline="true">
      <xsl:apply-templates select="@id" mode="id-prop"/>
      <xsl:if test="exists(../@id) and empty(preceding-sibling::*[contains(@class, ' topic/dt ')])">
        <component name="a" inline="true">
          <xsl:apply-templates select="../@id" mode="id-prop"/>
        </component>
      </xsl:if>
      <xsl:apply-templates select="../*[contains(@class, ' ditaot-d/ditaval-startprop ')]" mode="out-of-line"/>
      <xsl:choose>
        <xsl:when test="@keyref and @href">
          <link>
            <xsl:apply-templates select="." mode="add-linking-attributes"/>
            <xsl:apply-templates/>
          </link>
        </xsl:when>
        <xsl:otherwise>
          <xsl:apply-templates/>
        </xsl:otherwise>
      </xsl:choose>
      <xsl:apply-templates select="../*[contains(@class, ' ditaot-d/ditaval-endprop ')]" mode="out-of-line"/>
    </component>
  </xsl:template>

  <xsl:template match="*[contains(@class, ' topic/dd ')]" name="topic.dd">
    <component name="dd">
      <xsl:apply-templates select="@id" mode="id-prop"/>
      <xsl:apply-templates select="../*[contains(@class, ' ditaot-d/ditaval-startprop ')]" mode="out-of-line"/>
      <xsl:apply-templates/>
      <xsl:apply-templates select="../*[contains(@class, ' ditaot-d/ditaval-endprop ')]" mode="out-of-line"/>
    </component>
  </xsl:template>

  <xsl:template match="*[contains(@class, ' topic/dthd ')]" name="topic.dthd">
    <component name="dt" inline="true">
      <xsl:apply-templates select="@id" mode="id-prop"/>
      <strong>
        <xsl:apply-templates/>
      </strong>
    </component>
  </xsl:template>

  <xsl:template match="*[contains(@class, ' topic/ddhd ')]" name="topic.ddhd">
    <component name="dd">
      <xsl:apply-templates select="@id" mode="id-prop"/>
      <strong>
        <xsl:apply-templates/>
      </strong>
    </component>
  </xsl:template>

  <xsl:template match="@id" mode="id-prop">
    <prop name="id" value="{.}"/>
  </xsl:template>

  <!-- task -->

  <xsl:template match="*[contains-token(@class, 'task/steps')]" name="task.steps">
    <xsl:apply-templates select="." mode="generate-task-label">
      <xsl:with-param name="use-label">
        <xsl:call-template name="getVariable">
          <xsl:with-param name="id" select="'task_procedure'"/>
        </xsl:call-template>
      </xsl:with-param>
    </xsl:apply-templates>
    <component name="Steps">
      <xsl:apply-templates/>
    </component>
  </xsl:template>

  <xsl:template match="*[contains-token(@class, 'task/steps')]/*[contains-token(@class, 'task/step')]" >
    <component name="Step">
      <xsl:call-template name="commonattributes"/>
      <xsl:call-template name="setidaname"/>
      <prop name="title">
        <xsl:variable name="ast" as="item()*">
          <xsl:apply-templates select="*[contains-token(@class, 'task/cmd')]">
            <xsl:with-param name="profile" select="false()" tunnel="yes"/>
          </xsl:apply-templates>
        </xsl:variable>
        <xsl:variable name="title" as="xs:string">
          <xsl:value-of>
            <!-- TODO: only allow strong, emph, or code -->
            <xsl:apply-templates select="$ast" mode="ast"/>
          </xsl:value-of>
        </xsl:variable>
        <xsl:attribute name="value" select="normalize-space($title)"/>
      </prop>
      <xsl:apply-templates select="* except *[contains-token(@class, 'task/cmd')]"/>
    </component>
  </xsl:template>

  <!-- utils -->

  <xsl:function name="util:capitalize" as="xs:string">
    <xsl:param name="text" as="xs:string"/>
    <xsl:value-of select="concat(upper-case(substring($text, 1, 1)),
                                 substring($text, 2))"/>
  </xsl:function>

</xsl:stylesheet>
