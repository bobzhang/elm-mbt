// Bridge to rabbita: rabbita owns the DOM diffing/patching and runs the Elm
// architecture; this package only describes nodes.

///|
/// Convert the node into rabbita `Html`, routing messages through `emit`.
///
/// Use it in a rabbita view, e.g. with `@rabbita.elmish`:
///
/// ```mbt nocheck
/// @rabbita.elmish(model=0, update~, view=(model, emit) => {
///   view(model).to_rabbita(emit)
/// })
/// ```
///
/// Event decoders run on the live DOM event (see [Value]); when a decoder
/// returns `None` no message is sent. Lazy nodes become rabbita memo nodes
/// keyed by their argument hash, and keyed children become rabbita keyed
/// children.
pub fn[Msg] Node::to_rabbita(
  self : Node[Msg],
  emit : @cmd.Emit[Msg],
) -> @html.Html {
  match self {
    Text(s) => @html.text(s)
    Element(tag~, namespace_uri~, attrs~, children~) =>
      @html.node(
        tag,
        to_rabbita_attrs(attrs, emit),
        children.map(c => c.to_rabbita(emit)),
        namespace_uri?,
      )
    KeyedElement(tag~, namespace_uri~, attrs~, children~) => {
      let keyed : Map[String, @html.Html] = Map([])
      for kv in children {
        keyed[kv.0] = kv.1.to_rabbita(emit)
      }
      @html.node(tag, to_rabbita_attrs(attrs, emit), keyed, namespace_uri?)
    }
    Lazy(key~, render~) =>
      @html.memo_by(render, r => r().to_rabbita(emit), by=_ => key)
  }
}

///|
fn[Msg] to_rabbita_attrs(
  attrs : Array[Attribute[Msg]],
  emit : @cmd.Emit[Msg],
) -> @html.Attrs {
  let out = @html.Attrs::build()
  // Elm concatenates repeated `class` attributes/properties.
  let classes : Array[String] = []
  for attr in attrs {
    match attr {
      Attr("class", v) => classes.push(v)
      Property("className", String(v)) => classes.push(v)
      Attr(k, v) => ignore(out.attribute(k, v))
      // rabbita has no namespaced attributes: `xlink:*` becomes the plain
      // SVG 2 name, other qualified names are set as they are.
      AttrNS(namespace_uri~, k, v) =>
        ignore(out.attribute(plain_attribute_name(namespace_uri, k), v))
      Property(k, v) =>
        match json_to_variant(v) {
          Some(variant) => ignore(out.property(k, variant))
          None => ()
        }
      Style(k, v) => ignore(out.style(k, v))
      On(event, handler) => ignore(out.on(event, dom_handler(handler, emit)))
    }
  }
  if !classes.is_empty() {
    ignore(out.attribute("class", classes.join(" ")))
  }
  out
}

///|
fn json_to_variant(json : Json) -> @variant.Variant? {
  match json {
    String(s) => Some(String(s))
    True => Some(Boolean(true))
    False => Some(Boolean(false))
    Number(n, ..) =>
      if n == n.floor() && n >= -2147483648.0 && n <= 2147483647.0 {
        Some(Integer(n.to_int()))
      } else {
        Some(Floating(n))
      }
    _ => None
  }
}

///|
#cfg(target="js")
fn[Msg] dom_handler(
  handler : Handler[Msg],
  emit : @cmd.Emit[Msg],
) -> (@dom.Event) -> @cmd.Cmd {
  event => {
    match handler.run(Value::from_host(event)) {
      None => @cmd.none
      Some(result) => {
        if result.stop_propagation {
          event.stop_propagation()
        }
        if result.prevent_default {
          event.prevent_default()
        }
        (emit.0)(result.message)
      }
    }
  }
}

///|
#cfg(not(target="js"))
fn[Msg] dom_handler(
  handler : Handler[Msg],
  emit : @cmd.Emit[Msg],
) -> (Unit) -> @cmd.Cmd {
  ignore((handler, emit))
  _ => @cmd.none
}
