///|
#derive(Debug, Eq)
enum Msg {
  Clicked
  Typed(String)
  Wrapped(Msg)
}

///|
test "to_string renders elements, text, attributes and styles" {
  let view : @virtual_dom.Node[Msg] = @virtual_dom.node(
    "div",
    [
      @virtual_dom.attribute("id", "main"),
      @virtual_dom.style("color", "red"),
      @virtual_dom.style("margin", "0"),
      @virtual_dom.on("click", Normal(_ => Some(Clicked))),
    ],
    [@virtual_dom.text("a < b & \"c\""), @virtual_dom.node("br", [], [])],
  )
  inspect(
    view.to_string(),
    content=(
      #|<div id="main" style="color: red; margin: 0">a &lt; b &amp; "c"<br></div>
    ),
  )
}

///|
test "properties are reflected as attributes" {
  let view : @virtual_dom.Node[Msg] = @virtual_dom.node(
    "input",
    [
      @virtual_dom.property("className", Json::string("field")),
      @virtual_dom.property("htmlFor", Json::string("x")),
      @virtual_dom.property("disabled", Json::boolean(true)),
      @virtual_dom.property("checked", Json::boolean(false)),
      @virtual_dom.property("maxLength", Json::number(3.0)),
    ],
    [],
  )
  inspect(
    view.to_string(),
    content=(
      #|<input for="x" disabled="" maxlength="3" class="field">
    ),
  )
}

///|
test "svg root gets xmlns and empty elements self-close" {
  let view : @virtual_dom.Node[Msg] = @virtual_dom.node(
    "svg",
    [
      @virtual_dom.attribute_ns(
        @virtual_dom.xlink_namespace, "xlink:href", "#a",
      ),
    ],
    [
      @virtual_dom.node(
        "rect",
        [],
        [],
        namespace_uri=@virtual_dom.svg_namespace,
      ),
    ],
    namespace_uri=@virtual_dom.svg_namespace,
  )
  inspect(
    view.to_string(),
    content=(
      #|<svg xmlns="http://www.w3.org/2000/svg" href="#a"><rect/></svg>
    ),
  )
}

///|
test "elm security rules" {
  let view : @virtual_dom.Node[Msg] = @virtual_dom.node(
    "script",
    [
      @virtual_dom.attribute("onclick", "alert(1)"),
      @virtual_dom.attribute("formAction", "x"),
      @virtual_dom.property("innerHTML", Json::string("<b>")),
    ],
    [],
  )
  inspect(
    view.to_string(),
    content=(
      #|<p data-onclick="alert(1)" data-formAction="x" data-innerhtml="&lt;b&gt;"></p>
    ),
  )
  inspect(@virtual_dom.no_javascript_uri("  JavaScript:alert(1)"), content="")
  inspect(
    @virtual_dom.no_javascript_uri("https://x.org"),
    content="https://x.org",
  )
  inspect(
    @virtual_dom.no_javascript_or_html_uri("data:text/html,<b>"),
    content="",
  )
}

///|
test "map transforms handler messages" {
  let typed : @virtual_dom.Attribute[Msg] = @virtual_dom.on(
    "input",
    MayStopPropagation(ev => {
      guard ev.at(["target", "value"]).bind(t => t.as_string()) is Some(v) else {
        None
      }
      Some((Typed(v), true))
    }),
  )
  let view = @virtual_dom.node("input", [typed], []).map(m => Wrapped(m))
  guard view is Element(attrs~, ..) && attrs[0] is On(name, handler) else {
    fail("expected an element with a listener")
  }
  inspect(name, content="input")
  let event = @virtual_dom.Value::from_json({ "target": { "value": "hi" } })
  debug_inspect(
    handler.run(event),
    content=(
      #|Some(
      #|  {
      #|    message: Wrapped(Typed("hi")),
      #|    stop_propagation: true,
      #|    prevent_default: false,
      #|  },
      #|)
    ),
  )
  debug_inspect(
    handler.run(@virtual_dom.Value::from_json({ "target": {} })),
    content="None",
  )
}

