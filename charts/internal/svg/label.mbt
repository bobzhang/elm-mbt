// LABEL

///|
pub(all) struct Label {
  x_off : Double
  y_off : Double
  border : String
  border_width : Double
  font_size : Int32?
  color : String
  anchor : Anchor?
  rotate : Double
  uppercase : Bool
  hide_overflow : Bool
  attrs : Array[@vd.Attribute[Never]]
  ellipsis : Ellipsis?
}

///|
/// Size of the box of an HTML label cut off with an ellipsis.
#derive(Eq, Debug)
pub(all) struct Ellipsis {
  width : Double
  height : Double
}

///|
pub fn default_label() -> Label {
  {
    x_off: 0,
    y_off: 0,
    border: "white",
    border_width: 0,
    font_size: None,
    color: "#808BAB",
    anchor: None,
    rotate: 0,
    uppercase: false,
    hide_overflow: false,
    attrs: [],
    ellipsis: None,
  }
}

///|
pub fn[Msg] label(
  plane : Plane,
  config : Label,
  inner : Array[Svg[Msg]],
  point : Point,
) -> Svg[Msg] {
  let with_overflow_wrap = (el : Svg[Msg]) => {
    if config.hide_overflow {
      @s.g(attrs=[within_chart_area(plane)], [el])
    } else {
      el
    }
  }
  match config.ellipsis {
    None => {
      let font_style = match config.font_size {
        Some(size) => "font-size: \{size}px;"
        None => ""
      }
      let anchor_style = match config.anchor {
        None | Some(Middle) => "text-anchor: middle;"
        Some(End) => "text-anchor: end;"
        Some(Start) => "text-anchor: start;"
      }
      let uppercase_style = if config.uppercase {
        "text-transform: uppercase;"
      } else {
        ""
      }
      with_overflow_wrap(
        @s.text_(
          attrs=with_attrs(config.attrs, [
            @sa.class("elm-charts__label"),
            @sa.stroke(config.border),
            @sa.stroke_width(fs(config.border_width)),
            @sa.fill(config.color),
            position(
              plane,
              -config.rotate,
              point.x,
              point.y,
              config.x_off,
              config.y_off,
            ),
            @sa.style(
              [
                "pointer-events: none;", font_style, anchor_style, uppercase_style,
              ].join(" "),
            ),
          ]),
          [@s.tspan(inner)],
        ),
      )
    }
    Some(ellipsis) => {
      let x_off_with_anchor = match config.anchor {
        None | Some(Middle) => config.x_off - ellipsis.width / 2
        Some(End) => config.x_off - ellipsis.width
        Some(Start) => config.x_off
      }
      let div_attrs : Array[@vd.Attribute[Msg]] = [
        @ha.attribute("xmlns", "http://www.w3.org/1999/xhtml"),
        @ha.style("white-space", "nowrap"),
        @ha.style("overflow", "hidden"),
        @ha.style("text-overflow", "ellipsis"),
        @ha.style("height", "100%"),
        @ha.style("pointer-events", "none"),
        @ha.style("color", config.color),
      ]
      match config.font_size {
        Some(size) => div_attrs.push(@ha.style("font-size", "\{size}px"))
        None => ()
      }
      if config.uppercase {
        div_attrs.push(@ha.style("text-transform", "uppercase"))
      }
      div_attrs.push(
        @ha.style(
          "text-align",
          match config.anchor {
            None | Some(Middle) => "center"
            Some(End) => "right"
            Some(Start) => "left"
          },
        ),
      )
      with_overflow_wrap(
        @s.foreign_object(
          attrs=with_attrs(config.attrs, [
            @sa.class("elm-charts__label"),
            @sa.class("elm-charts__html-label"),
            @sa.width(fs(ellipsis.width)),
            @sa.height(fs(ellipsis.height)),
            position(
              plane,
              -config.rotate,
              point.x,
              point.y,
              x_off_with_anchor,
              config.y_off - 10,
            ),
          ]),
          [@h.div(attrs=div_attrs, inner)],
        ),
      )
    }
  }
}

// ARROW

///|
pub(all) struct Arrow {
  x_off : Double
  y_off : Double
  color : String
  width : Double
  length : Double
  rotate : Double
  attrs : Array[@vd.Attribute[Never]]
}

///|
pub fn default_arrow() -> Arrow {
  {
    x_off: 0,
    y_off: 0,
    color: "rgb(210, 210, 210)",
    width: 4,
    length: 7,
    rotate: 0,
    attrs: [],
  }
}

///|
pub fn[Msg] arrow(plane : Plane, config : Arrow, point : Point) -> Svg[Msg] {
  let points = "0,0 " +
    fs(config.length) +
    "," +
    fs(config.width) +
    " 0, " +
    fs(config.width * 2)
  let commands = "rotate(" +
    fs(config.rotate) +
    ") translate(0 " +
    fs(-config.width) +
    ") "
  @s.g(
    attrs=[
      @sa.class("elm-charts__arrow"),
      position(plane, 0, point.x, point.y, config.x_off, config.y_off),
    ],
    [
      @s.polygon(
        attrs=with_attrs(config.attrs, [
          @sa.fill(config.color),
          @sa.points(points),
          @sa.transform(commands),
        ]),
      ),
    ],
  )
}

// POSITIONING

///|
/// A `transform` attribute placing an element at a point of the plane.
pub fn[Msg] position(
  plane : Plane,
  rotation : Double,
  x : Double,
  y : Double,
  x_off : Double,
  y_off : Double,
) -> @vd.Attribute[Msg] {
  @sa.transform(
    "translate(" +
    fs(@coord.to_svg_x(plane, x) + x_off) +
    "," +
    fs(@coord.to_svg_y(plane, y) + y_off) +
    ") rotate(" +
    fs(rotation) +
    ")",
  )
}

///|
/// An absolutely positioned HTML element placed at a point of the plane.
pub fn[Msg] position_html(
  plane : Plane,
  x : Double,
  y : Double,
  x_off : Double,
  y_off : Double,
  attrs : Array[@vd.Attribute[Msg]],
  content : Array[Html[Msg]],
) -> Html[Msg] {
  let x_percentage = (@coord.to_svg_x(plane, x) + x_off) * 100 / plane.x.length
  let y_percentage = (@coord.to_svg_y(plane, y) - y_off) * 100 / plane.y.length
  @h.div(
    attrs=[
      @ha.style("left", fs(x_percentage) + "%"),
      @ha.style("top", fs(y_percentage) + "%"),
      @ha.style("margin-right", "-400px"),
      @ha.style("position", "absolute"),
      ..attrs,
    ],
    content,
  )
}
