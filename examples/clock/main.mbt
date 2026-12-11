// An analog clock: SVG drawing, a rabbita subscription (`@sub.every`), and
// the time helpers from bobzhang/intervals/time.

///|
using @svg {type Svg, svg, circle, line, g, text_, text}

///|
extern "js" fn now_millis() -> Double = "() => Date.now()"

///|
/// Minutes east of UTC for the browser's current zone.
extern "js" fn local_offset_minutes() -> Int32 = "() => -new Date().getTimezoneOffset()"

///|
#derive(Eq)
struct Model {
  millis : Double
}

///|
enum Msg {
  Tick
}

///|
fn polar(angle_deg : Double, radius : Double) -> (Double, Double) {
  let a = (angle_deg - 90.0) * @math.PI / 180.0
  (150.0 + radius * @math.cos(a), 150.0 + radius * @math.sin(a))
}

///|
fn fmt(d : Double) -> String {
  ((d * 100.0).round() / 100.0).to_string()
}

///|
fn hand(
  angle : Double,
  length : Double,
  width : String,
  color : String,
) -> Svg[Msg] {
  let (x, y) = polar(angle, length)
  let (bx, by) = polar(angle + 180.0, length * 0.15)
  line(attrs=[
    @sa.x1(fmt(bx)),
    @sa.y1(fmt(by)),
    @sa.x2(fmt(x)),
    @sa.y2(fmt(y)),
    @sa.stroke(color),
    @sa.stroke_width(width),
    @sa.stroke_linecap("round"),
  ])
}

///|
fn tick_mark(i : Int32) -> Svg[Msg] {
  let major = i % 5 == 0
  let (x1, y1) = polar(i.to_double() * 6.0, if major { 118.0 } else { 126.0 })
  let (x2, y2) = polar(i.to_double() * 6.0, 132.0)
  line(attrs=[
    @sa.x1(fmt(x1)),
    @sa.y1(fmt(y1)),
    @sa.x2(fmt(x2)),
    @sa.y2(fmt(y2)),
    @sa.stroke(if major { "#5A6378" } else { "#c3c8d4" }),
    @sa.stroke_width(if major { "3" } else { "1.5" }),
  ])
}

///|
fn numeral(h : Int32) -> Svg[Msg] {
  let (x, y) = polar(h.to_double() * 30.0, 100.0)
  text_(
    attrs=[
      @sa.x(fmt(x)),
      @sa.y(fmt(y)),
      @sa.text_anchor("middle"),
      @sa.dominant_baseline("central"),
      @sa.font_size("18"),
      @sa.fill("#5A6378"),
    ],
    [text(h.to_string())],
  )
}

///|
fn view(model : Model) -> @html.Html[Msg] {
  let zone = @time.custom_zone(local_offset_minutes())
  let now = @time.Posix::from_millis(model.millis.to_int64())
  let ms = now.millis(zone~).to_double()
  let s = now.second(zone~).to_double() + ms / 1000.0
  let m = now.minute(zone~).to_double() + s / 60.0
  let h = (now.hour(zone~) % 12).to_double() + m / 60.0
  let label = @time.format(
    [
      DayOfWeekNameFull,
      Text(", "),
      MonthNameAbbreviated,
      Text(" "),
      DayOfMonthNumber,
      Text(" "),
      YearNumber,
      Text(" · "),
      HourMilitaryFixed,
      Text(":"),
      MinuteFixed,
      Text(":"),
      SecondFixed,
    ],
    now,
    zone~,
  )
  @html.div(attrs=[@ha.class("demo")], [
    svg(
      attrs=[@sa.width("300"), @sa.height("300"), @sa.view_box("0 0 300 300")],
      [
        circle(attrs=[
          @sa.cx("150"),
          @sa.cy("150"),
          @sa.r("140"),
          @sa.fill("#fbfbfd"),
          @sa.stroke("#5A6378"),
          @sa.stroke_width("4"),
        ]),
        g(Array::makei(60, tick_mark)),
        g(Array::makei(12, i => numeral(i + 1))),
        hand(h * 30.0, 70.0, "7", "#5A6378"),
        hand(m * 6.0, 105.0, "5", "#60B5CC"),
        hand(s * 6.0, 118.0, "2", "#F0AD00"),
        circle(attrs=[
          @sa.cx("150"),
          @sa.cy("150"),
          @sa.r("6"),
          @sa.fill("#F0AD00"),
        ]),
      ],
    ),
    @html.p(attrs=[@ha.class("readout")], [text(label)]),
  ])
}

///|
fn main {
  @rabbita.elmish(
    model={ millis: now_millis(), },
    update=(_, msg, _) => {
      match msg {
        Tick => ({ millis: now_millis(), }, @cmd.none)
      }
    },
    view=(model, emit) => view(model).to_rabbita(emit),
    subscriptions=(_, emit) => @sub.every(100, (emit.0)(Tick)),
  ).mount("app")
}
