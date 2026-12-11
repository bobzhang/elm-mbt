///|
using @svg {svg, polygon, rect, g, circle, text_, text, use_}

///|
using @attributes {
  version,
  x,
  y,
  view_box,
  fill,
  points,
  width,
  height,
  transform,
  cx,
  cy,
  r,
  xlink_href,
  stroke_width,
  font_size,
}

///|
/// Port of elm/svg `examples/Logo.elm`.
fn logo() -> @svg.Svg[Unit] {
  svg(attrs=[version("1.1"), x("0"), y("0"), view_box("0 0 323.141 322.95")], [
    polygon(attrs=[
      fill("#F0AD00"),
      points("161.649,152.782 231.514,82.916 91.783,82.916"),
    ]),
    polygon(attrs=[
      fill("#7FD13B"),
      points("8.867,0 79.241,70.375 232.213,70.375 161.838,0"),
    ]),
    rect(attrs=[
      fill("#7FD13B"),
      x("192.99"),
      y("107.392"),
      width("107.676"),
      height("108.167"),
      transform("matrix(0.7071 0.7071 -0.7071 0.7071 186.4727 -127.2386)"),
    ]),
    polygon(attrs=[
      fill("#60B5CC"),
      points("323.298,143.724 323.298,0 179.573,0"),
    ]),
    polygon(attrs=[fill("#5A6378"), points("152.781,161.649 0,8.868 0,314.432")]),
    polygon(attrs=[
      fill("#F0AD00"),
      points("255.522,246.655 323.298,314.432 323.298,178.879"),
    ]),
    polygon(attrs=[
      fill("#60B5CC"),
      points("161.649,170.517 8.869,323.298 314.43,323.298"),
    ]),
  ])
}

///|
test "elm logo" {
  inspect(
    logo().to_string(),
    content=(
      #|<svg xmlns="http://www.w3.org/2000/svg" version="1.1" x="0" y="0" viewBox="0 0 323.141 322.95"><polygon fill="#F0AD00" points="161.649,152.782 231.514,82.916 91.783,82.916"/><polygon fill="#7FD13B" points="8.867,0 79.241,70.375 232.213,70.375 161.838,0"/><rect fill="#7FD13B" x="192.99" y="107.392" width="107.676" height="108.167" transform="matrix(0.7071 0.7071 -0.7071 0.7071 186.4727 -127.2386)"/><polygon fill="#60B5CC" points="323.298,143.724 323.298,0 179.573,0"/><polygon fill="#5A6378" points="152.781,161.649 0,8.868 0,314.432"/><polygon fill="#F0AD00" points="255.522,246.655 323.298,314.432 323.298,178.879"/><polygon fill="#60B5CC" points="161.649,170.517 8.869,323.298 314.43,323.298"/></svg>
    ),
  )
}

///|
test "presentation attributes, text and use" {
  let view : @svg.Svg[Unit] = g(attrs=[stroke_width("2")], [
    circle(attrs=[cx("5"), cy("5"), r("4")]),
    text_(attrs=[font_size("12")], [text("a & b")]),
    use_(attrs=[xlink_href("#shape"), x("1")]),
    use_(attrs=[xlink_href("javascript:alert(1)")]),
  ])
  inspect(
    view.to_string(),
    content=(
      #|<g stroke-width="2"><circle cx="5" cy="5" r="4"/><text font-size="12">a &amp; b</text><use href="#shape" x="1"/><use href=""/></g>
    ),
  )
}

///|
#derive(Debug, Eq)
enum Msg {
  Clicked
  Moved(Double, Double)
}

///|
test "events" {
  let moved = @events.on("mousemove", event => {
    guard event.field("offsetX").bind(v => v.as_double()) is Some(x) &&
      event.field("offsetY").bind(v => v.as_double()) is Some(y) else {
      None
    }
    Some(Moved(x, y))
  })
  guard moved is On(name, handler) else { fail("expected a listener") }
  inspect(name, content="mousemove")
  debug_inspect(
    handler
    .run(@virtual_dom.Value::from_json({ "offsetX": 1.5, "offsetY": 2.0 }))
    .map(r => r.message),
    content=(
      #|Some(Moved(1.5, 2))
    ),
  )
  guard @events.on_click(Clicked) is On(name, handler) else {
    fail("expected a listener")
  }
  inspect(name, content="click")
  debug_inspect(
    handler.run(@virtual_dom.Value::from_json({})).map(r => r.message),
    content=(
      #|Some(Clicked)
    ),
  )
  guard @events.prevent_default_on("wheel", _ => Some((Clicked, true)))
    is On(_, handler) else {
    fail("expected a listener")
  }
  debug_inspect(
    handler
    .run(@virtual_dom.Value::from_json({}))
    .map(r => (r.prevent_default, r.stop_propagation)),
    content=(
      #|Some((true, false))
    ),
  )
}

///|
test "map, keyed and lazy" {
  let clickable : @svg.Svg[Msg] = circle(attrs=[
    r("1"),
    @events.on_click(Clicked),
  ])
  let mapped : @svg.Svg[String] = @svg.map(clickable, m => "got \{m == Clicked}")
  inspect(
    mapped.to_string(),
    content=(
      #|<circle r="1"/>
    ),
  )
  let keyed : @svg.Svg[Unit] = @keyed.node("g", [
    ("a", circle(attrs=[r("1")])),
    ("b", circle(attrs=[r("2")])),
  ])
  inspect(
    keyed.to_string(),
    content=(
      #|<g><circle r="1"/><circle r="2"/></g>
    ),
  )
  let lazy_view : @svg.Svg[Unit] = @lazy.lazy2(
    (n : Int32, label : String) => text_([text("\{label}=\{n}")]),
    3,
    "n",
  )
  inspect(
    lazy_view.to_string(),
    content=(
      #|<text>n=3</text>
    ),
  )
}
