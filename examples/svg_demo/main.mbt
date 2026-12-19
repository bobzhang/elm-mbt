// An interactive SVG scene written with the elm/svg port and run by rabbita.

///|
using @svg {type Svg, svg, rect, circle, line, g, text_, text, polygon}

///|
#derive(Eq)
struct Model {
  selected : Int32
  clicks : Int32
  pointer : (Double, Double)
  bars : Array[Int32]
}

///|
enum Msg {
  Select(Int32)
  Moved(Double, Double)
  AddBar
  DropBar
}

///|
fn update(model : Model, msg : Msg) -> Model {
  match msg {
    Select(i) => { ..model, selected: i, clicks: model.clicks + 1, }
    Moved(x, y) => { ..model, pointer: (x, y), }
    AddBar => {
      let next = (model.bars.length() * 37 + 23) % 90 + 10
      { ..model, bars: [..model.bars, next], }
    }
    DropBar =>
      if model.bars.is_empty() {
        model
      } else {
        { ..model, bars: model.bars[1:].to_owned(), }
      }
  }
}

///|
let colors : Array[String] = ["#F0AD00", "#7FD13B", "#60B5CC", "#5A6378"]

///|
fn swatch(i : Int32, selected : Int32) -> Svg[Msg] {
  circle(attrs=[
    @sa.cx((40 + i * 60).to_string()),
    @sa.cy("40"),
    @sa.r(if i == selected { "24" } else { "18" }),
    @sa.fill(colors[i]),
    @sa.stroke("#333"),
    @sa.stroke_width(if i == selected { "3" } else { "0" }),
    @sa.class("swatch"),
    @se.on_click(Select(i)),
  ])
}

///|
/// A bar is lazy: it is only rebuilt when its (index, height, color) changes.
fn bar(index : Int32, value : Int32, color : String) -> Svg[Msg] {
  rect(attrs=[
    @sa.x((10 + index * 22).to_string()),
    @sa.y((100 - value).to_string()),
    @sa.width("18"),
    @sa.height(value.to_string()),
    @sa.fill(color),
  ])
}

///|
fn pointer_decoder(event : @virtual_dom.Value) -> Msg? {
  guard event.field("offsetX").bind(v => v.as_double()) is Some(x) &&
    event.field("offsetY").bind(v => v.as_double()) is Some(y) else {
    None
  }
  Some(Moved(x, y))
}

///|
fn scene(model : Model) -> Svg[Msg] {
  let (px, py) = model.pointer
  svg(
    attrs=[
      @sa.id("scene"),
      @sa.width("320"),
      @sa.height("240"),
      @sa.view_box("0 0 320 240"),
      @se.on("mousemove", pointer_decoder),
    ],
    [
      rect(attrs=[
        @sa.width("320"),
        @sa.height("240"),
        @sa.fill("#fafafa"),
        @sa.stroke("#ccc"),
      ]),
      g(Array::makei(4, i => swatch(i, model.selected))),
      @keyed.node(
        "g",
        attrs=[@sa.transform("translate(0, 120)")],
        model.bars.mapi((i, v) => {
          ("bar-\{i}", @lazy.lazy3(bar, i, v, colors[model.selected]))
        }),
      ),
      line(attrs=[
        @sa.x1(px.to_string()),
        @sa.y1("0"),
        @sa.x2(px.to_string()),
        @sa.y2("240"),
        @sa.stroke("#e33"),
        @sa.pointer_events("none"),
      ]),
      line(attrs=[
        @sa.x1("0"),
        @sa.y1(py.to_string()),
        @sa.x2("320"),
        @sa.y2(py.to_string()),
        @sa.stroke("#e33"),
        @sa.pointer_events("none"),
      ]),
      text_(
        attrs=[@sa.x("10"), @sa.y("234"), @sa.font_size("12"), @sa.id("status")],
        [
          text(
            "selected=\{model.selected} clicks=\{model.clicks} pointer=\{px.to_int()},\{py.to_int()}",
          ),
        ],
      ),
    ],
  )
}

///|
/// Port of elm/svg `examples/Logo.elm`.
fn logo() -> Svg[Msg] {
  svg(attrs=[@sa.width("120"), @sa.view_box("0 0 323.141 322.95")], [
    polygon(attrs=[
      @sa.fill("#F0AD00"),
      @sa.points("161.649,152.782 231.514,82.916 91.783,82.916"),
    ]),
    polygon(attrs=[
      @sa.fill("#7FD13B"),
      @sa.points("8.867,0 79.241,70.375 232.213,70.375 161.838,0"),
    ]),
    rect(attrs=[
      @sa.fill("#7FD13B"),
      @sa.x("192.99"),
      @sa.y("107.392"),
      @sa.width("107.676"),
      @sa.height("108.167"),
      @sa.transform("matrix(0.7071 0.7071 -0.7071 0.7071 186.4727 -127.2386)"),
    ]),
    polygon(attrs=[
      @sa.fill("#60B5CC"),
      @sa.points("323.298,143.724 323.298,0 179.573,0"),
    ]),
    polygon(attrs=[
      @sa.fill("#5A6378"),
      @sa.points("152.781,161.649 0,8.868 0,314.432"),
    ]),
    polygon(attrs=[
      @sa.fill("#F0AD00"),
      @sa.points("255.522,246.655 323.298,314.432 323.298,178.879"),
    ]),
    polygon(attrs=[
      @sa.fill("#60B5CC"),
      @sa.points("161.649,170.517 8.869,323.298 314.43,323.298"),
    ]),
  ])
}

///|
fn main {
  let model = {
    selected: 0,
    clicks: 0,
    pointer: (0.0, 0.0),
    bars: [30, 60, 45],
  }
  @rabbita.elmish(
    model~,
    update=(model, msg, _emit) => (update(model, msg), @cmd.none),
    view=(model, emit) => {
      @html.div([
        @html.h1("elm/svg on MoonBit + rabbita"),
        logo().to_rabbita(emit),
        scene(model).to_rabbita(emit),
        @html.div([
          @html.button(id="add", on_click=(emit.0)(AddBar), "add bar"),
          @html.button(id="drop", on_click=(emit.0)(DropBar), "drop bar"),
        ]),
      ])
    },
  ).mount("app")
}
