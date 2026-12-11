// BAR

///|
pub(all) struct Bar {
  round_top : Double
  round_bottom : Double
  color : String
  border : String
  border_width : Double
  opacity : Double
  design : Design?
  attrs : Array[@vd.Attribute[Never]]
  highlight : Double
  highlight_width : Double
  highlight_color : String
}

///|
/// A fill pattern.
pub(all) enum Design {
  Striped(Array[Attribute[Pattern]])
  Dotted(Array[Attribute[Pattern]])
  Gradient(Array[String])
}

///|
pub(all) struct Pattern {
  color : String
  width : Double
  spacing : Double
  rotate : Double
}

///|
pub fn default_bar() -> Bar {
  {
    round_top: 0,
    round_bottom: 0,
    border: "white",
    border_width: 0,
    color: @helpers.pink,
    opacity: 1,
    design: None,
    attrs: [],
    highlight: 0,
    highlight_width: 10,
    highlight_color: "",
  }
}

///|
pub fn[Msg] bar(plane : Plane, config : Bar, point : Position) -> Svg[Msg] {
  let highlight_color = if config.highlight_color == "" {
    config.color
  } else {
    config.highlight_color
  }
  let border_width_car_x = @coord.scale_cartesian_x(
    plane,
    config.border_width / 2,
  )
  let border_width_car_y = @coord.scale_cartesian_y(
    plane,
    config.border_width / 2,
  )
  let pos : Position = {
    x1: @helpers.fmin(point.x1, point.x2) + border_width_car_x,
    x2: @helpers.fmax(point.x1, point.x2) - border_width_car_x,
    y1: @helpers.fmin(point.y1, point.y2) + border_width_car_y,
    y2: @helpers.fmax(point.y1, point.y2) - border_width_car_y,
  }
  let highlight_width_car_x = border_width_car_x +
    @coord.scale_cartesian_x(plane, config.highlight_width / 2)
  let highlight_width_car_y = border_width_car_y +
    @coord.scale_cartesian_y(plane, config.highlight_width / 2)
  let hpos : Position = {
    x1: pos.x1 - highlight_width_car_x,
    x2: pos.x2 + highlight_width_car_x,
    y1: pos.y1 - highlight_width_car_y,
    y2: pos.y2 + highlight_width_car_y,
  }
  let width = (pos.x2 - pos.x1).abs()
  let rounding_top = @coord.scale_svg_x(plane, width) *
    0.5 *
    @helpers.clamp(0, 1, config.round_top)
  let rounding_bottom = @coord.scale_svg_x(plane, width) *
    0.5 *
    @helpers.clamp(0, 1, config.round_bottom)
  let rtx = @coord.scale_cartesian_x(plane, rounding_top)
  let rty = @coord.scale_cartesian_y(plane, rounding_top)
  let rbx = @coord.scale_cartesian_x(plane, rounding_bottom)
  let rby = @coord.scale_cartesian_y(plane, rounding_bottom)
  let height = (pos.y2 - pos.y1).abs()
  let (round_top, round_bottom) = if height - rty * 0.8 - rby * 0.8 <= 0 ||
    width - rtx * 0.8 - rbx * 0.8 <= 0 {
    (0.0, 0.0)
  } else {
    (config.round_top, config.round_bottom)
  }
  let rt = rounding_top
  let rb = rounding_bottom
  let (commands, highlight_commands) : (Array[@c.Command], Array[@c.Command]) = if pos.y1 ==
    pos.y2 {
    ([], [])
  } else {
    match (round_top > 0, round_bottom > 0) {
      (false, false) =>
        (
          [
            Move(pos.x1, pos.y1),
            Line(pos.x1, pos.y2),
            Line(pos.x2, pos.y2),
            Line(pos.x2, pos.y1),
            Line(pos.x1, pos.y1),
          ],
          [
            Move(hpos.x1, pos.y1),
            Line(hpos.x1, hpos.y2),
            Line(hpos.x2, hpos.y2),
            Line(hpos.x2, pos.y1),
            // ^ outer
            Line(pos.x2, pos.y1),
            Line(pos.x2, pos.y2),
            Line(pos.x1, pos.y2),
            Line(pos.x1, pos.y1),
          ],
        )
      (true, false) =>
        (
          [
            Move(pos.x1, pos.y1),
            Line(pos.x1, pos.y2 - rty),
            Arc(rt, rt, -45, false, true, pos.x1 + rtx, pos.y2),
            Line(pos.x2 - rtx, pos.y2),
            Arc(rt, rt, -45, false, true, pos.x2, pos.y2 - rty),
            Line(pos.x2, pos.y1),
            Line(pos.x1, pos.y1),
          ],
          [
            Move(hpos.x1, pos.y1),
            Line(hpos.x1, hpos.y2 - rty),
            Arc(rt, rt, -45, false, true, hpos.x1 + rtx, hpos.y2),
            Line(hpos.x2 - rtx, hpos.y2),
            Arc(rt, rt, -45, false, true, hpos.x2, hpos.y2 - rty),
            Line(hpos.x2, pos.y1),
            // ^ outer
            Line(pos.x2, pos.y1),
            Line(pos.x2, pos.y2 - rty),
            Arc(rt, rt, -45, false, false, pos.x2 - rtx, pos.y2),
            Line(pos.x1 + rtx, pos.y2),
            Arc(rt, rt, -45, false, false, pos.x1, pos.y2 - rty),
            Line(pos.x1, pos.y1),
          ],
        )
      (false, true) =>
        (
          [
            Move(pos.x1 + rbx, pos.y1),
            Arc(rb, rb, -45, false, true, pos.x1, pos.y1 + rby),
            Line(pos.x1, pos.y2),
            Line(pos.x2, pos.y2),
            Line(pos.x2, pos.y1 + rby),
            Arc(rb, rb, -45, false, true, pos.x2 - rbx, pos.y1),
            Line(pos.x1 + rbx, pos.y1),
          ],
          [
            Move(hpos.x1 + rbx, hpos.y1),
            Arc(rb, rb, -45, false, true, hpos.x1, hpos.y1 + rby),
            Line(hpos.x1, hpos.y2),
            Line(hpos.x2, hpos.y2),
            Line(hpos.x2, hpos.y1 + rby),
            Arc(rb, rb, -45, false, true, hpos.x2 - rbx, hpos.y1),
            Line(hpos.x1 + rbx, hpos.y1),
            // ^ outer
            Line(pos.x2 - rbx, pos.y1),
            Arc(rb, rb, -45, false, false, pos.x2, pos.y1 + rby),
            Line(pos.x2, pos.y2),
            Line(pos.x1, pos.y2),
            Line(pos.x1, pos.y1 + rby),
            Line(pos.x2, pos.y1),
          ],
        )
      (true, true) =>
        (
          [
            Move(pos.x1 + rbx, pos.y1),
            Arc(rb, rb, -45, false, true, pos.x1, pos.y1 + rby),
            Line(pos.x1, pos.y2 - rty),
            Arc(rt, rt, -45, false, true, pos.x1 + rtx, pos.y2),
            Line(pos.x2 - rtx, pos.y2),
            Arc(rt, rt, -45, false, true, pos.x2, pos.y2 - rty),
            Line(pos.x2, pos.y1 + rby),
            Arc(rb, rb, -45, false, true, pos.x2 - rbx, pos.y1),
            Line(pos.x1 + rbx, pos.y1),
          ],
          [
            Move(hpos.x1 + rbx, hpos.y1),
            Arc(rb, rb, -45, false, true, hpos.x1, hpos.y1 + rby),
            Line(hpos.x1, hpos.y2 - rty),
            Arc(rt, rt, -45, false, true, hpos.x1 + rtx, hpos.y2),
            Line(hpos.x2 - rtx, hpos.y2),
            Arc(rt, rt, -45, false, true, hpos.x2, hpos.y2 - rty),
            Line(hpos.x2, hpos.y1 + rby),
            Arc(rb, rb, -45, false, true, hpos.x2 - rbx, hpos.y1),
            Line(hpos.x1 + rbx, hpos.y1),
            // ^ outer
            Line(pos.x2 - rbx, pos.y1),
            Arc(rb, rb, -45, false, false, pos.x2, pos.y1 + rby),
            Line(pos.x2, pos.y2 - rty),
            Arc(rt, rt, -45, false, false, pos.x2 - rtx, pos.y2),
            Line(pos.x1 + rtx, pos.y2),
            Arc(rt, rt, -45, false, false, pos.x1, pos.y2 - rty),
            Line(pos.x1, pos.y1 + rby),
            Line(pos.x2, pos.y1),
          ],
        )
    }
  }
  fn view_bar(
    fill : String,
    fill_opacity : Double,
    border : String,
    border_width : Double,
    stroke_opacity : Double,
    cmds : Array[@c.Command],
  ) -> Svg[Msg] {
    @s.path(
      attrs=with_attrs(config.attrs, [
        @sa.class("elm-charts__bar"),
        @sa.fill(fill),
        @sa.fill_opacity(fs(fill_opacity)),
        @sa.stroke(border),
        @sa.stroke_width(fs(border_width)),
        @sa.stroke_opacity(fs(stroke_opacity)),
        @sa.d(@c.description(plane, cmds)),
        within_chart_area(plane),
      ]),
    )
  }

  fn view_aura_bar(fill : String) -> Svg[Msg] {
    if config.highlight == 0 {
      view_bar(
        fill,
        config.opacity,
        config.border,
        config.border_width,
        1,
        commands,
      )
    } else {
      @s.g(attrs=[@sa.class("elm-charts__bar-with-highlight")], [
        view_bar(
          highlight_color,
          config.highlight,
          "transparent",
          0,
          0,
          highlight_commands,
        ),
        view_bar(
          fill,
          config.opacity,
          config.border,
          config.border_width,
          1,
          commands,
        ),
      ])
    }
  }

  match config.design {
    None => view_aura_bar(config.color)
    Some(design) => {
      let (pattern_defs, fill) = to_pattern(config.color, design)
      @s.g(attrs=[@sa.class("elm-charts__bar-with-pattern")], [
        pattern_defs,
        view_aura_bar(fill),
      ])
    }
  }
}