///|
test "value decoding" {
  let v = @virtual_dom.Value::from_json({
    "n": 3.0,
    "f": 2.5,
    "b": true,
    "s": "x",
    "xs": [1.0, 2.0],
    "z": Json::null(),
  })
  debug_inspect(v.field("n").bind(x => x.as_int()), content="Some(3)")
  debug_inspect(v.field("f").bind(x => x.as_int()), content="None")
  debug_inspect(v.field("f").bind(x => x.as_double()), content="Some(2.5)")
  debug_inspect(v.field("b").bind(x => x.as_bool()), content="Some(true)")
  debug_inspect(v.field("s").bind(x => x.as_string()), content="Some(\"x\")")
  debug_inspect(
    v.field("xs").bind(x => x.as_array()).map(xs => xs.length()),
    content="Some(2)",
  )
  debug_inspect(
    v.field("xs").bind(x => x.index(1)).bind(x => x.as_int()),
    content="Some(2)",
  )
  debug_inspect(v.field("z").map(x => x.is_null()), content="Some(true)")
  inspect(v.field("missing") is None, content="true")
}

///|
fn counter_view(n : Int32) -> @virtual_dom.Node[Msg] {
  @virtual_dom.text(n.to_string())
}

///|
test "lazy nodes are keyed by argument hash and stay lazy under map" {
  let calls = Ref(0)
  let view = (n : Int32) => {
    calls.val += 1
    counter_view(n)
  }
  let a = @virtual_dom.lazy1(view, 1)
  let b = @virtual_dom.lazy1(view, 1)
  let c = @virtual_dom.lazy1(view, 2)
  guard a is Lazy(key=ka, ..) && b is Lazy(key=kb, ..) && c is Lazy(key=kc, ..) else {
    fail("expected lazy nodes")
  }
  inspect(ka == kb, content="true")
  inspect(ka == kc, content="false")
  let mapped = a.map(m => Wrapped(m))
  inspect(calls.val, content="0")
  inspect(mapped.to_string(), content="1")
  inspect(calls.val, content="1")
  let d = @virtual_dom.lazy2(
    (x : Int32, y : String) => counter_view(x + y.length()),
    1,
    "ab",
  )
  inspect(d.to_string(), content="3")
}

///|
test "repeated classes are joined, param is void" {
  let view : @virtual_dom.Node[Msg] = @virtual_dom.node(
    "div",
    [
      @virtual_dom.attribute("class", "a"),
      @virtual_dom.property("className", Json::string("b")),
    ],
    [@virtual_dom.node("param", [], [])],
  )
  inspect(
    view.to_string(),
    content=(
      #|<div class="a b"><param></div>
    ),
  )
}

///|
test "style attribute and style declarations merge" {
  let view : @virtual_dom.Node[Msg] = @virtual_dom.node(
    "div",
    [
      @virtual_dom.attribute("style", "color: red"),
      @virtual_dom.style("margin", "0"),
    ],
    [],
  )
  inspect(
    view.to_string(),
    content=(
      #|<div style="color: red; margin: 0"></div>
    ),
  )
}

///|
test "keyed nodes render their children in order" {
  let view : @virtual_dom.Node[Msg] = @virtual_dom.keyed_node("ul", [], [
    ("b", @virtual_dom.node("li", [], [@virtual_dom.text("B")])),
    ("a", @virtual_dom.node("li", [], [@virtual_dom.text("A")])),
  ])
  inspect(view.to_string(), content="<ul><li>B</li><li>A</li></ul>")
}

///|
test "to_rabbita renders through rabbita" {
  let view : @virtual_dom.Node[Msg] = @virtual_dom.node(
    "svg",
    [
      @virtual_dom.attribute("class", "a"),
      @virtual_dom.property("className", Json::string("b")),
      @virtual_dom.attribute("viewBox", "0 0 10 10"),
      @virtual_dom.on("click", Normal(_ => Some(Clicked))),
    ],
    [
      @virtual_dom.keyed_node(
        "g",
        [],
        [
          (
            "k",
            @virtual_dom.lazy1(
              (n : Int32) => {
                @virtual_dom.node(
                  "circle",
                  [@virtual_dom.attribute("r", n.to_string())],
                  [],
                  namespace_uri=@virtual_dom.svg_namespace,
                )
              },
              5,
            ),
          ),
        ],
        namespace_uri=@virtual_dom.svg_namespace,
      ),
    ],
    namespace_uri=@virtual_dom.svg_namespace,
  )
  let html = view.to_rabbita(@cmd.Emit(_ => @cmd.none))
  inspect(
    html.render_to_string(),
    content=(
      #|<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 10 10" class="a b"><g><circle r="5"></circle></g></svg>
    ),
  )
}
