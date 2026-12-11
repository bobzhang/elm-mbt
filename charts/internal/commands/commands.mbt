// Port of elm-charts `Internal.Commands`: SVG path commands.

///|
/// An SVG path command, in cartesian coordinates.
#derive(Eq, Debug)
pub(all) enum Command {
  Move(Double, Double)
  Line(Double, Double)
  CubicBeziers(Double, Double, Double, Double, Double, Double)
  CubicBeziersShort(Double, Double, Double, Double)
  QuadraticBeziers(Double, Double, Double, Double)
  QuadraticBeziersShort(Double, Double)
  Arc(Double, Double, Int32, Bool, Bool, Double, Double)
  Close
}

///|
/// The `d` attribute for the commands, translated to SVG coordinates.
pub fn description(
  plane : @coordinates.Plane,
  commands : Array[Command],
) -> String {
  commands.map(c => string_command(translate(plane, c))).join(" ")
}

///|
fn translate(plane : @coordinates.Plane, command : Command) -> Command {
  let tx = x => @coordinates.to_svg_x(plane, x)
  let ty = y => @coordinates.to_svg_y(plane, y)
  match command {
    Move(x, y) => Move(tx(x), ty(y))
    Line(x, y) => Line(tx(x), ty(y))
    CubicBeziers(cx1, cy1, cx2, cy2, x, y) =>
      CubicBeziers(tx(cx1), ty(cy1), tx(cx2), ty(cy2), tx(x), ty(y))
    CubicBeziersShort(cx1, cy1, x, y) =>
      CubicBeziersShort(tx(cx1), ty(cy1), tx(x), ty(y))
    QuadraticBeziers(cx1, cy1, x, y) =>
      QuadraticBeziers(tx(cx1), ty(cy1), tx(x), ty(y))
    QuadraticBeziersShort(x, y) => QuadraticBeziersShort(tx(x), ty(y))
    Arc(rx, ry, rot, large, sweep, x, y) =>
      Arc(rx, ry, rot, large, sweep, tx(x), ty(y))
    Close => Close
  }
}

///|
fn string_command(command : Command) -> String {
  match command {
    Move(x, y) => "M" + string_point(x, y)
    Line(x, y) => "L" + string_point(x, y)
    CubicBeziers(cx1, cy1, cx2, cy2, x, y) =>
      "C" +
      [string_point(cx1, cy1), string_point(cx2, cy2), string_point(x, y)].join(
        ",",
      )
    // Elm-charts prints the short cubic form with `Q` as well.
    CubicBeziersShort(cx1, cy1, x, y) =>
      "Q" + [string_point(cx1, cy1), string_point(x, y)].join(",")
    QuadraticBeziers(cx1, cy1, x, y) =>
      "Q" + [string_point(cx1, cy1), string_point(x, y)].join(",")
    QuadraticBeziersShort(x, y) => "T" + string_point(x, y)
    Arc(rx, ry, rot, large, sweep, x, y) =>
      "A " +
      [
        string_point(rx, ry),
        rot.to_string(),
        bool_int(large),
        bool_int(sweep),
        string_point(x, y),
      ].join(" ")
    Close => "Z"
  }
}

///|
fn string_point(x : Double, y : Double) -> String {
  @helpers.float_to_string(x) + " " + @helpers.float_to_string(y)
}

///|
fn bool_int(b : Bool) -> String {
  if b {
    "1"
  } else {
    "0"
  }
}
