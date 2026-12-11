///|
fn axis(length : Double, min : Double, max : Double) -> @coordinates.Axis {
  {
    length,
    margin_min: 10,
    margin_max: 10,
    data_min: min,
    data_max: max,
    min,
    max,
    flip: false,
  }
}

///|
let plane : @coordinates.Plane = { x: axis(220, 0, 10), y: axis(120, -5, 5), }

///|
test "svg <-> cartesian" {
  // 200px of inner width for 10 units, 100px of inner height for 10 units.
  inspect(@coordinates.to_svg_x(plane, 0), content="10")
  inspect(@coordinates.to_svg_x(plane, 5), content="110")
  inspect(@coordinates.to_svg_y(plane, 5), content="10")
  inspect(@coordinates.to_svg_y(plane, -5), content="110")
  inspect(@coordinates.to_cartesian_x(plane, 110), content="5")
  inspect(@coordinates.to_cartesian_y(plane, 10), content="5")
  inspect(@coordinates.scale_svg_x(plane, 1), content="20")
  inspect(@coordinates.scale_cartesian_y(plane, 10), content="1")
  inspect(@coordinates.inner_width(plane), content="200")
  inspect(@coordinates.range(plane.y), content="10")
}

///|
test "flipped axis" {
  let flipped = { ..plane, x: { ..plane.x, flip: true, }, }
  inspect(@coordinates.to_svg_x(flipped, 0), content="210")
  inspect(@coordinates.to_cartesian_x(flipped, 210), content="0")
}

///|
test "positions" {
  let pos : @coordinates.Position = { x1: 0, x2: 4, y1: 2, y2: 6, }
  debug_inspect(@coordinates.center(pos), content="{ x: 2, y: 4 }")
  debug_inspect(@coordinates.top_left(pos), content="{ x: 0, y: 6 }")
  debug_inspect(
    @coordinates.fold_position(p => p, [pos, { x1: -1, x2: 2, y1: 3, y2: 9, }]),
    content="{ x1: -1, x2: 4, y1: 2, y2: 9 }",
  )
}

///|
test "convert between planes" {
  let other = { ..plane, y: axis(120, 0, 100), }
  // 50 on the other plane is in the middle, which is 0 on this one.
  inspect(@coordinates.convert_y(plane, other, 50), content="0")
  inspect(@coordinates.convert_x(plane, other, 3), content="3")
}
