// EVENTS

///|
fn closest_point(pos : Position, searched : Point) -> Point {
  {
    x: @helpers.clamp(pos.x1, pos.x2, searched.x),
    y: @helpers.clamp(pos.y1, pos.y2, searched.y),
  }
}

///|
/// Squared distance in SVG units: enough to compare distances.
fn distance_points(plane : Plane, searched : Point, point : Point) -> Double {
  let dx = distance_x(plane, searched, point)
  let dy = distance_y(plane, searched, point)
  dx * dx + dy * dy
}

///|
fn within_radius(
  plane : Plane,
  radius : Double,
  searched : Point,
  point : Point,
) -> Bool {
  distance_points(plane, searched, point) <= radius * radius
}

///|
fn within_radius_x(
  plane : Plane,
  radius : Double,
  searched : Point,
  point : Point,
) -> Bool {
  distance_x(plane, searched, point) <= radius
}

///|
fn distance_x(plane : Plane, searched : Point, point : Point) -> Double {
  (@coord.to_svg_x(plane, point.x) - @coord.to_svg_x(plane, searched.x)).abs()
}

///|
fn distance_y(plane : Plane, searched : Point, point : Point) -> Double {
  (@coord.to_svg_y(plane, point.y) - @coord.to_svg_y(plane, searched.y)).abs()
}

///|
/// The items nearest to the searched point (several if equally near).
pub fn[A] get_nearest(
  to_position : (A) -> Position,
  items : Array[A],
  _old_plane : Plane,
  plane : Plane,
  searched : Point,
) -> Array[A] {
  let to_point = i => closest_point(to_position(i), searched)
  let distance = item => distance_points(plane, searched, to_point(item))
  // `all_closest` is kept in reverse order, like Elm's list.
  let mut all_closest : Array[A] = []
  for item in items {
    if all_closest.is_empty() {
      all_closest = [item]
    } else {
      let closest = all_closest[all_closest.length() - 1]
      if to_point(closest) == to_point(item) {
        all_closest.push(item)
      } else if distance(closest) > distance(item) {
        all_closest = [item]
      }
    }
  }
  all_closest.rev_in_place()
  keep_one(to_position, all_closest)
}

///|
/// The items nearest to the searched point, measured horizontally only.
pub fn[A] get_nearest_x(
  to_position : (A) -> Position,
  items : Array[A],
  _old_plane : Plane,
  plane : Plane,
  searched : Point,
) -> Array[A] {
  let to_point = i => closest_point(to_position(i), searched)
  let distance = item => distance_x(plane, searched, to_point(item))
  let mut all_closest : Array[A] = []
  for item in items {
    if all_closest.is_empty() {
      all_closest = [item]
    } else {
      let closest = all_closest[all_closest.length() - 1]
      if to_point(closest).x == to_point(item).x {
        all_closest.push(item)
      } else if distance(closest) > distance(item) {
        all_closest = [item]
      }
    }
  }
  all_closest
}

///|
pub fn[A] get_nearest_within(
  radius : Double,
  to_position : (A) -> Position,
  items : Array[A],
  old_plane : Plane,
  plane : Plane,
  searched : Point,
) -> Array[A] {
  let scaled_radius = @coord.scale_radius(old_plane, plane, radius)
  get_nearest(to_position, items, old_plane, plane, searched).filter(item => {
    within_radius(
      plane,
      scaled_radius,
      searched,
      closest_point(to_position(item), searched),
    )
  })
}

///|
pub fn[A] get_nearest_within_x(
  radius : Double,
  to_position : (A) -> Position,
  items : Array[A],
  old_plane : Plane,
  plane : Plane,
  searched : Point,
) -> Array[A] {
  let scaled_radius = @coord.scale_radius(old_plane, plane, radius)
  get_nearest_x(to_position, items, old_plane, plane, searched).filter(item => {
    within_radius_x(
      plane,
      scaled_radius,
      searched,
      closest_point(to_position(item), searched),
    )
  })
}

///|
pub fn[A] get_all_within(
  radius : Double,
  to_position : (A) -> Position,
  items : Array[A],
  old_plane : Plane,
  plane : Plane,
  searched : Point,
) -> Array[A] {
  let scaled_radius = @coord.scale_radius(old_plane, plane, radius)
  items.filter(item => {
    within_radius(
      plane,
      scaled_radius,
      searched,
      closest_point(to_position(item), searched),
    )
  })
}

///|
/// The nearest items and the other items within the radius of the nearest.
pub fn[A] get_nearest_and_nearby(
  radius : Double,
  to_position : (A) -> Position,
  items : Array[A],
  old_plane : Plane,
  plane : Plane,
  searched : Point,
) -> (Array[A], Array[A]) {
  let to_point = i => closest_point(to_position(i), searched)
  let scaled_radius = @coord.scale_radius(old_plane, plane, radius)
  if items.is_empty() {
    return ([], [])
  }
  let mut nearest = items[0]
  let mut nearest_dis = distance_points(plane, searched, to_point(nearest))
  // Both kept in reverse order, like Elm's lists.
  let mut equals : Array[A] = []
  let mut others : Array[A] = []
  for i in 1..<items.length() {
    let item = items[i]
    let dis = distance_points(plane, searched, to_point(item))
    if to_point(nearest) == to_point(item) {
      equals.push(item)
    } else if nearest_dis > dis {
      // others = nearest :: equals ++ others
      let new_others = others.copy()
      new_others.append(equals)
      new_others.push(nearest)
      others = new_others
      nearest = item
      nearest_dis = dis
      equals = []
    } else {
      others.push(item)
    }
  }
  equals.rev_in_place()
  others.rev_in_place()
  let center = @coord.center(to_position(nearest))
  (
    [nearest, ..equals],
    others.filter(item => {
      within_radius(
        plane,
        scaled_radius,
        center,
        closest_point(to_position(item), center),
      )
    }),
  )
}

