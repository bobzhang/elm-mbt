// Render a node to an HTML/SVG string, on every backend.
//
// Port of the idea behind Elm's server-side `VirtualDom.server.js`: event
// listeners are dropped, lazy nodes are forced, properties are turned back
// into attributes.

///|
/// Render the node as an HTML/SVG string.
///
/// Event listeners are dropped. String and boolean properties become
/// attributes (`className` becomes `class`, `htmlFor` becomes `for`), and an
/// `<svg>` root in the SVG namespace gets an `xmlns` attribute so the output
/// is a standalone SVG document.
pub fn[Msg] Node::to_string(self : Node[Msg]) -> String {
  let buf = StringBuilder()
  write_node(buf, self, true)
  buf.to_string()
}

///|
fn[Msg] write_node(buf : StringBuilder, node : Node[Msg], root : Bool) -> Unit {
  match node {
    Text(s) => write_escaped(buf, s, false)
    Element(tag~, namespace_uri~, attrs~, children~) => {
      write_open(buf, tag, namespace_uri, attrs, root)
      write_children(buf, tag, namespace_uri, children.length(), i => {
        write_node(buf, children[i], false)
      })
    }
    KeyedElement(tag~, namespace_uri~, attrs~, children~) => {
      write_open(buf, tag, namespace_uri, attrs, root)
      write_children(buf, tag, namespace_uri, children.length(), i => {
        write_node(buf, children[i].1, false)
      })
    }
    Lazy(render~, ..) => write_node(buf, render(), root)
  }
}

///|
fn[Msg] write_open(
  buf : StringBuilder,
  tag : String,
  namespace_uri : String?,
  attrs : Array[Attribute[Msg]],
  root : Bool,
) -> Unit {
  buf.write_char('<')
  buf.write_string(tag)
  // Later declarations win, as in the DOM.
  let plain : Map[String, String] = Map([])
  let styles : Map[String, String] = Map([])
  // Elm joins repeated `class` attributes and `className` properties.
  let classes : Array[String] = []
  for attr in attrs {
    match attr {
      Attr("class", v) => classes.push(v)
      Property("className", String(v)) => classes.push(v)
      Attr(k, v) => plain[k] = v
      AttrNS(namespace_uri~, k, v) =>
        plain[plain_attribute_name(namespace_uri, k)] = v
      Property(k, v) =>
        match property_to_attribute(k, v) {
          Some((name, value)) => plain[name] = value
          None => plain.remove(attribute_name_of_property(k))
        }
      Style(k, v) => styles[k] = v
      On(_, _) => ()
    }
  }
  if !classes.is_empty() {
    plain["class"] = classes.join(" ")
  }
  if root &&
    tag == "svg" &&
    namespace_uri == Some(svg_namespace) &&
    !plain.contains("xmlns") {
    write_attr(buf, "xmlns", svg_namespace)
  }
  // A `style` attribute and `style(...)` declarations end up in one
  // attribute, the declarations last, as they would in the DOM.
  let inline_style = plain.get("style")
  plain.remove("style")
  for k, v in plain {
    write_attr(buf, k, v)
  }
  if styles.is_empty() {
    if inline_style is Some(inline) {
      write_attr(buf, "style", inline)
    }
  } else {
    let css = StringBuilder()
    let mut first = true
    if inline_style is Some(inline) && inline != "" {
      css.write_string(inline)
      first = false
    }
    for k, v in styles {
      if !first {
        css.write_string("; ")
      }
      first = false
      css.write_string(k)
      css.write_string(": ")
      css.write_string(v)
    }
    write_attr(buf, "style", css.to_string())
  }
}

///|
fn write_children(
  buf : StringBuilder,
  tag : String,
  namespace_uri : String?,
  count : Int32,
  write_child : (Int32) -> Unit,
) -> Unit {
  match namespace_uri {
    None if is_void_element(tag) => buf.write_char('>')
    Some(_) if count == 0 => buf.write_string("/>")
    _ => {
      buf.write_char('>')
      for i in 0..<count {
        write_child(i)
      }
      buf.write_string("</")
      buf.write_string(tag)
      buf.write_char('>')
    }
  }
}

///|
fn write_attr(buf : StringBuilder, name : String, value : String) -> Unit {
  buf.write_char(' ')
  buf.write_string(name)
  buf.write_string("=\"")
  write_escaped(buf, value, true)
  buf.write_char('"')
}

///|
fn write_escaped(buf : StringBuilder, s : String, in_attr : Bool) -> Unit {
  for c in s {
    match c {
      '&' => buf.write_string("&amp;")
      '<' => buf.write_string("&lt;")
      '>' => buf.write_string("&gt;")
      '"' if in_attr => buf.write_string("&quot;")
      _ => buf.write_char(c)
    }
  }
}

///|
fn attribute_name_of_property(key : String) -> String {
  match key {
    "className" => "class"
    "htmlFor" => "for"
    "acceptCharset" => "accept-charset"
    "httpEquiv" => "http-equiv"
    _ => key.to_lower()
  }
}

///|
/// The attribute a property is reflected to, or `None` when it should be
/// absent (a `false` boolean property, or a non-scalar value).
fn property_to_attribute(key : String, value : Json) -> (String, String)? {
  let name = attribute_name_of_property(key)
  match value {
    String(s) => Some((name, s))
    True => Some((name, ""))
    Number(n, ..) => Some((name, number_to_string(n)))
    _ => None
  }
}

///|
fn number_to_string(n : Double) -> String {
  if n == n.floor() && n.abs() < 1.0e15 {
    n.to_int64().to_string()
  } else {
    n.to_string()
  }
}

///|
fn is_void_element(tag : String) -> Bool {
  match tag {
    "area"
    | "base"
    | "br"
    | "col"
    | "embed"
    | "hr"
    | "img"
    | "input"
    | "link"
    | "meta"
    | "param"
    | "source"
    | "track"
    | "wbr" => true
    _ => false
  }
}
