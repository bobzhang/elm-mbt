// Port of elm-charts `Internal.Interpolation`.

///|
using @coordinates {type Point}

///|
using @commands {type Command}

// LINEAR

///|
/// Straight lines through every point of each section.
pub fn linear(sections : Array[Array[Point]]) -> Array[Array[Command]] {
  sections.map(section => section.map(p => Command::Line(p.x, p.y)))
}

// MONOTONE

///|
priv enum Tangent {
  First
  Previous(Double)
}

///|
/// Monotone cubic interpolation (Steffen 1990): smooth curves which never
/// overshoot the data.
pub fn monotone(sections : Array[Array[Point]]) -> Array[Array[Command]] {
  // Elm folds from the right, threading the tangent from section to section.
  let result : Array[Array[Command]] = Array::make(sections.length(), [])
  let mut tangent = First
  for i = sections.length() - 1; i >= 0; i = i - 1 {
    let points = sections[i]
    if points.is_empty() {
      result[i] = []
    } else {
      let (t, commands) = monotone_part(points, tangent, [
        Line(points[0].x, points[0].y),
      ])
      tangent = t
      result[i] = commands
    }
  }
  result
}

///|
fn monotone_part(
  points : Array[Point],
  tangent : Tangent,
  commands : Array[Command],
) -> (Tangent, Array[Command]) {
  let mut tangent = tangent
  let mut i = 0
  let n = points.length()
  while n - i >= 3 {
    let p0 = points[i]
    let p1 = points[i + 1]
    let p2 = points[i + 2]
    match tangent {
      First => {
        let t1 = slope3(p0, p1, p2)
        let t0 = slope2(p0, p1, t1)
        commands.push(monotone_curve(p0, p1, t0, t1))
        tangent = Previous(t1)
      }
      Previous(t0) => {
        let t1 = slope3(p0, p1, p2)
        commands.push(monotone_curve(p0, p1, t0, t1))
        tangent = Previous(t1)
      }
    }
    i = i + 1
  }
  if n - i == 2 {
    let p0 = points[i]
    let p1 = points[i + 1]
    let t1 = slope3(p0, p1, p1)
    let t0 = match tangent {
      First => t1
      Previous(t0) => t0
    }
    commands.push(monotone_curve(p0, p1, t0, t1))
    commands.push(Line(p1.x, p1.y))
    tangent = Previous(t1)
  }
  (tangent, commands)
}

///|
fn monotone_curve(
  point0 : Point,
  point1 : Point,
  tangent0 : Double,
  tangent1 : Double,
) -> Command {
  let dx = (point1.x - point0.x) / 3
  CubicBeziers(
    point0.x + dx,
    point0.y + dx * tangent0,
    point1.x - dx,
    point1.y - dx * tangent1,
    point1.x,
    point1.y,
  )
}

///|
/// The slope of the tangent at `point1` (Hermite-type interpolation), based
/// on Steffen, M. 1990. A Simple Method for Monotonic Interpolation in One
/// Dimension.
fn slope3(point0 : Point, point1 : Point, point2 : Point) -> Double {
  let h0 = point1.x - point0.x
  let h1 = point2.x - point1.x
  let s0h = to_h(h0, h1)
  let s1h = to_h(h1, h0)
  let s0 = (point1.y - point0.y) / s0h
  let s1 = (point2.y - point1.y) / s1h
  let p = (s0 * h1 + s1 * h0) / (h0 + h1)
  let slope = (sign(s0) + sign(s1)) *
    @helpers.fmin(@helpers.fmin(s0.abs(), s1.abs()), 0.5 * p.abs())
  if slope.is_nan() {
    0
  } else {
    slope
  }
}

///|
fn to_h(h0 : Double, h1 : Double) -> Double {
  if h0 == 0 {
    if h1 < 0 {
      0.0 * -1.0
    } else {
      h1
    }
  } else {
    h0
  }
}

///|
/// A one-sided slope.
fn slope2(point0 : Point, point1 : Point, t : Double) -> Double {
  let h = point1.x - point0.x
  if h != 0 {
    (3 * (point1.y - point0.y) / h - t) / 2
  } else {
    t
  }
}

///|
fn sign(x : Double) -> Double {
  if x < 0 {
    -1
  } else {
    1
  }
}

// STEPPED

///|
/// Steps: horizontal, then vertical, between each pair of points.
pub fn stepped(sections : Array[Array[Point]]) -> Array[Array[Command]] {
  sections.map(section => {
    let result : Array[Command] = []
    for i = 0; i + 1 < section.length(); i = i + 1 {
      let a = section[i]
      let b = section[i + 1]
      result.push(Line(a.x, a.y))
      result.push(Line(b.x, a.y))
      result.push(Line(b.x, b.y))
    }
    result
  })
}
