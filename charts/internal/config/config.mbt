// The configurations of the elements in `Chart` (the root package). They
// live here so that `Chart.Attributes` and `Chart.Events` can edit them.

///|
using @coord {type Axis, type Plane, type Point}

///|
using @helpers {type Attribute, type Never}

///|
/// Space around the chart, in SVG units.
#derive(Eq, Debug)
pub(all) struct Box {
  top : Double
  bottom : Double
  left : Double
  right : Double
}

///|
/// The configuration of `chart`.
pub(all) struct Container[Data, Msg] {
  width : Double
  height : Double
  margin : Box
  padding : Box
  viewport : @isvg.Viewport?
  range : Array[Attribute[Axis]]
  domain : Array[Attribute[Axis]]
  events : Array[@ie.Event[Data, Msg]]
  html_attrs : Array[@vd.Attribute[Never]]
  attrs : Array[@vd.Attribute[Never]]
}

///|
pub fn[Data, Msg] default_container() -> Container[Data, Msg] {
  {
    width: 300,
    height: 300,
    margin: { top: 0, bottom: 0, left: 0, right: 0, },
    padding: { top: 0, bottom: 0, left: 0, right: 0, },
    viewport: None,
    range: [],
    domain: [],
    events: [],
    attrs: [@vd.style("overflow", "visible")],
    html_attrs: [],
  }
}

///|
/// The configuration of `scale`.
pub(all) struct Scale {
  range : Array[Attribute[Axis]]
  domain : Array[Attribute[Axis]]
}

///|
/// The configuration of `x_axis` and `y_axis`.
pub(all) struct AxisConfig {
  limits : Array[Attribute[Axis]]
  pinned : (Axis) -> Double
  arrow : Bool
  color : String
  width : Double
  attrs : Array[@vd.Attribute[Never]]
}

///|
/// The configuration of `x_ticks` and `y_ticks`.
pub(all) struct Ticks {
  color : String
  height : Double
  width : Double
  pinned : (Axis) -> Double
  limits : Array[Attribute[Axis]]
  amount : Int32
  flip : Bool
  grid : Bool
  generate : @isvg.TickType
}

///|
/// The configuration of `x_labels` and `y_labels`.
pub(all) struct Labels {
  color : String
  pinned : (Axis) -> Double
  limits : Array[Attribute[Axis]]
  x_off : Double
  y_off : Double
  flip : Bool
  amount : Int32
  anchor : @isvg.Anchor?
  generate : @isvg.TickType
  font_size : Int32?
  uppercase : Bool
  format : ((Double) -> String)?
  rotate : Double
  grid : Bool
  hide_overflow : Bool
  attrs : Array[@vd.Attribute[Never]]
  ellipsis : @isvg.Ellipsis?
}

///|
/// The configuration of `x_label` and `y_label`.
pub(all) struct LabelConfig {
  x : Double
  y : Double
  x_off : Double
  y_off : Double
  border : String
  border_width : Double
  font_size : Int32?
  color : String
  anchor : @isvg.Anchor?
  rotate : Double
  uppercase : Bool
  flip : Bool
  grid : Bool
  hide_overflow : Bool
  attrs : Array[@vd.Attribute[Never]]
  ellipsis : @isvg.Ellipsis?
}

///|
/// The configuration of `x_tick` and `y_tick`.
pub(all) struct TickConfig {
  x : Double
  y : Double
  color : String
  width : Double
  length : Double
  flip : Bool
  grid : Bool
}

///|
/// The configuration of `grid`.
pub(all) struct Grid {
  color : String
  width : Double
  dot_grid : Bool
  dashed : Array[Double]
}

///|
/// The configuration of labels for items (`bar_labels`, `dot_labels`, ...).
pub(all) struct ItemLabel[A] {
  x_off : Double
  y_off : Double
  border : String
  border_width : Double
  font_size : Int32?
  color : String
  anchor : @isvg.Anchor?
  rotate : Double
  uppercase : Bool
  attrs : Array[@vd.Attribute[Never]]
  ellipsis : @isvg.Ellipsis?
  position : (Plane, A) -> Point
  hide_overflow : Bool
  format : ((A) -> String)?
}

///|
/// The configuration of `bars`.
pub(all) struct Bars[Data] {
  spacing : Double
  margin : Double
  round_top : Double
  round_bottom : Double
  grouped : Bool
  grid : Bool
  x1 : ((Data) -> Double)?
  x2 : ((Data) -> Double)?
}

///|
pub fn[Data] default_bars() -> Bars[Data] {
  {
    spacing: 0.05,
    margin: 0.1,
    round_top: 0,
    round_bottom: 0,
    grouped: true,
    grid: false,
    x1: None,
    x2: None,
  }
}
