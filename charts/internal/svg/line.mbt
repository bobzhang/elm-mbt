// LINE

///|
pub(all) struct Line {
  x1 : Double?
  x2 : Double?
  y1 : Double?
  y2 : Double?
  x2_svg : Double?
  y2_svg : Double?
  x_off : Double
  y_off : Double
  tick_length : Double
  tick_direction : Double
  color : String
  width : Double
  dashed : Array[Double]
  opacity : Double
  break_ : Bool
  flip : Bool
  hide_overflow : Bool
  attrs : Array[@vd.Attribute[Never]]
}

///|
pub fn default_line() -> Line {
  {
    x1: None,
    x2: None,
    y1: None,
    y2: None,
    x2_svg: None,
    y2_svg: None,
    tick_length: 0,
    tick_direction: -90,
    x_off: 0,
    y_off: 0,
    color: "rgb(210, 210, 210)",
    width: 1,
    dashed: [],
    opacity: 1,
    break_: false,
    flip: false,
    hide_overflow: false,
    attrs: [],
  }
}

///|
pub fn[Msg] line(plane : Plane, config : Line) -> Svg[Msg] {
  let sx = v => @coord.scale_cartesian_x(plane, v)
  let sy = v => @coord.scale_cartesian_y(plane, v)
  let ((x1, x2), (y1, y2)) = match
    (
      (config.x1, config.x2),
      (config.y1, config.y2),
      (config.x2_svg, config.y2_svg),
    ) {
    // ONLY X
    ((Some(a), Some(b)), (None, None), _) =>
      ((a, b), (plane.y.min, plane.y.min))
    ((Some(a), None), (None, None), _) => ((a, a), (plane.y.min, plane.y.max))
    ((None, Some(b)), (None, None), _) => ((b, b), (plane.y.min, plane.y.max))
    // ONLY Y
    ((None, None), (Some(a), Some(b)), _) =>
      ((plane.x.min, plane.x.min), (a, b))
    ((None, None), (Some(a), None), _) => ((plane.x.min, plane.x.max), (a, a))
    ((None, None), (None, Some(b)), _) => ((plane.x.min, plane.x.max), (b, b))
    // MIXED
    ((None, Some(c)), (Some(a), Some(b)), _) => ((c, c), (a, b))
    ((Some(c), None), (Some(a), Some(b)), _) => ((c, c), (a, b))
    ((Some(a), Some(b)), (None, Some(c)), _) => ((a, b), (c, c))
    ((Some(a), Some(b)), (Some(c), None), _) => ((a, b), (c, c))
    // ONE FULL POINT
    (
      (Some(a), None)
      | (None, Some(a)),
      (None, Some(b))
      | (Some(b), None),
      offsets,
    ) =>
      match offsets {
        (None, None) => ((a, plane.x.max), (b, b))
        (Some(x_off), Some(y_off)) => ((a, a + sx(x_off)), (b, b + sy(y_off)))
        (Some(x_off), None) => ((a, a + sx(x_off)), (b, b))
        (None, Some(y_off)) => ((a, a), (b, b + sy(y_off)))
      }
    // NEITHER
    ((None, None), (None, None), _) =>
      ((plane.x.min, plane.x.max), (plane.y.min, plane.y.max))
    _ =>
      (
        (config.x1.unwrap_or(plane.x.min), config.x2.unwrap_or(plane.x.max)),
        (config.y1.unwrap_or(plane.y.min), config.y2.unwrap_or(plane.y.max)),
      )
  }
  let angle = degrees(config.tick_direction)
  let (tick_offset_x, tick_offset_y) = if config.tick_length > 0 {
    (
      sx(@math.cos(angle) * config.tick_length),
      sy(@math.sin(angle) * config.tick_length),
    )
  } else {
    (0.0, 0.0)
  }
  let x1_ = x1 + sx(config.x_off)
  let x2_ = x2 + sx(config.x_off)
  let y1_ = y1 - sy(config.y_off)
  let y2_ = y2 - sy(config.y_off)
  let cmds : Array[@c.Command] = []
  let (ax, ay, bx, by) = if config.flip {
    (x2_, y2_, x1_, y1_)
  } else {
    (x1_, y1_, x2_, y2_)
  }
  if config.tick_length > 0 {
    cmds.push(Move(ax + tick_offset_x, ay + tick_offset_y))
    cmds.push(Line(ax, ay))
  } else {
    cmds.push(Move(ax, ay))
  }
  if config.break_ {
    cmds.push(Line(ax, by))
    cmds.push(Line(bx, by))
  } else {
    cmds.push(Line(bx, by))
  }
  if config.tick_length > 0 {
    cmds.push(Line(bx + tick_offset_x, by + tick_offset_y))
  }
  let attrs : Array[@vd.Attribute[Msg]] = [
    @sa.class("elm-charts__line"),
    @sa.fill("transparent"),
    @sa.stroke(config.color),
    @sa.stroke_width(fs(config.width)),
    @sa.stroke_opacity(fs(config.opacity)),
    @sa.stroke_dasharray(config.dashed.map(fs).join(" ")),
    @sa.d(@c.description(plane, cmds)),
  ]
  if config.hide_overflow {
    attrs.push(within_chart_area(plane))
  }
  @s.path(attrs=with_attrs(config.attrs, attrs))
}

