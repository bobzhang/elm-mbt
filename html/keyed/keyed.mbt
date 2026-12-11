// Port of `elm/html`'s `Html.Keyed` module.
//
// A keyed node pairs every child with a unique string identifier, which lets
// the diffing algorithm reuse DOM nodes when items are added, removed or
// reordered (deleting items, inserting items, sorting a list, ...).

///|
using @html {type Html, type Attribute}

///|
/// Works just like `@html.node`, but every child is paired with a unique
/// identifier. Use it for lists of nodes that change over time.
pub fn[Msg] node(
  tag : String,
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[(String, Html[Msg])],
) -> Html[Msg] {
  @virtual_dom.keyed_node(tag, attrs, children)
}

///|
/// A keyed `ol`.
pub fn[Msg] ol(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[(String, Html[Msg])],
) -> Html[Msg] {
  node("ol", attrs~, children)
}

///|
/// A keyed `ul`.
pub fn[Msg] ul(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[(String, Html[Msg])],
) -> Html[Msg] {
  node("ul", attrs~, children)
}
