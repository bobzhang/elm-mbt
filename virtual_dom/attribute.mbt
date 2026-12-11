///|
/// An attribute, property, style or event listener of a [Node].
///
/// Port of `VirtualDom.Attribute msg`.
pub enum Attribute[Msg] {
  /// An HTML/SVG attribute, set with `setAttribute`.
  Attr(String, String)
  /// A namespaced attribute, set with `setAttributeNS`.
  AttrNS(namespace_uri~ : String, String, String)
  /// A JavaScript property, set with `element[key] = value`.
  Property(String, Json)
  /// A single CSS declaration.
  Style(String, String)
  /// An event listener.
  On(String, Handler[Msg])
}

///|
/// What an event listener does with an event (Elm's `VirtualDom.Handler`).
///
/// Every decoder receives the event object as a [Value] and returns `None`
/// when it cannot decode it, in which case no message is produced (like a
/// failing `Json.Decoder` in Elm).
pub(all) enum Handler[Msg] {
  /// Produce a message.
  Normal((Value) -> Msg?)
  /// Produce a message and decide whether to call `stopPropagation`.
  MayStopPropagation((Value) -> (Msg, Bool)?)
  /// Produce a message and decide whether to call `preventDefault`.
  MayPreventDefault((Value) -> (Msg, Bool)?)
  /// Produce a message and decide on both `stopPropagation` and
  /// `preventDefault`.
  Custom((Value) -> EventResult[Msg]?)
}

///|
/// Result of a [Handler::Custom] decoder.
#derive(Debug, Eq)
pub(all) struct EventResult[Msg] {
  message : Msg
  stop_propagation : Bool
  prevent_default : Bool
}

///|
/// Transform the messages produced by a handler.
pub fn[A, B] Handler::map(self : Handler[A], f : (A) -> B) -> Handler[B] {
  match self {
    Normal(d) => Normal(v => d(v).map(f))
    MayStopPropagation(d) =>
      MayStopPropagation(v => d(v).map(p => (f(p.0), p.1)))
    MayPreventDefault(d) => MayPreventDefault(v => d(v).map(p => (f(p.0), p.1)))
    Custom(d) =>
      Custom(v => {
        d(v).map(r => {
          message: f(r.message),
          stop_propagation: r.stop_propagation,
          prevent_default: r.prevent_default,
        })
      })
  }
}

///|
/// Run a handler on an event value, returning the message (if any) and
/// whether to stop propagation and prevent the default action.
pub fn[Msg] Handler::run(
  self : Handler[Msg],
  event : Value,
) -> EventResult[Msg]? {
  match self {
    Normal(d) =>
      d(event).map(m => {
        message: m,
        stop_propagation: false,
        prevent_default: false,
      })
    MayStopPropagation(d) =>
      d(event).map(p => {
        message: p.0,
        stop_propagation: p.1,
        prevent_default: false,
      })
    MayPreventDefault(d) =>
      d(event).map(p => {
        message: p.0,
        stop_propagation: false,
        prevent_default: p.1,
      })
    Custom(d) => d(event)
  }
}

///|
/// Transform the messages produced by an attribute (Elm's `mapAttribute`).
pub fn[A, B] Attribute::map(self : Attribute[A], f : (A) -> B) -> Attribute[B] {
  match self {
    Attr(k, v) => Attr(k, v)
    AttrNS(namespace_uri~, k, v) => AttrNS(namespace_uri~, k, v)
    Property(k, v) => Property(k, v)
    Style(k, v) => Style(k, v)
    On(e, h) => On(e, h.map(f))
  }
}

///|
/// Set an attribute: `attribute("width", "100")`.
///
/// Names starting with `on` and `formAction` are prefixed with `data-` so
/// that string attributes cannot install JavaScript (as in Elm).
pub fn[Msg] attribute(name : String, value : String) -> Attribute[Msg] {
  Attr(no_on_or_form_action(name), value)
}

///|
/// Set a namespaced attribute, e.g.
/// `attribute_ns("http://www.w3.org/1999/xlink", "xlink:href", "#a")`.
pub fn[Msg] attribute_ns(
  namespace_uri : String,
  name : String,
  value : String,
) -> Attribute[Msg] {
  AttrNS(namespace_uri~, no_on_or_form_action(name), value)
}

///|
/// Set a JavaScript property: `property("className", "greeting")`.
///
/// `innerHTML` and `formAction` are renamed to `data-*`, as in Elm.
pub fn[Msg] property(name : String, value : Json) -> Attribute[Msg] {
  Property(no_inner_html_or_form_action(name), value)
}

///|
/// Set a single CSS declaration: `style("color", "red")`.
pub fn[Msg] style(name : String, value : String) -> Attribute[Msg] {
  Style(name, value)
}

///|
/// Listen to an event: `on("click", Normal(_ => Some(Clicked)))`.
pub fn[Msg] on(event : String, handler : Handler[Msg]) -> Attribute[Msg] {
  On(event, handler)
}

///|
/// Elm's `_VirtualDom_noOnOrFormAction`.
fn no_on_or_form_action(key : String) -> String {
  let lower = key.to_lower()
  if lower.has_prefix("on") || lower == "formaction" {
    "data-" + key
  } else {
    key
  }
}

///|
/// Elm's `_VirtualDom_noInnerHtmlOrFormAction`.
fn no_inner_html_or_form_action(key : String) -> String {
  if key == "innerHTML" || key == "formAction" {
    "data-" + key
  } else {
    key
  }
}

///|
/// Replace `javascript:` URIs with the empty string (Elm's
/// `_VirtualDom_noJavaScriptUri`). Use it for attributes holding URLs.
pub fn no_javascript_uri(value : String) -> String {
  if trimmed_lower(value).has_prefix("javascript:") {
    ""
  } else {
    value
  }
}

///|
/// Replace `javascript:` and `data:text/html` URIs with the empty string
/// (Elm's `_VirtualDom_noJavaScriptOrHtmlUri`).
pub fn no_javascript_or_html_uri(value : String) -> String {
  let v = trimmed_lower(value)
  if v.has_prefix("javascript:") || v.has_prefix("data:text/html") {
    ""
  } else {
    value
  }
}

///|
fn trimmed_lower(value : String) -> String {
  value.trim_start(char_set=" \t\n\r\u{0C}").to_owned().to_lower()
}

///|
/// The XLink namespace, used by `xlink:href` and friends.
pub let xlink_namespace : String = "http://www.w3.org/1999/xlink"

///|
/// Name used for a namespaced attribute by renderers that cannot set
/// namespaced attributes: SVG 2 replaced `xlink:href` with plain `href`, so
/// the `xlink:` prefix is dropped; other qualified names are kept.
fn plain_attribute_name(namespace_uri : String, name : String) -> String {
  if namespace_uri == xlink_namespace && name.has_prefix("xlink:") {
    name.unsafe_substring(start=6, end=name.length())
  } else {
    name
  }
}
