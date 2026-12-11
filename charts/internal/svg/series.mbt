// SERIES

///|
pub(all) struct Interpolation {
  method_ : Method?
  color : String
  width : Double
  opacity : Double
  design : Design?
  dashed : Array[Double]
  attrs : Array[@vd.Attribute[Never]]
}

///|
#derive(Eq, Debug)
pub(all) enum Method {
  Linear
  Monotone
  Stepped
}

///|
pub fn default_interpolation() -> Interpolation {
  {
    method_: None,
    color: @helpers.pink,
    width: 1,
    opacity: 0,
    design: None,
    dashed: [],
    attrs: [],
  }
}

///|
pub fn default_area() -> Interpolation {
  { ..default_interpolation(), opacity: 0.2, }
}

///|
pub fn[Data, Msg] interpolation(
  plane : Plane,
  to_x : (Data) -> Double,
  to_y : (Data) -> Double?,
  config : Interpolation,
  data : Array[Data],
) -> Svg[Msg] {
  match config.method_ {
    None => @vd.text("")
    Some(m) =>
      @s.g(
        attrs=[@sa.class("elm-charts__interpolation-sections")],
        to_commands(m, to_x, to_y, data).map(section => {
          let (first, cmds, _) = section
          @s.path(
            attrs=with_attrs(config.attrs, [
              @sa.class("elm-charts__interpolation-section"),
              @sa.fill("transparent"),
              @sa.stroke(config.color),
              @sa.stroke_dasharray(config.dashed.map(fs).join(" ")),
              @sa.stroke_width(fs(config.width)),
              @sa.d(@c.description(plane, [Move(first.x, first.y), ..cmds])),
              within_chart_area(plane),
            ]),
          )
        }),
      )
  }
}

///|
/// The area under (or between) interpolated lines. With `to_y2` the area is
/// drawn between `to_y2` and `to_y`, otherwise down to zero.
pub fn[Data, Msg] area(
  plane : Plane,
  to_x : (Data) -> Double,
  to_y2 : ((Data) -> Double?)?,
  to_y : (Data) -> Double?,
  config : Interpolation,
  data : Array[Data],
) -> Svg[Msg] {
  let (pattern_defs, fill) : (Svg[Msg], String) = match config.design {
    None => (@vd.text(""), config.color)
    Some(design) => to_pattern(config.color, design)
  }
  fn view(cmds : Array[@c.Command]) -> Svg[Msg] {
    @s.path(
      attrs=with_attrs(config.attrs, [
        @sa.class("elm-charts__area-section"),
        @sa.fill(fill),
        @sa.fill_opacity(fs(config.opacity)),
        @sa.stroke_width("0"),
        @sa.fill_rule("evenodd"),
        @sa.d(@c.description(plane, cmds)),
        within_chart_area(plane),
      ]),
    )
  }

  if config.opacity <= 0 {
    return @vd.text("")
  }
  match config.method_ {
    None => @vd.text("")
    Some(m) => {
      let sections = match to_y2 {
        None =>
          to_commands(m, to_x, to_y, data).map(section => {
            let (first, cmds, end) = section
            view(
              [Move(first.x, 0), Line(first.x, first.y), ..cmds, Line(end.x, 0)],
            )
          })
        Some(to_y2) => {
          let bottoms = to_commands(m, to_x, to_y2, data)
          let tops = to_commands(m, to_x, to_y, data)
          let n = @cmp.minimum(bottoms.length(), tops.length())
          Array::makei(n, i => {
            let (first_bottom, cmds_bottom, _) = bottoms[i]
            let (first_top, cmds_top, end_top) = tops[i]
            view(
              [
                Move(first_bottom.x, first_bottom.y),
                Line(first_top.x, first_top.y),
                ..cmds_top,
                Move(first_bottom.x, first_bottom.y),
                ..cmds_bottom,
                Line(end_top.x, end_top.y),
              ],
            )
          })
        }
      }
      @s.g(
        attrs=[@sa.class("elm-charts__area-sections")],
        [pattern_defs, ..sections],
      )
    }
  }
}

