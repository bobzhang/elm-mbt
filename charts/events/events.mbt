// Port of elm-charts `Chart.Events`: chart attributes for events. The
// decoders get the chart coordinates of the mouse and can search the items
// of the chart:
//
//   @chart.chart(
//     attrs=[
//       @ce.on_mouse_move(items => Hover(items), @ce.get_nearest(@ci.dots())),
//       @ce.on_mouse_leave(Hover([])),
//     ],
//     [...],
//   )

///|
pub using @ie {type Event, type Decoder, get_custom, map, map2, map3, map4}

///|
pub using @coord {type Point, type Plane}

///|
using @i {type One, type Any, type Rendered}

///|
/// An attribute adding an event to the chart.
pub type Attribute[Data, Msg] = @helpers.Attribute[@config.Container[Data, Msg]]

// EVENTS

///|
/// Add an event listener for any DOM event to the chart.
pub fn[Data, Msg] on(
  name : String,
  decoder : Decoder[Data, Msg],
) -> Attribute[Data, Msg] {
  c => { ..c, events: [{ name, decoder, }, ..c.events], }
}

///|
pub fn[Data, A, Msg] on_click(
  on_msg : (A) -> Msg,
  decoder : Decoder[Data, A],
) -> Attribute[Data, Msg] {
  on("click", @ie.map(on_msg, decoder))
}

///|
pub fn[Data, A, Msg] on_double_click(
  on_msg : (A) -> Msg,
  decoder : Decoder[Data, A],
) -> Attribute[Data, Msg] {
  on("dblclick", @ie.map(on_msg, decoder))
}

///|
pub fn[Data, A, Msg] on_mouse_move(
  on_msg : (A) -> Msg,
  decoder : Decoder[Data, A],
) -> Attribute[Data, Msg] {
  on("mousemove", @ie.map(on_msg, decoder))
}

///|
pub fn[Data, A, Msg] on_mouse_up(
  on_msg : (A) -> Msg,
  decoder : Decoder[Data, A],
) -> Attribute[Data, Msg] {
  on("mouseup", @ie.map(on_msg, decoder))
}

///|
pub fn[Data, A, Msg] on_mouse_down(
  on_msg : (A) -> Msg,
  decoder : Decoder[Data, A],
) -> Attribute[Data, Msg] {
  on("mousedown", @ie.map(on_msg, decoder))
}

///|
pub fn[Data, Msg] on_mouse_leave(on_msg : Msg) -> Attribute[Data, Msg] {
  on("mouseleave", @ie.map(_ => on_msg, @ie.get_coords()))
}

// DECODER

///|
/// The coordinates of the mouse, in the cartesian coordinates of the chart.
pub fn[Data] get_coords() -> Decoder[Data, Point] {
  @ie.get_coords()
}

///|
/// The coordinates of the mouse, in SVG coordinates.
pub fn[Data] get_svg_coords() -> Decoder[Data, Point] {
  @ie.get_svg_coords()
}

///|
/// The offset of the mouse from the center of the chart.
pub fn[Data] get_offset() -> Decoder[Data, Point] {
  @ie.get_offset()
}

///|
/// The nearest items (as remodelled, e.g. `@ci.bars()` or `@ci.bins()`).
pub fn[Data, R] get_nearest(
  grouping : @m.Remodel[One[Data, Any], Rendered[R]],
) -> Decoder[Data, Array[Rendered[R]]] {
  @ie.get_nearest(grouping)
}

///|
/// The nearest items and the items within `radius` of those.
pub fn[Data, R] get_nearest_and_nearby(
  radius : Double,
  grouping : @m.Remodel[One[Data, Any], Rendered[R]],
) -> Decoder[Data, (Array[Rendered[R]], Array[Rendered[R]])] {
  @ie.get_nearest_and_nearby(radius, grouping)
}

///|
/// The nearest items, if within `radius` (in SVG units).
pub fn[Data, R] get_nearest_within(
  radius : Double,
  grouping : @m.Remodel[One[Data, Any], Rendered[R]],
) -> Decoder[Data, Array[Rendered[R]]] {
  @ie.get_nearest_within(radius, grouping)
}

///|
/// The nearest items, measuring only horizontally.
pub fn[Data, R] get_nearest_x(
  grouping : @m.Remodel[One[Data, Any], Rendered[R]],
) -> Decoder[Data, Array[Rendered[R]]] {
  @ie.get_nearest_x(grouping)
}

///|
/// The nearest items horizontally, if within `radius` (in SVG units).
pub fn[Data, R] get_nearest_within_x(
  radius : Double,
  grouping : @m.Remodel[One[Data, Any], Rendered[R]],
) -> Decoder[Data, Array[Rendered[R]]] {
  @ie.get_nearest_within_x(radius, grouping)
}

///|
/// All items within `radius` (in SVG units).
pub fn[Data, R] get_all_within(
  radius : Double,
  grouping : @m.Remodel[One[Data, Any], Rendered[R]],
) -> Decoder[Data, Array[Rendered[R]]] {
  @ie.get_all_within(radius, grouping)
}
