// Port of elm/svg `Svg.Keyed`.

///|
/// Works just like `@svg.node`, but every child is paired with a unique
/// string key. Use it for lists of nodes that change (items added, removed
/// or reordered) so the DOM can be updated efficiently.
pub fn[Msg] node(
  tag : String,
  attrs~ : Array[@svg.Attribute[Msg]] = [],
  children : Array[(String, @svg.Svg[Msg])],
) -> @svg.Svg[Msg] {
  @virtual_dom.keyed_node(
    tag,
    attrs,
    children,
    namespace_uri=@virtual_dom.svg_namespace,
  )
}
