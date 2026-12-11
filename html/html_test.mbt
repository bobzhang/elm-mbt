///|
#derive(Debug, Eq)
enum Msg {
  Clicked
  Typed(String)
  Checked(Bool)
  Submitted
  Key(Int32)
  Child(Msg)
}

///|
using @html {type Html, text}

///|
using @attributes {class, class_list, id, href, src, type_, value, checked}

///|
using @events {on_click, on_input, on_check, on_submit}

///|
fn[Msg] run(
  attr : @virtual_dom.Attribute[Msg],
  event : Json,
) -> @virtual_dom.EventResult[Msg]? {
  match attr {
    On(_, handler) => handler.run(@virtual_dom.Value::from_json(event))
    _ => abort("not an event listener")
  }
}

///|
fn[Msg] event_name(attr : @virtual_dom.Attribute[Msg]) -> String {
  match attr {
    On(name, _) => name
    _ => ""
  }
}

///|
fn[Msg] describe(attr : @virtual_dom.Attribute[Msg]) -> String {
  match attr {
    Attr(k, v) => "attribute \{k}=\{v}"
    AttrNS(namespace_uri~, k, v) => "attribute \{namespace_uri} \{k}=\{v}"
    Property(k, v) => "property \{k}=\{v.stringify()}"
    Style(k, v) => "style \{k}: \{v}"
    On(e, _) => "on \{e}"
  }
}

///|
test "elements render with optional attributes" {
  let view : Html[Msg] = @html.div(attrs=[id("main"), class("box")], [
    @html.h1([text("Title")]),
    @html.p([text("a < b"), @html.br(), @html.em([text("!")])]),
    @html.main_([@html.var_([text("x")])]),
    @html.input(attrs=[type_("text"), value("hi")]),
    @html.hr(),
  ])
  inspect(
    view.to_string(),
    content=(
      #|<div id="main" class="box"><h1>Title</h1><p>a &lt; b<br><em>!</em></p><main><var>x</var></main><input type="text" value="hi"><hr></div>
    ),
  )
}

///|
test "node and script sanitising" {
  let view : Html[Msg] = @html.node("script", attrs=[id("s")], [
    text("alert(1)"),
  ])
  inspect(
    view.to_string(),
    content=(
      #|<p id="s">alert(1)</p>
    ),
  )
  let custom : Html[Msg] = @html.node("custom-el", [text("c")])
  inspect(
    custom.to_string(),
    content=(
      #|<custom-el>c</custom-el>
    ),
  )
}

///|
test "class_list keeps only enabled classes" {
  let view : Html[Msg] = @html.span(
    attrs=[class_list([("a", true), ("b", false), ("c", true)])],
    [],
  )
  inspect(
    view.to_string(),
    content=(
      #|<span class="a c"></span>
    ),
  )
}

///|
test "attributes follow Elm property/attribute semantics" {
  let attrs : Array[@html.Attribute[Msg]] = [
    class("c"),
    checked(true),
    @attributes.hidden(false),
    @attributes.tabindex(2),
    @attributes.width(100),
    @attributes.start(3),
    @attributes.accesskey('k'),
    @attributes.autocomplete(false),
    @attributes.for_("name"),
    @attributes.accept_charset("utf-8"),
    @attributes.readonly_(true),
    @attributes.style("color", "red"),
    @attributes.attribute("data-x", "1"),
    @attributes.property("foo", Json::string("bar")),
  ]
  debug_inspect(
    attrs.map(a => describe(a)),
    content=(
      #|[
      #|  "property className=\"c\"",
      #|  "property checked=true",
      #|  "property hidden=false",
      #|  "attribute tabIndex=2",
      #|  "attribute width=100",
      #|  "property start=\"3\"",
      #|  "property accessKey=\"k\"",
      #|  "property autocomplete=\"off\"",
      #|  "property htmlFor=\"name\"",
      #|  "property acceptCharset=\"utf-8\"",
      #|  "property readOnly=true",
      #|  "style color: red",
      #|  "attribute data-x=1",
      #|  "property foo=\"bar\"",
      #|]
    ),
  )
}

