// Port of `elm/html`'s `Html` module.
//
// Elements take an optional labelled attribute list and positional children:
//
//   div([text("Hello!")])
//   div(attrs=[@attributes.class("box")], [text("Hello!")])
//
// Void elements (`br`, `hr`, `img`, `input`, ...) take attributes only.

///|
/// The core building block used to build up HTML. Here we create an `Html`
/// value with no attributes and one child:
///
/// ```mbt nocheck
/// let hello : Html[Msg] = div([text("Hello!")])
/// ```
pub type Html[Msg] = @virtual_dom.Node[Msg]

///|
/// Set attributes on your `Html`. Learn more in the `bobzhang/html/attributes`
/// package.
pub type Attribute[Msg] = @virtual_dom.Attribute[Msg]

///|
/// Just put plain text in the DOM. It will escape the string so that it
/// appears exactly as you specify: `text("Hello World!")`.
pub using @virtual_dom {text}

///|
/// General way to create HTML nodes. It is used to define all of the helper
/// functions in this package:
///
/// ```mbt nocheck
/// pub fn[Msg] div(
///   attrs~ : Array[Attribute[Msg]] = [],
///   children : Array[Html[Msg]],
/// ) -> Html[Msg] {
///   node("div", attrs~, children)
/// }
/// ```
///
/// Use it to create custom nodes not covered by the helpers. A `script` tag
/// becomes `p`, as in Elm.
pub fn[Msg] node(
  tag : String,
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node(tag, attrs, children)
}

///|
/// Transform the messages produced by some `Html`:
///
/// ```mbt nocheck
/// div([
///   map(view_button("Left"), _ => Left),
///   map(view_button("Right"), _ => Right),
/// ])
/// ```
///
/// Usually it is easier to just pass things in as arguments.
pub fn[A, B] map(html : Html[A], f : (A) -> B) -> Html[B] {
  html.map(f)
}
