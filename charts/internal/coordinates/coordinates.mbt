// Port of elm-charts `Internal.Coordinates`.

///|
/// A point in cartesian (data) or SVG coordinates.
#derive(Eq, Debug)
pub(all) struct Point {
  x : Double
  y : Double
}

///|
/// A rectangle: `x1..x2` horizontally and `y1..y2` vertically.
#derive(Eq, Debug)
pub(all) struct Position {
  x1 : Double
  x2 : Double
  y1 : Double
  y2 : Double
}

///|
pub type Limits = Position

///|
/// The center of a position.
pub fn center(pos : Position) -> Point {
  { x: pos.x1 + (pos.x2 - pos.x1) / 2, y: pos.y1 + (pos.y2 - pos.y1) / 2, }
}

///|
pub fn top(pos : Position) -> Point {
  { x: pos.x1 + (pos.x2 - pos.x1) / 2, y: pos.y2, }
}

///|
pub fn bottom(pos : Position) -> Point {
  { x: pos.x1 + (pos.x2 - pos.x1) / 2, y: pos.y1, }
}

///|
pub fn left(pos : Position) -> Point {
  { x: pos.x1, y: pos.y1 + (pos.y2 - pos.y1) / 2, }
}

///|
pub fn right(pos : Position) -> Point {
  { x: pos.x2, y: pos.y1 + (pos.y2 - pos.y1) / 2, }
}

///|
pub fn top_left(pos : Position) -> Point {
  { x: pos.x1, y: pos.y2, }
}

///|
pub fn top_right(pos : Position) -> Point {
  { x: pos.x2, y: pos.y2, }
}

///|
pub fn bottom_left(pos : Position) -> Point {
  { x: pos.x1, y: pos.y1, }
}

///|
pub fn bottom_right(pos : Position) -> Point {
  { x: pos.x2, y: pos.y1, }
}

///|
pub fn point_to_position(point : Point) -> Position {
  { x1: point.x, x2: point.x, y1: point.y, y2: point.y, }
}

///|
/// The smallest position containing the positions of all the data.
/// Defaults to `0 0 0 0` when there is no data.
pub fn[A] fold_position(func : (A) -> Position, data : Array[A]) -> Position {
  let mut acc : Position? = None
  for datum in data {
    let p = func(datum)
    acc = match acc {
      Some(pos) =>
        Some({
          x1: @helpers.fmin(p.x1, pos.x1),
          x2: @helpers.fmax(p.x2, pos.x2),
          y1: @helpers.fmin(p.y1, pos.y1),
          y2: @helpers.fmax(p.y2, pos.y2),
        })
      None => Some(p)
    }
  }
  match acc {
    Some(pos) => pos
    None => { x1: 0, x2: 0, y1: 0, y2: 0, }
  }
}

///|
/// The position spanned by the given properties of the data.
pub fn[A] from_props(
  xs : Array[(A) -> Double?],
  ys : Array[(A) -> Double?],
  data : Array[A],
) -> Position {
  fn values(vs : Array[(A) -> Double?], datum : A) -> Array[Double] {
    vs.filter_map(v => v(datum))
  }

  fn get_min(vs : Array[Double]) -> Double {
    if vs.is_empty() {
      0
    } else {
      vs.fold(init=vs[0], @helpers.fmin)
    }
  }

  fn get_max(vs : Array[Double]) -> Double {
    if vs.is_empty() {
      1
    } else {
      vs.fold(init=vs[0], @helpers.fmax)
    }
  }

  fold_position(
    datum => {
      let vs_x = values(xs, datum)
      let vs_y = values(ys, datum)
      {
        x1: get_min(vs_x),
        x2: get_max(vs_x),
        y1: get_min(vs_y),
        y2: get_max(vs_y),
      }
    },
    data,
  )
}

// PLANE

///|
/// The coordinate system of a chart: a horizontal and a vertical axis.
#derive(Eq, Debug)
pub(all) struct Plane {
  x : Axis
  y : Axis
}

///|
/// One dimension of a plane. `length` and the margins are in SVG units,
/// the rest in cartesian (data) units.
#derive(Eq, Debug)
pub(all) struct Axis {
  length : Double
  margin_min : Double
  margin_max : Double
  data_min : Double
  data_max : Double
  min : Double
  max : Double
  flip : Bool
}

///|
#derive(Eq, Debug)
pub(all) struct Limit {
  min : Double
  max : Double
}

// ID