///|
test "urls are sanitised" {
  let view : Html[Msg] = @html.div([
    @html.a(attrs=[href("javascript:alert(1)")], [text("bad")]),
    @html.a(attrs=[href("https://elm-lang.org")], [text("ok")]),
    @html.img(attrs=[src("data:text/html,<b>x</b>")]),
    @html.form(attrs=[@attributes.action("  JavaScript:x")], []),
  ])
  inspect(
    view.to_string(),
    content=(
      #|<div><a href="">bad</a><a href="https://elm-lang.org">ok</a><img src=""><form action=""></form></div>
    ),
  )
}

///|
test "on_click and friends" {
  let attr = on_click(Clicked)
  inspect(
    event_name(attr),
    content=(
      #|click
    ),
  )
  debug_inspect(
    run(attr, {}),
    content=(
      #|Some({ message: Clicked, stop_propagation: false, prevent_default: false })
    ),
  )
  inspect(
    event_name(@events.on_double_click(Clicked)),
    content=(
      #|dblclick
    ),
  )
  inspect(
    event_name(@events.on_mouse_enter(Clicked)),
    content=(
      #|mouseenter
    ),
  )
  inspect(
    event_name(@events.on_blur(Clicked)),
    content=(
      #|blur
    ),
  )
}

///|
test "on_input decodes target.value and stops propagation" {
  let attr = on_input(v => Typed(v))
  inspect(
    event_name(attr),
    content=(
      #|input
    ),
  )
  debug_inspect(
    run(attr, { "target": { "value": "x" } }),
    content=(
      #|Some(
      #|  {
      #|    message: Typed("x"),
      #|    stop_propagation: true,
      #|    prevent_default: false,
      #|  },
      #|)
    ),
  )
  debug_inspect(
    run(attr, { "target": { "value": 1 } }),
    content=(
      #|None
    ),
  )
  debug_inspect(
    run(attr, {}),
    content=(
      #|None
    ),
  )
}

///|
test "on_check decodes target.checked" {
  let attr = on_check(b => Checked(b))
  inspect(
    event_name(attr),
    content=(
      #|change
    ),
  )
  debug_inspect(
    run(attr, { "target": { "checked": true } }),
    content=(
      #|Some(
      #|  {
      #|    message: Checked(true),
      #|    stop_propagation: false,
      #|    prevent_default: false,
      #|  },
      #|)
    ),
  )
  debug_inspect(
    run(attr, { "target": { "checked": "yes" } }),
    content=(
      #|None
    ),
  )
}

///|
test "on_submit always prevents default" {
  debug_inspect(
    run(on_submit(Submitted), {}),
    content=(
      #|Some({ message: Submitted, stop_propagation: false, prevent_default: true })
    ),
  )
}

///|
test "custom decoders" {
  let key_up = @events.on("keyup", e => @events.key_code(e).map(k => Key(k)))
  debug_inspect(
    run(key_up, { "keyCode": 13 }),
    content=(
      #|Some({ message: Key(13), stop_propagation: false, prevent_default: false })
    ),
  )
  debug_inspect(
    run(key_up, { "keyCode": 1.5 }),
    content=(
      #|None
    ),
  )
  let c = @events.custom("click", _ => {
    Some({ message: Clicked, stop_propagation: true, prevent_default: true, })
  })
  debug_inspect(
    run(c, {}),
    content=(
      #|Some({ message: Clicked, stop_propagation: true, prevent_default: true })
    ),
  )
  let p = @events.prevent_default_on("click", _ => Some((Clicked, false)))
  debug_inspect(
    run(p, {}),
    content=(
      #|Some({ message: Clicked, stop_propagation: false, prevent_default: false })
    ),
  )
  let s : @html.Attribute[Msg] = @events.stop_propagation_on("click", _ => None)
  debug_inspect(
    run(s, {}),
    content=(
      #|None
    ),
  )
}

