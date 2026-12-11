// Generated from elm/svg src/Svg.elm by gen_svg.py; edit the generator, not this file.

// Graphics elements

///|
/// The circle element is an SVG basic shape, used to create circles based
/// on a center point and a radius.
///
/// ```mbt nocheck
/// circle(attrs=[cx("60"), cy("60"), r("50")])
/// ```
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/circle)
pub fn[Msg] circle(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("circle", attrs, children)
}

///|
/// The SVG `<ellipse>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/ellipse)
pub fn[Msg] ellipse(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("ellipse", attrs, children)
}

///|
/// The SVG `<image>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/image)
pub fn[Msg] image(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("image", attrs, children)
}

///|
/// The SVG `<line>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/line)
pub fn[Msg] line(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("line", attrs, children)
}

///|
/// The SVG `<path>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/path)
pub fn[Msg] path(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("path", attrs, children)
}

///|
/// The SVG `<polygon>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/polygon)
pub fn[Msg] polygon(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("polygon", attrs, children)
}

///|
/// The polyline element is an SVG basic shape, used to create a series of
/// straight lines connecting several points. Typically a polyline is used to
/// create open shapes.
///
/// ```mbt nocheck
/// polyline(attrs=[fill("none"), stroke("black"), points("20,100 40,60 70,80 100,20")])
/// ```
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/polyline)
pub fn[Msg] polyline(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("polyline", attrs, children)
}

///|
/// The SVG `<rect>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/rect)
pub fn[Msg] rect(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("rect", attrs, children)
}

///|
/// The SVG `<use>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/use)
pub fn[Msg] use_(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("use", attrs, children)
}

// Animation elements

///|
/// The SVG `<animate>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/animate)
pub fn[Msg] animate(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("animate", attrs, children)
}

///|
/// The SVG `<animateColor>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/animateColor)
pub fn[Msg] animate_color(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("animateColor", attrs, children)
}

///|
/// The SVG `<animateMotion>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/animateMotion)
pub fn[Msg] animate_motion(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("animateMotion", attrs, children)
}

///|
/// The SVG `<animateTransform>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/animateTransform)
pub fn[Msg] animate_transform(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("animateTransform", attrs, children)
}

///|
/// The SVG `<mpath>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/mpath)
pub fn[Msg] mpath(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("mpath", attrs, children)
}

///|
/// The SVG `<set>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/set)
pub fn[Msg] set(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("set", attrs, children)
}

// Descriptive elements

///|
/// The SVG `<desc>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/desc)
pub fn[Msg] desc(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Svg[Msg]],
) -> Svg[Msg] {
  svg_node("desc", attrs, children)
}

///|
/// The SVG `<metadata>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/metadata)
pub fn[Msg] metadata(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Svg[Msg]],
) -> Svg[Msg] {
  svg_node("metadata", attrs, children)
}

///|
/// The SVG `<title>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/title)
pub fn[Msg] title(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Svg[Msg]],
) -> Svg[Msg] {
  svg_node("title", attrs, children)
}

// Containers

///|
/// The SVG Anchor Element defines a hyperlink.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/a)
pub fn[Msg] a(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Svg[Msg]],
) -> Svg[Msg] {
  svg_node("a", attrs, children)
}

///|
/// The SVG `<defs>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/defs)
pub fn[Msg] defs(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Svg[Msg]],
) -> Svg[Msg] {
  svg_node("defs", attrs, children)
}

///|
/// The SVG `<g>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/g)
pub fn[Msg] g(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Svg[Msg]],
) -> Svg[Msg] {
  svg_node("g", attrs, children)
}

///|
/// The SVG `<marker>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/marker)
pub fn[Msg] marker(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Svg[Msg]],
) -> Svg[Msg] {
  svg_node("marker", attrs, children)
}

///|
/// The SVG `<mask>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/mask)
pub fn[Msg] mask(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Svg[Msg]],
) -> Svg[Msg] {
  svg_node("mask", attrs, children)
}

///|
/// The SVG `<pattern>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/pattern)
pub fn[Msg] pattern(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Svg[Msg]],
) -> Svg[Msg] {
  svg_node("pattern", attrs, children)
}

