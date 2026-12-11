// Port of elm-charts `Chart.Svg`: charting primitives, in case you have very
// special needs. Each takes the plane of the chart (see `@chart.with_plane`)
// and attributes from `Chart.Attributes`:
//
//   @chart.with_plane(p => [
//     @chart.svg(_ => @cs.line(p, attrs=[@ca.x1(2), @ca.color(@ca.red)])),
//   ])

///|
pub using @coord {type Plane, type Axis, type Position, type Point}

///|
pub using @isvg {
  type Tick,
  type Line,
  type Rect,
  type Legends,
  type Legend,
  type Label,
  type Arrow,
  type Bar,
  type Interpolation,
  type Dot,
  type Tooltip,
  type Generator,
  from_svg,
  from_cartesian,
  length_in_svg_x,
  length_in_svg_y,
  length_in_cartesian_x,
  length_in_cartesian_y,
  position,
  position_html,
  floats,
  ints,
  times,
  generate,
  format_time,
}

///|
using @helpers {type Attribute, type Never}

///|
pub type Svg[Msg] = @vd.Node[Msg]

///|
pub type Html[Msg] = @vd.Node[Msg]

// TICK

///|
pub fn[Msg] x_tick(
  plane : Plane,
  attrs~ : Array[Attribute[Tick]] = [],
  point : Point,
) -> Svg[Msg] {
  @isvg.x_tick(plane, @helpers.apply(attrs, @isvg.default_tick()), point)
}

///|
pub fn[Msg] y_tick(
  plane : Plane,
  attrs~ : Array[Attribute[Tick]] = [],
  point : Point,
) -> Svg[Msg] {
  @isvg.y_tick(plane, @helpers.apply(attrs, @isvg.default_tick()), point)
}

// LINE

///|
/// A line. Without attributes it spans the whole x-axis at the bottom;
/// use `x1`, `x2`, `y1`, `y2` (and `x2_svg`, `y2_svg`) to place it.
pub fn[Msg] line(
  plane : Plane,
  attrs~ : Array[Attribute[Line]] = [],
) -> Svg[Msg] {
  @isvg.line(plane, @helpers.apply(attrs, @isvg.default_line()))
}

///|
/// A rectangle between `x1`, `x2`, `y1` and `y2`.
pub fn[Msg] rect(
  plane : Plane,
  attrs~ : Array[Attribute[Rect]] = [],
) -> Svg[Msg] {
  @isvg.rect(plane, @helpers.apply(attrs, @isvg.default_rect()))
}

// LEGEND

