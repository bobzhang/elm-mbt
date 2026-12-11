///|
/// The XML namespace of SVG elements.
pub let svg_namespace : String = "http://www.w3.org/2000/svg"

///|
/// A virtual DOM node that produces messages of type `Msg`.
///
/// Port of `VirtualDom.Node msg` from `elm/virtual-dom`. Build nodes with
/// [node], [keyed_node], [text] and the `lazy1`..`lazy8` functions; turn them into
/// something visible with [Node::to_string] (all backends) or
/// [Node::to_rabbita] (rabbita `Html`, diffed and patched by rabbita).
pub enum Node[Msg] {
  Text(String)
  Element(
    tag~ : String,
    namespace_uri~ : String?,
    attrs~ : Array[Attribute[Msg]],
    children~ : Array[Node[Msg]],
  )
  KeyedElement(
    tag~ : String,
    namespace_uri~ : String?,
    attrs~ : Array[Attribute[Msg]],
    children~ : Array[(String, Node[Msg])],
  )
  Lazy(key~ : Int32, render~ : () -> Node[Msg])
}

///|
/// Create a DOM node with a tag name, attributes and children.
///
/// Pass `namespace_uri` to create the element in an XML namespace (Elm's
/// `nodeNS`), e.g. [svg_namespace].
///
/// A `<script>` tag is turned into `<p>`, as in Elm, so views cannot inject
/// scripts.
pub fn[Msg] node(
  tag : String,
  attrs : Array[Attribute[Msg]],
  children : Array[Node[Msg]],
  namespace_uri? : String,
) -> Node[Msg] {
  Element(tag=no_script(tag), namespace_uri~, attrs~, children~)
}

///|
/// Like [node], but every child is paired with a unique string key, which
/// lets the diffing algorithm reuse DOM nodes when children are added,
/// removed or reordered (Elm's `keyedNode` / `keyedNodeNS`).
pub fn[Msg] keyed_node(
  tag : String,
  attrs : Array[Attribute[Msg]],
  children : Array[(String, Node[Msg])],
  namespace_uri? : String,
) -> Node[Msg] {
  KeyedElement(tag=no_script(tag), namespace_uri~, attrs~, children~)
}

///|
/// A plain text node.
pub fn[Msg] text(content : String) -> Node[Msg] {
  Text(content)
}

///|
/// Transform the messages produced by a node (Elm's `VirtualDom.map`).
///
/// Lazy nodes stay lazy: the mapping is applied when they are rendered.
pub fn[A, B] Node::map(self : Node[A], f : (A) -> B) -> Node[B] {
  match self {
    Text(s) => Text(s)
    Element(tag~, namespace_uri~, attrs~, children~) =>
      Element(
        tag~,
        namespace_uri~,
        attrs=attrs.map(a => a.map(f)),
        children=children.map(c => c.map(f)),
      )
    KeyedElement(tag~, namespace_uri~, attrs~, children~) =>
      KeyedElement(
        tag~,
        namespace_uri~,
        attrs=attrs.map(a => a.map(f)),
        children=children.map(kv => (kv.0, kv.1.map(f))),
      )
    Lazy(key~, render~) => Lazy(key~, render=() => render().map(f))
  }
}

///|
/// Turn `<script>` into `<p>` (Elm's `_VirtualDom_noScript`).
fn no_script(tag : String) -> String {
  if tag == "script" {
    "p"
  } else {
    tag
  }
}