///|
/// The SVG `<switch>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/switch)
pub fn[Msg] switch(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Svg[Msg]],
) -> Svg[Msg] {
  svg_node("switch", attrs, children)
}

///|
/// The SVG `<symbol>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/symbol)
pub fn[Msg] symbol(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Svg[Msg]],
) -> Svg[Msg] {
  svg_node("symbol", attrs, children)
}

// Text

///|
/// The SVG `<altGlyph>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/altGlyph)
pub fn[Msg] alt_glyph(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Svg[Msg]],
) -> Svg[Msg] {
  svg_node("altGlyph", attrs, children)
}

///|
/// The SVG `<altGlyphDef>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/altGlyphDef)
pub fn[Msg] alt_glyph_def(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Svg[Msg]],
) -> Svg[Msg] {
  svg_node("altGlyphDef", attrs, children)
}

///|
/// The SVG `<altGlyphItem>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/altGlyphItem)
pub fn[Msg] alt_glyph_item(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("altGlyphItem", attrs, children)
}

///|
/// The SVG `<glyph>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/glyph)
pub fn[Msg] glyph(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Svg[Msg]],
) -> Svg[Msg] {
  svg_node("glyph", attrs, children)
}

///|
/// The SVG `<glyphRef>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/glyphRef)
pub fn[Msg] glyph_ref(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("glyphRef", attrs, children)
}

///|
/// The SVG `<textPath>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/textPath)
pub fn[Msg] text_path(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Svg[Msg]],
) -> Svg[Msg] {
  svg_node("textPath", attrs, children)
}

///|
/// The SVG `<text>` element. Not to be confused with [text], which creates
/// a plain text node.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/text)
pub fn[Msg] text_(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Svg[Msg]],
) -> Svg[Msg] {
  svg_node("text", attrs, children)
}

///|
/// The SVG `<tref>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/tref)
pub fn[Msg] tref(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("tref", attrs, children)
}

///|
/// The SVG `<tspan>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/tspan)
pub fn[Msg] tspan(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Svg[Msg]],
) -> Svg[Msg] {
  svg_node("tspan", attrs, children)
}

// Fonts

///|
/// The SVG `<font>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/font)
pub fn[Msg] font(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Svg[Msg]],
) -> Svg[Msg] {
  svg_node("font", attrs, children)
}

// Gradients

///|
/// The SVG `<linearGradient>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/linearGradient)
pub fn[Msg] linear_gradient(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Svg[Msg]],
) -> Svg[Msg] {
  svg_node("linearGradient", attrs, children)
}

///|
/// The SVG `<radialGradient>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/radialGradient)
pub fn[Msg] radial_gradient(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Svg[Msg]],
) -> Svg[Msg] {
  svg_node("radialGradient", attrs, children)
}

///|
/// The SVG `<stop>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/stop)
pub fn[Msg] stop(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("stop", attrs, children)
}

// Filters

///|
/// The SVG `<feBlend>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/feBlend)
pub fn[Msg] fe_blend(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("feBlend", attrs, children)
}

///|
/// The SVG `<feColorMatrix>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/feColorMatrix)
pub fn[Msg] fe_color_matrix(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("feColorMatrix", attrs, children)
}

///|
/// The SVG `<feComponentTransfer>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/feComponentTransfer)
pub fn[Msg] fe_component_transfer(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Svg[Msg]],
) -> Svg[Msg] {
  svg_node("feComponentTransfer", attrs, children)
}

///|
/// The SVG `<feComposite>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/feComposite)
pub fn[Msg] fe_composite(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("feComposite", attrs, children)
}

///|
/// The SVG `<feConvolveMatrix>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/feConvolveMatrix)
pub fn[Msg] fe_convolve_matrix(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("feConvolveMatrix", attrs, children)
}

///|
/// The SVG `<feDiffuseLighting>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/feDiffuseLighting)
pub fn[Msg] fe_diffuse_lighting(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Svg[Msg]],
) -> Svg[Msg] {
  svg_node("feDiffuseLighting", attrs, children)
}