///|
/// Split the data into sections of defined points (a missing y value breaks
/// the line) and interpolate each section: `(first, commands, last)`.
pub fn[Data] to_commands(
  m : Method,
  to_x : (Data) -> Double,
  to_y : (Data) -> Double?,
  data : Array[Data],
) -> Array[(Point, Array[@c.Command], Point)] {
  let points : Array[Array[Point]] = []
  for datum in data {
    match to_y(datum) {
      Some(y) => {
        let point : Point = { x: to_x(datum), y, }
        if points.is_empty() {
          points.push([point])
        } else {
          points[points.length() - 1].push(point)
        }
      }
      None => points.push([])
    }
  }
  let commands = match m {
    Linear => @interpolation.linear(points)
    Monotone => @interpolation.monotone(points)
    Stepped => @interpolation.stepped(points)
  }
  let result = []
  for i in 0..<@cmp.minimum(points.length(), commands.length()) {
    let ps = points[i]
    if ps.length() > 0 {
      result.push((ps[0], commands[i], ps[ps.length() - 1]))
    }
  }
  result
}

// DOTS

///|
pub(all) struct Dot {
  color : String
  opacity : Double
  size : Double
  border : String
  border_width : Double
  border_opacity : Double
  highlight : Double
  highlight_width : Double
  highlight_color : String
  shape : Shape?
  hide_overflow : Bool
}

///|
#derive(Eq, Debug)
pub(all) enum Shape {
  Circle
  Triangle
  Square
  Diamond
  Cross
  Plus
}

///|
pub fn default_dot() -> Dot {
  {
    color: @helpers.pink,
    opacity: 1,
    size: 6,
    border: "",
    border_width: 0,
    border_opacity: 1,
    highlight: 0,
    highlight_width: 5,
    highlight_color: "",
    shape: None,
    hide_overflow: false,
  }
}

///|
pub fn[Data, Msg] dot(
  plane : Plane,
  to_x : (Data) -> Double,
  to_y : (Data) -> Double,
  config : Dot,
  datum : Data,
) -> Svg[Msg] {
  let x_org = to_x(datum)
  let y_org = to_y(datum)
  let x_ = @coord.to_svg_x(plane, x_org)
  let y_ = @coord.to_svg_y(plane, y_org)
  let area_ = 2.0 * @math.PI * config.size
  let highlight_color = if config.highlight_color == "" {
    config.color
  } else {
    config.highlight_color
  }
  let show_dot = is_within_plane(plane, x_org, y_org) || config.hide_overflow
  let style_attrs : Array[@vd.Attribute[Msg]] = [
    @sa.stroke(if config.border == "" { config.color } else { config.border }),
    @sa.stroke_width(fs(config.border_width)),
    @sa.stroke_opacity(fs(config.border_opacity)),
    @sa.fill_opacity(fs(config.opacity)),
    @sa.fill(config.color),
    @sa.class("elm-charts__dot"),
  ]
  if config.hide_overflow {
    style_attrs.push(within_chart_area(plane))
  }
  let highlight_attrs : Array[@vd.Attribute[Msg]] = [
    @sa.stroke(highlight_color),
    @sa.stroke_width(fs(config.highlight_width)),
    @sa.stroke_opacity(fs(config.highlight)),
    @sa.fill("transparent"),
    @sa.class("elm-charts__dot-highlight"),
  ]
  fn view(
    to_el : (Array[@vd.Attribute[Msg]]) -> Svg[Msg],
    highlight_off : Double,
    to_attrs : (Double) -> Array[@vd.Attribute[Msg]],
  ) -> Svg[Msg] {
    if config.highlight > 0 {
      @s.g(attrs=[@sa.class("elm-charts__dot-container")], [
        to_el([..to_attrs(highlight_off), ..highlight_attrs]),
        to_el([..to_attrs(0), ..style_attrs]),
      ])
    } else {
      to_el([..to_attrs(0), ..style_attrs])
    }
  }

  if !show_dot {
    return @vd.text("")
  }
  let rotate_45 = "rotate(45 " + fs(x_) + " " + fs(y_) + ")"
  match config.shape {
    None => @vd.text("")
    Some(Circle) =>
      view(attrs => @s.circle(attrs~), config.highlight_width / 2, off => {
        let radius = (area_ / @math.PI).sqrt()
        [@sa.cx(fs(x_)), @sa.cy(fs(y_)), @sa.r(fs(radius + off))]
      })
    Some(Triangle) =>
      view(attrs => @s.path(attrs~), config.highlight_width, off => {
        [@sa.d(triangle_path(area_, off, x_, y_))]
      })
    Some(Square) =>
      view(attrs => @s.rect(attrs~), config.highlight_width, off => {
        let side_off = area_.sqrt() + off
        [
          @sa.x(fs(x_ - side_off / 2)),
          @sa.y(fs(y_ - side_off / 2)),
          @sa.width(fs(side_off)),
          @sa.height(fs(side_off)),
        ]
      })
    Some(Diamond) =>
      view(attrs => @s.rect(attrs~), config.highlight_width, off => {
        let side_off = area_.sqrt() + off
        [
          @sa.x(fs(x_ - side_off / 2)),
          @sa.y(fs(y_ - side_off / 2)),
          @sa.width(fs(side_off)),
          @sa.height(fs(side_off)),
          @sa.transform(rotate_45),
        ]
      })
    Some(Cross) =>
      view(attrs => @s.path(attrs~), config.highlight_width, off => {
        [@sa.d(plus_path(area_, off, x_, y_)), @sa.transform(rotate_45)]
      })
    Some(Plus) =>
      view(attrs => @s.path(attrs~), config.highlight_width, off => {
        [@sa.d(plus_path(area_, off, x_, y_))]
      })
  }
}

