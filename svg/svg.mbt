// Port of elm/svg `Svg`: SVG nodes rendered with virtual DOM diffing.
//
// Every element takes an optional labelled attribute list and its children:
//
//   svg(attrs=[width("120"), height("120"), view_box("0 0 120 120")], [
//     rect(attrs=[x("10"), y("10"), width("100"), height("100"), rx("15")]),
//     circle(attrs=[cx("50"), cy("50"), r("50")]),
//   ])
//
// Shapes, gradient stops, filter primitives and animation elements rarely
// have children, so their `children` is optional and labelled too.

///|
/// The core building block to create SVG (Elm's `Svg msg`). It is the same
/// type as an HTML node, so SVG can be embedded in HTML and vice versa.
pub type Svg[Msg] = @virtual_dom.Node[Msg]

///|
/// Attributes, properties, styles and event listeners of SVG nodes.
pub type Attribute[Msg] = @virtual_dom.Attribute[Msg]

///|
/// A plain text node, no tags at all.
///
/// Not to be confused with [text_], which produces the SVG `<text>` tag.
pub using @virtual_dom {text}

///|
/// Create any SVG node, in the SVG namespace:
///
/// ```mbt nocheck
/// fn[Msg] my_rect(attrs : Array[Attribute[Msg]]) -> Svg[Msg] {
///   node("rect", attrs~, [])
/// }
/// ```
pub fn[Msg] node(
  tag : String,
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Svg[Msg]],
) -> Svg[Msg] {
  svg_node(tag, attrs, children)
}

///|
/// Transform the messages produced by some `Svg` (same as [Svg::map]).
pub fn[A, B] map(node : Svg[A], f : (A) -> B) -> Svg[B] {
  node.map(f)
}

///|
fn[Msg] svg_node(
  tag : String,
  attrs : Array[Attribute[Msg]],
  children : Array[Svg[Msg]],
) -> Svg[Msg] {
  @virtual_dom.node(
    tag,
    attrs,
    children,
    namespace_uri=@virtual_dom.svg_namespace,
  )
}

///|
/// The root `<svg>` node for any SVG scene. It is an HTML node too, so it
/// can be placed directly in an HTML view. A rounded rectangle:
///
/// ```mbt nocheck
/// svg(attrs=[width("120"), height("120"), view_box("0 0 120 120")], [
///   rect(attrs=[x("10"), y("10"), width("100"), height("100"), rx("15"), ry("15")]),
/// ])
/// ```
pub fn[Msg] svg(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Svg[Msg]],
) -> Svg[Msg] {
  svg_node("svg", attrs, children)
}

///|
/// Embed HTML content inside SVG.
///
/// [MDN](https://developer.mozilla.org/en-US/docs/Web/SVG/Element/foreignObject)
pub fn[Msg] foreign_object(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[@virtual_dom.Node[Msg]],
) -> Svg[Msg] {
  svg_node("foreignObject", attrs, children)
}