///|
/// The SVG `<feDisplacementMap>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/feDisplacementMap)
pub fn[Msg] fe_displacement_map(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("feDisplacementMap", attrs, children)
}

///|
/// The SVG `<feFlood>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/feFlood)
pub fn[Msg] fe_flood(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("feFlood", attrs, children)
}

///|
/// The SVG `<feFuncA>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/feFuncA)
pub fn[Msg] fe_func_a(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("feFuncA", attrs, children)
}

///|
/// The SVG `<feFuncB>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/feFuncB)
pub fn[Msg] fe_func_b(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("feFuncB", attrs, children)
}

///|
/// The SVG `<feFuncG>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/feFuncG)
pub fn[Msg] fe_func_g(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("feFuncG", attrs, children)
}

///|
/// The SVG `<feFuncR>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/feFuncR)
pub fn[Msg] fe_func_r(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("feFuncR", attrs, children)
}

///|
/// The SVG `<feGaussianBlur>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/feGaussianBlur)
pub fn[Msg] fe_gaussian_blur(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("feGaussianBlur", attrs, children)
}

///|
/// The SVG `<feImage>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/feImage)
pub fn[Msg] fe_image(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("feImage", attrs, children)
}

///|
/// The SVG `<feMerge>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/feMerge)
pub fn[Msg] fe_merge(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Svg[Msg]],
) -> Svg[Msg] {
  svg_node("feMerge", attrs, children)
}

///|
/// The SVG `<feMergeNode>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/feMergeNode)
pub fn[Msg] fe_merge_node(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("feMergeNode", attrs, children)
}

///|
/// The SVG `<feMorphology>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/feMorphology)
pub fn[Msg] fe_morphology(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("feMorphology", attrs, children)
}

///|
/// The SVG `<feOffset>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/feOffset)
pub fn[Msg] fe_offset(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("feOffset", attrs, children)
}

///|
/// The SVG `<feSpecularLighting>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/feSpecularLighting)
pub fn[Msg] fe_specular_lighting(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Svg[Msg]],
) -> Svg[Msg] {
  svg_node("feSpecularLighting", attrs, children)
}

///|
/// The SVG `<feTile>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/feTile)
pub fn[Msg] fe_tile(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("feTile", attrs, children)
}

///|
/// The SVG `<feTurbulence>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/feTurbulence)
pub fn[Msg] fe_turbulence(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("feTurbulence", attrs, children)
}

// Light source elements

///|
/// The SVG `<feDistantLight>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/feDistantLight)
pub fn[Msg] fe_distant_light(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("feDistantLight", attrs, children)
}

///|
/// The SVG `<fePointLight>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/fePointLight)
pub fn[Msg] fe_point_light(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("fePointLight", attrs, children)
}

///|
/// The SVG `<feSpotLight>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/feSpotLight)
pub fn[Msg] fe_spot_light(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("feSpotLight", attrs, children)
}

// Miscellaneous

///|
/// The SVG `<clipPath>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/clipPath)
pub fn[Msg] clip_path(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Svg[Msg]],
) -> Svg[Msg] {
  svg_node("clipPath", attrs, children)
}

///|
/// The SVG `<colorProfile>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/colorProfile)
pub fn[Msg] color_profile(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("colorProfile", attrs, children)
}

///|
/// The SVG `<cursor>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/cursor)
pub fn[Msg] cursor(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("cursor", attrs, children)
}

///|
/// The SVG `<filter>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/filter)
pub fn[Msg] filter(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Svg[Msg]],
) -> Svg[Msg] {
  svg_node("filter", attrs, children)
}

///|
/// The SVG `<style>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/style)
pub fn[Msg] style(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Svg[Msg]],
) -> Svg[Msg] {
  svg_node("style", attrs, children)
}

///|
/// The SVG `<view>` element.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/view)
pub fn[Msg] view(
  attrs~ : Array[Attribute[Msg]] = [],
  children~ : Array[Svg[Msg]] = [],
) -> Svg[Msg] {
  svg_node("view", attrs, children)
}
