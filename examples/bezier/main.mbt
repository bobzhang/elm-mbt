// Drag the control points of a cubic Bézier curve.
//
// Shows pointer events with decoders (`offsetX` / `offsetY` read from the
// live DOM event), `stop_propagation_on`, and a view that is a pure function
// of the model.

///|
using @svg {type Svg, svg, rect, circle, line, path, g, text_, text}

///|
#derive(Eq)
struct Model {
  points : Array[(Double, Double)]
  dragging : Int32?
}

///|
enum Msg {
  StartDrag(Int32)
  Move(Double, Double)
  EndDrag
  Reset
}

///|
let initial_points : Array[(Double, Double)] = [
  (60.0, 300.0),
  (140.0, 60.0),
  (420.0, 60.0),
  (500.0, 300.0),
]

///|
fn update(model : Model, msg : Msg) -> Model {
  match (msg, model.dragging) {
    (StartDrag(i), _) => { ..model, dragging: Some(i), }
    (Move(x, y), Some(i)) => {
      let points = model.points.copy()
      points[i] = (x.clamp(min=0.0, max=width), y.clamp(min=0.0, max=height))
      { ..model, points, }
    }
    (Move(_, _), None) => model
    (EndDrag, _) => { ..model, dragging: None, }
    (Reset, _) => { points: initial_points.copy(), dragging: None, }
  }
}

///|
const WIDTH : Int32 = 560

///|
const HEIGHT : Int32 = 360

///|
let width : Double = WIDTH.to_double()

///|
let height : Double = HEIGHT.to_double()

///|
fn num(d : Double) -> String {
  ((d * 10.0).round() / 10.0).to_string()
}

///|
/// Pointer position in SVG coordinates, built from decoder combinators.
let pointer : @decode.Decoder[Msg] = @decode.map2(
  @decode.field("offsetX", @decode.double),
  @decode.field("offsetY", @decode.double),
  (x, y) => Move(x, y),
)

///|
fn curve_d(points : Array[(Double, Double)]) -> String {
  let (x0, y0) = points[0]
  let (x1, y1) = points[1]
  let (x2, y2) = points[2]
  let (x3, y3) = points[3]
  "M \{num(x0)} \{num(y0)} C \{num(x1)} \{num(y1)}, \{num(x2)} \{num(y2)}, \{num(x3)} \{num(y3)}"
}

///|
fn handle(model : Model, i : Int32) -> Svg[Msg] {
  let (x, y) = model.points[i]
  let is_end = i == 0 || i == 3
  let active = model.dragging == Some(i)
  g([
    circle(attrs=[
      @sa.cx(num(x)),
      @sa.cy(num(y)),
      @sa.r(if active { "13" } else { "10" }),
      @sa.fill(if is_end { "#5A6378" } else { "#60B5CC" }),
      @sa.stroke("white"),
      @sa.stroke_width("3"),
      @sa.class("handle"),
      @se.stop_propagation_on("mousedown", _ => Some((StartDrag(i), true))),
    ]),
    text_(
      attrs=[
        @sa.x(num(x + 14.0)),
        @sa.y(num(y - 12.0)),
        @sa.font_size("12"),
        @sa.fill("#5A6378"),
        @sa.pointer_events("none"),
      ],
      [text("P\{i}")],
    ),
  ])
}

///|
fn guide(a : (Double, Double), b : (Double, Double)) -> Svg[Msg] {
  line(attrs=[
    @sa.x1(num(a.0)),
    @sa.y1(num(a.1)),
    @sa.x2(num(b.0)),
    @sa.y2(num(b.1)),
    @sa.stroke("#c3c8d4"),
    @sa.stroke_dasharray("4 4"),
    @sa.pointer_events("none"),
  ])
}

///|
fn view(model : Model) -> @html.Html[Msg] {
  let p = model.points
  let scene = svg(
    attrs=[
      @sa.width(WIDTH.to_string()),
      @sa.height(HEIGHT.to_string()),
      @sa.view_box("0 0 \{WIDTH} \{HEIGHT}"),
      @sa.class("canvas"),
      @se.on("mousemove", pointer),
      @se.on_mouse_up(EndDrag),
      @se.on("mouseleave", _ => Some(EndDrag)),
    ],
    [
      rect(attrs=[@sa.width("100%"), @sa.height("100%"), @sa.fill("#fbfbfd")]),
      guide(p[0], p[1]),
      guide(p[3], p[2]),
      path(attrs=[
        @sa.d(curve_d(p)),
        @sa.fill("none"),
        @sa.stroke("#F0AD00"),
        @sa.stroke_width("5"),
        @sa.stroke_linecap("round"),
        @sa.pointer_events("none"),
      ]),
      ..Array::makei(4, i => handle(model, i)),
      // While dragging, a transparent overlay sits on top so every
      // mousemove targets an element at the SVG origin and offsetX/Y stay
      // in SVG coordinates.
      ..match model.dragging {
        Some(_) =>
          [
            rect(attrs=[
              @sa.width("100%"),
              @sa.height("100%"),
              @sa.fill("transparent"),
              @sa.cursor("grabbing"),
            ]),
          ]
        None => []
      },
    ],
  )
  @html.div(attrs=[@ha.class("demo")], [
    scene,
    @html.p(attrs=[@ha.class("readout")], [
      @html.code([text("<path d=\"\{curve_d(p)}\"/>")]),
    ]),
    @html.button(attrs=[@he.on_click(Reset)], [text("Reset")]),
  ])
}

///|
fn main {
  @rabbita.elmish(
    model={ points: initial_points.copy(), dragging: None, },
    update=(model, msg, _) => (update(model, msg), @cmd.none),
    view=(model, emit) => view(model).to_rabbita(emit),
  ).mount("app")
}