///|
/// An id for the clip path. This needs to be unique for the particular
/// dimensions of the chart, but not necessarily for the whole document.
pub fn to_id(plane : Plane) -> String {
  fn num_to_str(n : Double) -> String {
    @helpers.float_to_string(n).replace_all(old=".", new="-")
  }

  [
    "elm-charts__id",
    num_to_str(plane.x.length),
    num_to_str(plane.x.min),
    num_to_str(plane.x.max),
    num_to_str(plane.x.margin_min),
    num_to_str(plane.x.margin_max),
    num_to_str(plane.y.length),
    num_to_str(plane.y.min),
    num_to_str(plane.y.max),
    num_to_str(plane.y.margin_min),
    num_to_str(plane.y.margin_max),
  ].join("_")
}

// TRANSLATION (ONE PLANE TO ANOTHER)

///|
pub fn convert_pos(
  top_level : Plane,
  plane : Plane,
  pos : Position,
) -> Position {
  {
    x1: convert_x(top_level, plane, pos.x1),
    x2: convert_x(top_level, plane, pos.x2),
    y1: convert_y(top_level, plane, pos.y1),
    y2: convert_y(top_level, plane, pos.y2),
  }
}

///|
pub fn convert_point(top_level : Plane, plane : Plane, pos : Point) -> Point {
  {
    x: convert_x(top_level, plane, pos.x),
    y: convert_y(top_level, plane, pos.y),
  }
}

///|
pub fn convert_x(top_level : Plane, plane : Plane, x : Double) -> Double {
  top_level.x.min + range(top_level.x) * ((x - plane.x.min) / range(plane.x))
}

///|
pub fn convert_y(top_level : Plane, plane : Plane, y : Double) -> Double {
  top_level.y.min + range(top_level.y) * ((y - plane.y.min) / range(plane.y))
}

// TRANSLATION (SVG / CARTESIAN)

///|
/// Scale a cartesian length to an SVG length (not a coordinate).
pub fn scale_svg_x(plane : Plane, value : Double) -> Double {
  let range_ = range(plane.x)
  (if plane.x.flip { range_ - value } else { value }) *
  inner_width(plane) /
  range_
}

///|
pub fn scale_svg_y(plane : Plane, value : Double) -> Double {
  let range_ = range(plane.y)
  (if plane.y.flip { range_ - value } else { value }) *
  inner_height(plane) /
  range_
}

///|
/// Translate a cartesian x-coordinate to its SVG x-coordinate.
pub fn to_svg_x(plane : Plane, value : Double) -> Double {
  scale_svg_x(plane, value - plane.x.min) + plane.x.margin_min
}

///|
/// Translate a cartesian y-coordinate to its SVG y-coordinate.
pub fn to_svg_y(plane : Plane, value : Double) -> Double {
  scale_svg_y(plane, plane.y.max - value) + plane.y.margin_min
}

///|
/// Scale an SVG length to a cartesian length (not a coordinate).
pub fn scale_cartesian_x(plane : Plane, value : Double) -> Double {
  value * range(plane.x) / inner_width(plane)
}

///|
pub fn scale_cartesian_y(plane : Plane, value : Double) -> Double {
  value * range(plane.y) / inner_height(plane)
}

///|
pub fn scale_cartesian(axis : Axis, value : Double) -> Double {
  value * range(axis) / inner_length(axis)
}

///|
/// Translate an SVG x-coordinate to its cartesian x-coordinate.
pub fn to_cartesian_x(plane : Plane, value : Double) -> Double {
  if plane.x.flip {
    range(plane.x) -
    scale_cartesian_x(plane, value - plane.x.margin_min) +
    plane.x.min
  } else {
    scale_cartesian_x(plane, value - plane.x.margin_min) + plane.x.min
  }
}

///|
/// Translate an SVG y-coordinate to its cartesian y-coordinate.
pub fn to_cartesian_y(plane : Plane, value : Double) -> Double {
  if plane.y.flip {
    scale_cartesian_y(plane, value - plane.y.margin_min) + plane.y.min
  } else {
    range(plane.y) -
    scale_cartesian_y(plane, value - plane.y.margin_min) +
    plane.y.min
  }
}

// FOR EVENT HANDLER

///|
/// Scale a radius when the chart is displayed at another size.
pub fn scale_radius(old : Plane, new : Plane, radius : Double) -> Double {
  radius * (inner_width(new) / inner_width(old))
}

// HELPERS

///|
/// The length of the axis in cartesian units (at least 1 if empty).
pub fn range(axis : Axis) -> Double {
  let diff = axis.max - axis.min
  if diff > 0 {
    diff
  } else {
    1
  }
}

///|
pub fn inner_width(plane : Plane) -> Double {
  inner_length(plane.x)
}

///|
pub fn inner_height(plane : Plane) -> Double {
  inner_length(plane.y)
}

///|
pub fn inner_length(axis : Axis) -> Double {
  @helpers.fmax(1, axis.length - axis.margin_min - axis.margin_max)
}