///|
/// The radius of a dot of the given size and shape.
pub fn to_radius(size : Double, shape : Shape) -> Double {
  let area_ = 2.0 * @math.PI * size
  match shape {
    Circle => (area_ / @math.PI).sqrt()
    Triangle => {
      let side = (area_ * 4 / 3.0.sqrt()).sqrt()
      3.0.sqrt() * side
    }
    Square | Diamond => area_.sqrt() / 2
    Cross | Plus => (area_ / 4).sqrt()
  }
}

///|
fn triangle_path(
  area_ : Double,
  off : Double,
  x_ : Double,
  y_ : Double,
) -> String {
  let side = (area_ * 4 / 3.0.sqrt()).sqrt() + off * 3.0.sqrt()
  let height = 3.0.sqrt() * side / 2
  let from_middle = height - @math.tan(degrees(30)) * side / 2
  [
    "M" + fs(x_) + " " + fs(y_ - from_middle),
    "l" + fs(-side / 2) + " " + fs(height),
    "h" + fs(side),
    "z",
  ].join(" ")
}

///|
fn plus_path(area_ : Double, off : Double, x_ : Double, y_ : Double) -> String {
  let side = (area_ / 4).sqrt() + off
  let r3 = side
  let r6 = side / 2
  [
    "M" + fs(x_ - r6) + " " + fs(y_ - r3 - r6 + off),
    "v" + fs(r3 - off),
    "h" + fs(-r3 + off),
    "v" + fs(r3),
    "h" + fs(r3 - off),
    "v" + fs(r3 - off),
    "h" + fs(r3),
    "v" + fs(-r3 + off),
    "h" + fs(r3 - off),
    "v" + fs(-r3),
    "h" + fs(-r3 + off),
    "v" + fs(-r3 + off),
    "h" + fs(-r3),
    "v" + fs(r3 - off),
  ].join(" ")
}

// HELPERS

///|
pub fn closest_to_zero(plane : Plane) -> Double {
  @helpers.clamp(plane.y.min, plane.y.max, 0)
}

///|
pub fn is_within_plane(plane : Plane, x : Double, y : Double) -> Bool {
  @helpers.clamp(plane.x.min, plane.x.max, x) == x &&
  @helpers.clamp(plane.y.min, plane.y.max, y) == y
}