// PATTERN

///|
pub fn[Msg] to_pattern(
  default_color : String,
  design : Design,
) -> (Svg[Msg], String) {
  fn to_pattern_id(props : Array[String]) -> String {
    let kind = match design {
      Striped(_) => "striped"
      Dotted(_) => "dotted"
      Gradient(_) => "gradient"
    }
    ["elm-charts__pattern", kind, ..props]
    .join("-")
    .replace_all(old=" ", new="-")
    .replace_all(old=",", new="-")
    .replace_all(old=".", new="-")
    .replace_all(old=")", new="-")
    .replace_all(old="(", new="-")
  }

  fn to_pattern_defs(
    id : String,
    spacing : Double,
    rotate : Double,
    inside : Svg[Msg],
  ) -> Svg[Msg] {
    @s.defs([
      @s.pattern(
        attrs=[
          @sa.id(id),
          @sa.pattern_units("userSpaceOnUse"),
          @sa.width(fs(spacing)),
          @sa.height(fs(spacing)),
          @sa.pattern_transform("rotate(" + fs(rotate) + ")"),
        ],
        [inside],
      ),
    ])
  }

  let default_pattern : Pattern = {
    color: default_color,
    width: 3,
    spacing: 4,
    rotate: 45,
  }
  let (pattern_defs, pattern_id) = match design {
    Striped(edits) => {
      let config = @helpers.apply(edits, default_pattern)
      let the_id = to_pattern_id([
        config.color,
        fs(config.width),
        fs(config.spacing),
        fs(config.rotate),
      ])
      (
        to_pattern_defs(
          the_id,
          config.spacing,
          config.rotate,
          @s.line(attrs=[
            @sa.x1("0"),
            @sa.y("0"),
            @sa.x2("0"),
            @sa.y2(fs(config.spacing)),
            @sa.stroke(config.color),
            @sa.stroke_width(fs(config.width)),
          ]),
        ),
        the_id,
      )
    }
    Dotted(edits) => {
      let config = @helpers.apply(edits, default_pattern)
      let the_id = to_pattern_id([
        config.color,
        fs(config.width),
        fs(config.spacing),
        fs(config.rotate),
      ])
      (
        to_pattern_defs(
          the_id,
          config.spacing,
          config.rotate,
          @s.circle(attrs=[
            @sa.fill(config.color),
            @sa.cx(fs(config.width / 3)),
            @sa.cy(fs(config.width / 3)),
            @sa.r(fs(config.width / 3)),
          ]),
        ),
        the_id,
      )
    }
    Gradient(edits) => {
      let colors = if edits.is_empty() {
        [default_color, "white"]
      } else {
        edits
      }
      let the_id = to_pattern_id(colors)
      let total = colors.length()
      let to_percentage = (i : Int32) => {
        i.to_double() * 100 / (total - 1).to_double()
      }
      (
        @s.defs([
          @s.linear_gradient(
            attrs=[
              @sa.id(the_id),
              @sa.x1("0"),
              @sa.x2("0"),
              @sa.y1("0"),
              @sa.y2("1"),
            ],
            colors.mapi((i, c) => {
              @s.stop(attrs=[
                @sa.offset(fs(to_percentage(i)) + "%"),
                @sa.stop_color(c),
              ])
            }),
          ),
        ]),
        the_id,
      )
    }
  }
  (pattern_defs, "url(#" + pattern_id + ")")
}