///|
pub fn[Msg] legends_at(
  plane : Plane,
  x : Double,
  y : Double,
  attrs~ : Array[Attribute[Legends]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @isvg.legends_at(
    plane,
    x,
    y,
    @helpers.apply(attrs, @isvg.default_legends()),
    children,
  )
}

///|
pub fn[Msg] bar_legend(
  attrs~ : Array[Attribute[Legend]] = [],
  bar~ : Array[Attribute[Bar]] = [],
) -> Html[Msg] {
  @isvg.bar_legend(
    @helpers.apply(attrs, @isvg.default_bar_legend()),
    @helpers.apply(bar, @isvg.default_bar()),
  )
}

///|
pub fn[Msg] line_legend(
  attrs~ : Array[Attribute[Legend]] = [],
  interpolation~ : Array[Attribute[Interpolation]] = [],
  dot~ : Array[Attribute[Dot]] = [],
) -> Html[Msg] {
  let inter_org = @helpers.apply(interpolation, @isvg.default_interpolation())
  let dot_org = @helpers.apply(dot, @isvg.default_dot())
  let width10 : Attribute[Legend] = @ca.width(10)
  let (dot_attrs, inter_attrs, legend_attrs) : (
    Array[Attribute[Dot]],
    Array[Attribute[Interpolation]],
    Array[Attribute[Legend]],
  ) = match (inter_org.method_, dot_org.shape) {
    (Some(_), None) => (dot, interpolation, [width10, ..attrs])
    (None, None) =>
      ([@ca.circle, ..dot], [@ca.linear, ..interpolation], [width10, ..attrs])
    (None, Some(_)) => ([@ca.circle, ..dot], interpolation, [width10, ..attrs])
    _ => (dot, [@ca.opacity(0), ..interpolation], attrs)
  }
  @isvg.line_legend(
    @helpers.apply(legend_attrs, @isvg.default_line_legend()),
    @helpers.apply(inter_attrs, @isvg.default_interpolation()),
    @helpers.apply(dot_attrs, @isvg.default_dot()),
  )
}

// LABEL

///|
pub fn[Msg] label(
  plane : Plane,
  attrs~ : Array[Attribute[Label]] = [],
  inner : Array[Svg[Msg]],
  point : Point,
) -> Svg[Msg] {
  @isvg.label(plane, @helpers.apply(attrs, @isvg.default_label()), inner, point)
}

// ARROW

///|
pub fn[Msg] arrow(
  plane : Plane,
  attrs~ : Array[Attribute[Arrow]] = [],
  point : Point,
) -> Svg[Msg] {
  @isvg.arrow(plane, @helpers.apply(attrs, @isvg.default_arrow()), point)
}

// BAR

///|
pub fn[Msg] bar(
  plane : Plane,
  attrs~ : Array[Attribute[Bar]] = [],
  position : Position,
) -> Svg[Msg] {
  @isvg.bar(plane, @helpers.apply(attrs, @isvg.default_bar()), position)
}

// SERIES

///|
/// An interpolated line through the data. Nothing is drawn unless a
/// method like `@ca.linear` or `@ca.monotone` is given.
pub fn[Data, Msg] interpolation(
  plane : Plane,
  data : Array[Data],
  to_x : (Data) -> Double,
  to_y : (Data) -> Double?,
  attrs~ : Array[Attribute[Interpolation]] = [],
) -> Svg[Msg] {
  @isvg.interpolation(
    plane,
    to_x,
    to_y,
    @helpers.apply(attrs, @isvg.default_interpolation()),
    data,
  )
}

///|
/// The area under an interpolated line, or between `to_y2` and `to_y`.
pub fn[Data, Msg] area(
  plane : Plane,
  data : Array[Data],
  to_x : (Data) -> Double,
  to_y2? : (Data) -> Double?,
  to_y : (Data) -> Double?,
  attrs~ : Array[Attribute[Interpolation]] = [],
) -> Svg[Msg] {
  @isvg.area(
    plane,
    to_x,
    to_y2,
    to_y,
    @helpers.apply(attrs, @isvg.default_area()),
    data,
  )
}

// DOTS

///|
pub fn[Data, Msg] dot(
  plane : Plane,
  datum : Data,
  to_x : (Data) -> Double,
  to_y : (Data) -> Double,
  attrs~ : Array[Attribute[Dot]] = [],
) -> Svg[Msg] {
  @isvg.dot(
    plane,
    to_x,
    to_y,
    @helpers.apply(attrs, @isvg.default_dot()),
    datum,
  )
}

// TOOLTIP

///|
pub fn[Msg] tooltip(
  plane : Plane,
  pos : Position,
  attrs~ : Array[Attribute[Tooltip]] = [],
  html_attrs~ : Array[@vd.Attribute[Never]] = [],
  content : Array[Html[Never]],
) -> Html[Msg] {
  @isvg.tooltip(
    plane,
    pos,
    @helpers.apply(attrs, @isvg.default_tooltip()),
    html_attrs,
    content,
  )
}

// SEARCHERS

///|
pub fn[A] get_nearest(
  to_pos : (A) -> Position,
  items : Array[A],
  plane : Plane,
  point : Point,
) -> Array[A] {
  @isvg.get_nearest(to_pos, items, plane, plane, point)
}

///|
pub fn[A] get_nearest_and_nearby(
  radius : Double,
  to_pos : (A) -> Position,
  items : Array[A],
  plane : Plane,
  point : Point,
) -> (Array[A], Array[A]) {
  @isvg.get_nearest_and_nearby(radius, to_pos, items, plane, plane, point)
}

///|
pub fn[A] get_nearest_within(
  radius : Double,
  to_pos : (A) -> Position,
  items : Array[A],
  plane : Plane,
  point : Point,
) -> Array[A] {
  @isvg.get_nearest_within(radius, to_pos, items, plane, plane, point)
}

///|
pub fn[A] get_nearest_x(
  to_pos : (A) -> Position,
  items : Array[A],
  plane : Plane,
  point : Point,
) -> Array[A] {
  @isvg.get_nearest_x(to_pos, items, plane, plane, point)
}

///|
pub fn[A] get_nearest_within_x(
  radius : Double,
  to_pos : (A) -> Position,
  items : Array[A],
  plane : Plane,
  point : Point,
) -> Array[A] {
  @isvg.get_nearest_within_x(radius, to_pos, items, plane, plane, point)
}

// SYSTEM

///|
/// Clip an element to the chart area.
pub fn[Msg] hide_overflow(plane : Plane) -> @vd.Attribute[Msg] {
  @isvg.within_chart_area(plane)
}

///|
/// Elm's `Time.Zone` for `times`.
pub using @time {type Zone}

///|
/// A generated time value, see `times`.
pub using @intervals {type Time}