// RECT

///|
pub(all) struct Rect {
  x1 : Double?
  x2 : Double?
  y1 : Double?
  y2 : Double?
  color : String
  border : String
  border_width : Double
  opacity : Double
  hide_overflow : Bool
  attrs : Array[@vd.Attribute[Never]]
}

///|
pub fn default_rect() -> Rect {
  {
    x1: None,
    x2: None,
    y1: None,
    y2: None,
    color: "rgba(210, 210, 210, 0.5)",
    border: "rgba(210, 210, 210, 1)",
    border_width: 1,
    opacity: 1,
    hide_overflow: false,
    attrs: [],
  }
}

///|
pub fn[Msg] rect(plane : Plane, config : Rect) -> Svg[Msg] {
  let ((x1_, x2_), (y1_, y2_)) = match
    ((config.x1, config.x2), (config.y1, config.y2)) {
    // ONLY X
    ((Some(a), Some(b)), (None, None)) => ((a, b), (plane.y.min, plane.y.max))
    ((Some(a), None), (None, None)) => ((a, a), (plane.y.min, plane.y.max))
    ((None, Some(b)), (None, None)) => ((b, b), (plane.y.min, plane.y.max))
    // ONLY Y
    ((None, None), (Some(a), Some(b))) => ((plane.x.min, plane.x.min), (a, b))
    ((None, None), (Some(a), None)) => ((plane.x.min, plane.x.max), (a, a))
    ((None, None), (None, Some(b))) => ((plane.x.min, plane.x.max), (b, b))
    // MIXED
    ((None, Some(c)), (Some(a), Some(b))) => ((c, c), (a, b))
    ((Some(c), None), (Some(a), Some(b))) => ((c, c), (a, b))
    ((Some(a), Some(b)), (None, Some(c))) => ((a, b), (c, c))
    ((Some(a), Some(b)), (Some(c), None)) => ((a, b), (c, c))
    // NEITHER
    ((None, None), (None, None)) =>
      ((plane.x.min, plane.x.max), (plane.y.min, plane.y.max))
    _ =>
      (
        (config.x1.unwrap_or(plane.x.min), config.x2.unwrap_or(plane.x.max)),
        (config.y1.unwrap_or(plane.y.min), config.y2.unwrap_or(plane.y.max)),
      )
  }
  let cmds : Array[@c.Command] = [
    Move(x1_, y1_),
    Line(x1_, y1_),
    Line(x2_, y1_),
    Line(x2_, y2_),
    Line(x1_, y2_),
    Line(x1_, y1_),
  ]
  let attrs : Array[@vd.Attribute[Msg]] = [
    @sa.class("elm-charts__rect"),
    @sa.fill(config.color),
    @sa.fill_opacity(fs(config.opacity)),
    @sa.stroke(config.border),
    @sa.stroke_width(fs(config.border_width)),
    @sa.d(@c.description(plane, cmds)),
  ]
  if config.hide_overflow {
    attrs.push(within_chart_area(plane))
  }
  @s.path(attrs=with_attrs(config.attrs, attrs))
}
