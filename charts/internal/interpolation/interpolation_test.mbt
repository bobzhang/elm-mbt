///|
let plane : @coordinates.Plane = {
  x: {
    length: 100,
    margin_min: 0,
    margin_max: 0,
    data_min: 0,
    data_max: 10,
    min: 0,
    max: 10,
    flip: false,
  },
  y: {
    length: 100,
    margin_min: 0,
    margin_max: 0,
    data_min: 0,
    data_max: 10,
    min: 0,
    max: 10,
    flip: false,
  },
}

///|
let points : Array[@coordinates.Point] = [
  { x: 0, y: 0, },
  { x: 5, y: 10, },
  { x: 10, y: 5, },
]

///|
fn paths(sections : Array[Array[@commands.Command]]) -> Array[String] {
  sections.map(cmds => @commands.description(plane, cmds))
}

///|
test "linear" {
  debug_inspect(
    paths(@interpolation.linear([points, [{ x: 1, y: 1, }]])),
    content=(
      #|["L0 100 L50 0 L100 50", "L10 90"]
    ),
  )
}

///|
test "monotone" {
  debug_inspect(
    paths(@interpolation.monotone([points])),
    content=(
      #|["L0 100 C16.666666666666668 50,33.33333333333333 0,50 0 C66.66666666666667 0,83.33333333333334 50,100 50 L100 50"]
    ),
  )
}

///|
test "monotone with two points is a line" {
  debug_inspect(
    paths(@interpolation.monotone([[{ x: 0, y: 0, }, { x: 10, y: 10, }]])),
    content=(
      #|["L0 100 C33.333333333333336 100,66.66666666666666 0,100 0 L100 0"]
    ),
  )
}

///|
test "stepped" {
  debug_inspect(
    paths(@interpolation.stepped([points])),
    content=(
      #|["L0 100 L50 100 L50 0 L50 0 L100 0 L100 50"]
    ),
  )
}
