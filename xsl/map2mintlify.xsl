<?xml version="1.0" encoding="UTF-8" ?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:xs="http://www.w3.org/2001/XMLSchema"
                xmlns:map="http://www.w3.org/2005/xpath-functions/map"
                xmlns:js="js"
                xmlns:local="local"
                version="3.0"
                exclude-result-prefixes="xs map js local">

  <xsl:import href="json-output.xsl"/>

  <!-- Navigation element for top-level topics: pages, groups, or tabs -->
  <xsl:param name="mintlify.navigation" as="xs:string" select="'pages'"/>

  <xsl:template match="/">
    <xsl:apply-templates select="*"/>
  </xsl:template>

  <xsl:template match="*[contains-token(@class, 'map/map')]" as="map(*)">
    <xsl:variable name="topicrefs" select="*[contains-token(@class, 'map/topicref')]"/>
    <xsl:variable name="items" as="item()*">
      <xsl:choose>
        <xsl:when test="$mintlify.navigation = ('groups', 'tabs')">
          <xsl:apply-templates select="$topicrefs" mode="top-level"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:apply-templates select="$topicrefs"/>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <xsl:sequence select="map { $mintlify.navigation: array { $items } }"/>
  </xsl:template>

  <!-- Convert a page or group into a top-level group or tab, because groups and tabs can't have pages as siblings -->
  <xsl:template match="*[contains-token(@class, 'map/topicref')]" mode="top-level">
    <xsl:variable name="title" as="xs:string" select="normalize-space(local:title(.))"/>
    <xsl:variable name="id" as="xs:string?" select="local:id(.)"/>
    <xsl:variable name="content" as="item()*">
      <xsl:apply-templates select="."/>
    </xsl:variable>
    <xsl:choose>
      <xsl:when test="empty($content)"/>
      <xsl:when test="@scope = 'external' or (empty($id) and $title = '')">
        <xsl:apply-templates select="*[contains-token(@class, 'map/topicref')]" mode="#current"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:variable name="name" as="xs:string" select="($title[. ne ''], $id)[1]"/>
        <xsl:variable name="group" as="map(*)?" select="$content[. instance of map(*)]"/>
        <xsl:variable name="pages" as="item()*" select="if (exists($group)) then $group?pages?* else ()"/>
        <xsl:sequence select="
          if ($mintlify.navigation = 'tabs')
          then map { 'tab': $name, 'pages': array { $id, $pages } }
          else if (exists($group))
          then $group
          else map { 'group': $name, 'pages': array { $id } }"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template match="*[contains-token(@class, 'map/topicref')]
                        [@toc = 'no' or @processing-role = 'resource-only']"/>

  <xsl:template match="*[contains-token(@class, 'map/topicref')]
                        [empty(@toc) or @toc = 'yes']
                        [empty(@processing-role) or @processing-role = 'normal']">
    <xsl:variable name="items" select="*[contains-token(@class, 'map/topicref')]"/>
    <xsl:variable name="title" as="node()?" select="local:title(.)"/>
    <xsl:variable name="id" as="xs:string?" select="local:id(.)"/>
    <xsl:choose>
      <!-- FIXME: Mintlify requires a workaround for external pages in navigation, skipping for now -->
      <xsl:when test="@scope = 'external'">
        <xsl:apply-templates select="$items"/>
      </xsl:when>
      <xsl:when test="empty($id) and empty($title)">
        <xsl:apply-templates select="$items"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:variable name="profiles" as="attribute()*" select="@audience, @product, @platform, @otherprops"/>
        <xsl:choose>
          <xsl:when test="$items">
            <xsl:variable name="pages" as="item()*">
              <xsl:apply-templates select="$items"/>
            </xsl:variable>
            <xsl:sequence select="map:merge((
              map {
                'group': normalize-space($title),
                'pages': array {
                  $pages
                }
              },
              if (exists($id)) then map { 'root': $id } else ()
            ))"/>
          </xsl:when>
          <xsl:otherwise>
            <xsl:sequence select="$id"/>
          </xsl:otherwise>
        </xsl:choose>
        <!--
        <xsl:if test="$profiles">
          <js:entry name="customProps">
            <js:object>
              <js:entry name="profile">
                <js:object>
                  <xsl:for-each select="$profiles">
                    <js:entry name="{name()}">
                      <js:array>
                        <xsl:for-each select="tokenize(normalize-space())">
                          <js:string>
                            <xsl:value-of select="."/>
                          </js:string>
                        </xsl:for-each>
                      </js:array>
                    </js:entry>
                  </xsl:for-each>
                </js:object>
              </js:entry>
            </js:object>
          </js:entry>
        </xsl:if>
        -->
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:function name="local:title" as="node()?">
    <xsl:param name="topicref" as="element()"/>
    <xsl:sequence select="$topicref/(*[contains(@class, ' map/topicmeta ')]/*[contains(@class, ' topic/navtitle ')],
                                     @navtitle,
                                     *[contains(@class, ' map/topicmeta ')]/*[contains(@class, ' topic/linktext ') or contains(@class, ' map/linktext ')])[1]"/>
  </xsl:function>

  <!-- Page path without the file extension -->
  <xsl:function name="local:id" as="xs:string?">
    <xsl:param name="topicref" as="element()"/>
    <xsl:sequence select="$topicref/@href/replace(., '\.[^\.]+?$', '')"/>
  </xsl:function>

</xsl:stylesheet>