///|
/// Of items with different positions, keep the ones with the smallest area.
fn[A] keep_one(to_position : (A) -> Position, items : Array[A]) -> Array[A] {
  let to_area = a => {
    let pos = to_position(a)
    (pos.x1 - pos.x2) * (pos.y1 - pos.y2)
  }
  // Elm: List.foldr func [] >> List.reverse, where acc is built by consing.
  let mut acc : Array[A] = [] // reversed: head is the last element
  for i = items.length() - 1; i >= 0; i = i - 1 {
    let one = items[i]
    if acc.is_empty() {
      acc = [one]
    } else {
      let other = acc[acc.length() - 1]
      if to_position(other) == to_position(one) {
        acc.push(one)
      } else if to_area(other) > to_area(one) {
        acc = [one]
      }
    }
  }
  // acc reversed (head last) -> Elm list is reverse of acc; then List.reverse.
  acc
}

// EVENTS / DECODER

///|
/// A rectangle measured in the browser.
#derive(Eq, Debug)
pub(all) struct Rectangle {
  top : Double
  left : Double
  width : Double
  height : Double
}

///|
/// Decode a mouse event into a message. The event is converted to the
/// cartesian coordinates of the chart, taking into account the size the
/// chart is actually displayed at.
pub fn[Msg] decoder(
  plane : Plane,
  to_msg : (Plane, Plane, Point) -> Msg,
) -> (@vd.Value) -> Msg? {
  event => {
    guard event.field("pageX").bind(v => v.as_double()) is Some(mouse_x) &&
      event.field("pageY").bind(v => v.as_double()) is Some(mouse_y) &&
      event.field("target").bind(decode_position) is Some(box) else {
      None
    }
    let width_percent = box.width / plane.x.length
    let height_percent = box.height / plane.y.length
    let new_plane : Plane = {
      x: {
        ..plane.x,
        length: box.width,
        margin_min: plane.x.margin_min * width_percent,
        margin_max: plane.x.margin_max * width_percent,
      },
      y: {
        ..plane.y,
        length: box.height,
        margin_min: plane.y.margin_min * height_percent,
        margin_max: plane.y.margin_max * height_percent,
      },
    }
    let searched = from_svg(new_plane, {
      x: mouse_x - box.left,
      y: mouse_y - box.top,
    })
    Some(to_msg(plane, new_plane, searched))
  }
}

///|
/// The bounding rectangle of the element, or of its closest ancestor which
/// is an HTML element (SVG elements have no `offset*` properties).
pub fn decode_position(element : @vd.Value) -> Rectangle? {
  match bounding_client_rect(element) {
    Some(rect) => Some(rect)
    None =>
      match element.field("parentElement") {
        Some(parent) if !parent.is_null() => decode_position(parent)
        _ => None
      }
  }
}

///|
fn number_field(v : @vd.Value, name : String) -> Double? {
  v.field(name).bind(x => x.as_double())
}

///|
/// Port of elm-dom's `boundingClientRect`: sums `offsetLeft - scrollLeft`
/// (and the same vertically) up the chain of `offsetParent`s.
pub fn bounding_client_rect(element : @vd.Value) -> Rectangle? {
  guard number_field(element, "offsetWidth") is Some(width) &&
    number_field(element, "offsetHeight") is Some(height) &&
    offset_position(element, 0, 0) is Some((left, top)) else {
    None
  }
  Some({ top, left, width, height, })
}

///|
fn offset_position(
  element : @vd.Value,
  x : Double,
  y : Double,
) -> (Double, Double)? {
  guard number_field(element, "scrollLeft") is Some(scroll_left) &&
    number_field(element, "scrollTop") is Some(scroll_top) &&
    number_field(element, "offsetLeft") is Some(offset_left) &&
    number_field(element, "offsetTop") is Some(offset_top) else {
    None
  }
  let x_ = x + offset_left - scroll_left
  let y_ = y + offset_top - scroll_top
  match element.field("offsetParent") {
    Some(parent) if parent.is_null() => Some((x_, y_))
    Some(parent) => offset_position(parent, x_, y_)
    None => None
  }
}

// SYSTEM

///|
/// Translate a point in SVG coordinates to cartesian coordinates.
pub fn from_svg(plane : Plane, point : Point) -> Point {
  {
    x: @coord.to_cartesian_x(plane, point.x),
    y: @coord.to_cartesian_y(plane, point.y),
  }
}

///|
/// Translate a point in cartesian coordinates to SVG coordinates.
pub fn from_cartesian(plane : Plane, point : Point) -> Point {
  { x: @coord.to_svg_x(plane, point.x), y: @coord.to_svg_y(plane, point.y), }
}

///|
pub fn length_in_svg_x(plane : Plane, value : Double) -> Double {
  @coord.scale_svg_x(plane, value)
}

///|
pub fn length_in_svg_y(plane : Plane, value : Double) -> Double {
  @coord.scale_svg_y(plane, value)
}

///|
pub fn length_in_cartesian_x(plane : Plane, value : Double) -> Double {
  @coord.scale_cartesian_x(plane, value)
}

///|
pub fn length_in_cartesian_y(plane : Plane, value : Double) -> Double {
  @coord.scale_cartesian_y(plane, value)
}
