// Port of elm-charts `Internal.Item`.
//
// An item is anything rendered on the chart which should be able to be
// found again later, e.g. to show a tooltip for it. You can think of it as a
// kind of virtual DOM for the chart.

///|
using @coord {type Plane, type Position}

///|
using @helpers {type Never}

///|
using @property {type Identification}

///|
/// A rendered item with some metadata. Positions and limits are kept both in
/// the local plane (of a `scale`) and in the top level plane of the chart.
pub(all) struct Rendered[Meta] {
  meta : Meta
  /// Local scale limits.
  limits : Position
  /// Local scale position.
  position : Position
  local_plane : Plane
  /// Top level scale limits.
  limits_top : Position
  /// Top level scale position.
  position_top : Position
  plane_top : Plane
  render : () -> @vd.Node[Never]
  tooltip : () -> Array[@vd.Node[Never]]
}

///|
/// The metadata of a single item, e.g. a bar or a dot, presented as `X`.
pub(all) struct OneMeta[Data, X] {
  presentation : X
  color : String
  datum : Data
  x1 : Double
  x2 : Double
  y : Double
  is_real : Bool
  tooltip_text : String
  name : String?
  identification : Identification
  to_any : (X) -> Any
}

///|
/// A single item representing one datum.
pub type One[Data, X] = Rendered[OneMeta[Data, X]]

///|
/// Any kind of item.
pub(all) enum Any {
  Dot(@isvg.Dot)
  Bar(@isvg.Bar)
  Custom
}

// ITEM

///|
pub fn[X] render(item : Rendered[X]) -> @vd.Node[Never] {
  (item.render)()
}

///|
pub fn[X] tooltip(item : Rendered[X]) -> Array[@vd.Node[Never]] {
  (item.tooltip)()
}

///|
pub fn[X] get_position(item : Rendered[X]) -> Position {
  item.position
}

///|
pub fn[X] get_top_level_position(item : Rendered[X]) -> Position {
  item.position_top
}

///|
pub fn[X] get_top_level_limits(item : Rendered[X]) -> Position {
  item.limits_top
}

///|
pub fn[X] get_top_level_plane(item : Rendered[X]) -> Plane {
  item.plane_top
}

///|
pub fn[X] get_position_in(plane : Plane, item : Rendered[X]) -> Position {
  @coord.convert_pos(plane, item.local_plane, item.position)
}

///|
pub fn[X] get_limits(item : Rendered[X]) -> Position {
  item.limits
}

///|
pub fn[X] get_limits_in(plane : Plane, item : Rendered[X]) -> Position {
  @coord.convert_pos(plane, item.local_plane, item.limits)
}

///|
pub fn[X] get_local_plane(item : Rendered[X]) -> Plane {
  item.local_plane
}

///|
/// Convert the local positions of the item to another plane.
pub fn[X] convert(plane : Plane, item : Rendered[X]) -> Rendered[X] {
  {
    ..item,
    limits: @coord.convert_pos(plane, item.local_plane, item.limits),
    position: @coord.convert_pos(plane, item.local_plane, item.position),
    local_plane: plane,
  }
}

// PRODUCT

///|
pub fn[Data, X] get_color(item : One[Data, X]) -> String {
  item.meta.color
}

///|
pub fn[Data, X] get_name(item : One[Data, X]) -> String {
  match item.meta.name {
    Some(name) => name
    None => "Property #\{item.meta.identification.absolute_index + 1}"
  }
}

///|
pub fn[Data, X] get_datum(item : One[Data, X]) -> Data {
  item.meta.datum
}

///|
pub fn[Data, X] get_x(item : One[Data, X]) -> Double {
  item.meta.x1
}

///|
pub fn[Data, X] get_x1(item : One[Data, X]) -> Double {
  item.meta.x1
}

///|
pub fn[Data, X] get_x2(item : One[Data, X]) -> Double {
  item.meta.x2
}

///|
pub fn[Data, X] get_y(item : One[Data, X]) -> Double {
  item.meta.y
}

///|
pub fn[Data, X] is_real(item : One[Data, X]) -> Bool {
  item.meta.is_real
}

///|
pub fn[Data, X] get_identification(item : One[Data, X]) -> Identification {
  item.meta.identification
}

///|
pub fn[Data, X] get_tooltip_value(item : One[Data, X]) -> String {
  item.meta.tooltip_text
}

///|
pub fn[Data] get_size(item : One[Data, @isvg.Dot]) -> Double {
  item.meta.presentation.size
}

///|
pub fn[Data, X] is_same(a : One[Data, X], b : One[Data, X]) -> Bool {
  get_identification(a) == get_identification(b)
}

///|
fn[A, B, X] with_datum(item : One[A, X], datum : B) -> One[B, X] {
  let meta = item.meta
  {
    meta: {
      presentation: meta.presentation,
      color: meta.color,
      datum,
      x1: meta.x1,
      x2: meta.x2,
      y: meta.y,
      is_real: meta.is_real,
      tooltip_text: meta.tooltip_text,
      name: meta.name,
      identification: meta.identification,
      to_any: meta.to_any,
    },
    limits: item.limits,
    position: item.position,
    local_plane: item.local_plane,
    limits_top: item.limits_top,
    position_top: item.position_top,
    plane_top: item.plane_top,
    render: item.render,
    tooltip: item.tooltip,
  }
}

///|
fn[Data, X, Y] with_presentation(
  item : One[Data, X],
  presentation : Y,
  to_any : (Y) -> Any,
) -> One[Data, Y] {
  let meta = item.meta
  {
    meta: {
      presentation,
      color: meta.color,
      datum: meta.datum,
      x1: meta.x1,
      x2: meta.x2,
      y: meta.y,
      is_real: meta.is_real,
      tooltip_text: meta.tooltip_text,
      name: meta.name,
      identification: meta.identification,
      to_any,
    },
    limits: item.limits,
    position: item.position,
    local_plane: item.local_plane,
    limits_top: item.limits_top,
    position_top: item.position_top,
    plane_top: item.plane_top,
    render: item.render,
    tooltip: item.tooltip,
  }
}

///|
pub fn[A, B, X] map(func : (A) -> B, item : One[A, X]) -> One[B, X] {
  with_datum(item, func(item.meta.datum))
}

///|
pub fn[A, B, X] filter_map(
  func : (A) -> B?,
  items : Array[One[A, X]],
) -> Array[One[B, X]] {
  items.filter_map(item => func(item.meta.datum).map(b => with_datum(item, b)))
}

// GENERALIZATION

///|
pub fn[Data, X] generalize(item : One[Data, X]) -> One[Data, Any] {
  with_presentation(item, (item.meta.to_any)(item.meta.presentation), a => a)
}

///|
pub fn[Data] is_bar(item : One[Data, Any]) -> One[Data, @isvg.Bar]? {
  match item.meta.presentation {
    Bar(bar) => Some(with_presentation(item, bar, b => Bar(b)))
    _ => None
  }
}

///|
pub fn[Data] is_dot(item : One[Data, Any]) -> One[Data, @isvg.Dot]? {
  match item.meta.presentation {
    Dot(dot) => Some(with_presentation(item, dot, d => Dot(d)))
    _ => None
  }
}