///|
test "map transforms messages of nodes and attributes" {
  let child : Html[Msg] = @html.button(attrs=[on_click(Clicked)], [text("go")])
  match @html.map(child, m => Child(m)) {
    Element(attrs~, ..) =>
      debug_inspect(
        run(attrs[0], {}),
        content=(
          #|Some(
          #|  {
          #|    message: Child(Clicked),
          #|    stop_propagation: false,
          #|    prevent_default: false,
          #|  },
          #|)
        ),
      )
    _ => fail("expected an element")
  }
  debug_inspect(
    run(@attributes.map(on_input(v => Typed(v)), m => Child(m)), {
      "target": { "value": "v" },
    }),
    content=(
      #|Some(
      #|  {
      #|    message: Child(Typed("v")),
      #|    stop_propagation: true,
      #|    prevent_default: false,
      #|  },
      #|)
    ),
  )
}

///|
test "keyed nodes" {
  let view : Html[Msg] = @keyed.ul(attrs=[class("list")], [
    ("a", @html.li([text("A")])),
    ("b", @html.li([text("B")])),
  ])
  inspect(
    view.to_string(),
    content=(
      #|<ul class="list"><li>A</li><li>B</li></ul>
    ),
  )
  match view {
    KeyedElement(children~, ..) =>
      debug_inspect(
        children.map(c => c.0),
        content=(
          #|["a", "b"]
        ),
      )
    _ => fail("expected a keyed element")
  }
  let k : Html[Msg] = @keyed.node("div", [("x", text("x"))])
  inspect(
    k.to_string(),
    content=(
      #|<div>x</div>
    ),
  )
}

///|
test "lazy nodes render their view and share keys for equal arguments" {
  let calls = Ref(0)
  let view = (n : Int32) => {
    calls.val += 1
    @html.span([text(n.to_string())])
  }
  let a : Html[Msg] = @lazy.lazy1(view, 1)
  let b : Html[Msg] = @lazy.lazy1(view, 1)
  let c : Html[Msg] = @lazy.lazy1(view, 2)
  inspect(
    calls.val,
    content=(
      #|0
    ),
  )
  inspect(
    a.to_string(),
    content=(
      #|<span>1</span>
    ),
  )
  inspect(
    calls.val,
    content=(
      #|1
    ),
  )
  match (a, b, c) {
    (Lazy(key=ka, ..), Lazy(key=kb, ..), Lazy(key=kc, ..)) => {
      inspect(
        ka == kb,
        content=(
          #|true
        ),
      )
      inspect(
        ka == kc,
        content=(
          #|false
        ),
      )
    }
    _ => fail("expected lazy nodes")
  }
  let d : Html[Msg] = @lazy.lazy3(
    (x : Int32, y : String, z : Bool) => @html.b([text("\{x}\{y}\{z}")]),
    1,
    "a",
    true,
  )
  inspect(
    d.to_string(),
    content=(
      #|<b>1atrue</b>
    ),
  )
}

///|
test "to_rabbita renders through rabbita SSR" {
  let view : Html[Msg] = @html.div(attrs=[class("a"), class("b")], [
    @html.input(attrs=[on_input(v => Typed(v)), value("v")]),
    @keyed.ol([("k", @html.li([text("one")]))]),
  ])
  inspect(
    view.to_rabbita(@cmd.Emit(_ => @cmd.none)).render_to_string(),
    content=(
      #|<div class="a b"><input value="v"><ol><li>one</li></ol></div>
    ),
  )
}

///|
test "void elements take attributes only" {
  let view : Html[Msg] = @html.div([
    @html.wbr(),
    @html.col(attrs=[@attributes.align("left")]),
    @html.source(attrs=[src("a.mp4")]),
    @html.track(attrs=[@attributes.default(true)]),
    @html.embed(attrs=[@attributes.height(2)]),
  ])
  inspect(
    view.to_string(),
    content=(
      #|<div><wbr><col align="left"><source src="a.mp4"><track default=""><embed height="2"></div>
    ),
  )
}
