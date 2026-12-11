// TOOLTIP

///|
pub(all) struct Tooltip {
  direction : Direction?
  focal : ((Position) -> Position)?
  height : Double
  width : Double
  offset : Double
  arrow : Bool
  border : String
  background : String
}

///|
#derive(Eq, Debug)
pub(all) enum Direction {
  Top
  Left
  Right
  Bottom
  LeftOrRight
  TopOrBottom
}

///|
pub fn default_tooltip() -> Tooltip {
  {
    direction: None,
    focal: None,
    height: 0,
    width: 0,
    offset: 8,
    arrow: true,
    border: "#D8D8D8",
    background: "white",
  }
}

///|
pub fn[Msg] tooltip(
  plane : Plane,
  pos : Position,
  config : Tooltip,
  html_attrs : Array[@vd.Attribute[Never]],
  content : Array[Html[Never]],
) -> Html[Msg] {
  let distance_top = @coord.to_svg_y(plane, pos.y2)
  let distance_bottom = plane.y.length - @coord.to_svg_y(plane, pos.y1)
  let distance_left = @coord.to_svg_x(plane, pos.x2)
  let distance_right = plane.x.length - @coord.to_svg_x(plane, pos.x1)
  let direction : Direction = match config.direction {
    Some(LeftOrRight) =>
      if config.width > 0 {
        if distance_left > config.width + config.offset {
          Left
        } else {
          Right
        }
      } else if distance_left > distance_right {
        Left
      } else {
        Right
      }
    Some(TopOrBottom) =>
      if config.height > 0 {
        if distance_top > config.height + config.offset {
          Top
        } else {
          Bottom
        }
      } else if distance_top > distance_bottom {
        Top
      } else {
        Bottom
      }
    Some(dir) => dir
    None => {
      let is_largest = (a : Double, bs : Array[Double]) => {
        bs.iter().all(b => a >= b)
      }
      if is_largest(distance_top, [
          distance_bottom, distance_left, distance_right,
        ]) {
        Top
      } else if is_largest(distance_bottom, [
          distance_top, distance_left, distance_right,
        ]) {
        Bottom
      } else if is_largest(distance_left, [
          distance_top, distance_bottom, distance_right,
        ]) {
        Left
      } else {
        Right
      }
    }
  }
  let arrow_width = if config.arrow { 4.0 } else { 0.0 }
  let off = config.offset + arrow_width
  let (x_off, y_off, transformation, class_name) = match direction {
    Top => (0.0, off, "translate(-50%, -100%)", "elm-charts__tooltip-top")
    Bottom => (0.0, -off, "translate(-50%, 0%)", "elm-charts__tooltip-bottom")
    Left => (-off, 0.0, "translate(-100%, -50%)", "elm-charts__tooltip-left")
    Right => (off, 0.0, "translate(0, -50%)", "elm-charts__tooltip-right")
    LeftOrRight =>
      (-off, 0.0, "translate(0, -50%)", "elm-charts__tooltip-leftOrRight")
    TopOrBottom =>
      (0.0, off, "translate(-50%, -100%)", "elm-charts__tooltip-topOrBottom")
  }
  let children : Array[Html[Never]] = if config.arrow {
    [
      @h.node("style", [
        @h.text(
          tooltip_pointer_style(
            direction,
            class_name,
            config.background,
            config.border,
          ),
        ),
      ]),
      ..content,
    ]
  } else {
    content
  }
  let attributes : Array[@vd.Attribute[Never]] = [
    @ha.class(class_name),
    @ha.style("transform", transformation),
    @ha.style("padding", "5px 8px"),
    @ha.style("background", config.background),
    @ha.style("border", "1px solid " + config.border),
    @ha.style("border-radius", "3px"),
    @ha.style("pointer-events", "none"),
    ..html_attrs,
  ]
  let focal_pos = match config.focal {
    Some(focal) => focal(pos)
    None => pos
  }
  let focal_point = match direction {
    Top => @coord.top(focal_pos)
    Bottom => @coord.bottom(focal_pos)
    Left | LeftOrRight => @coord.left(focal_pos)
    Right | TopOrBottom => @coord.right(focal_pos)
  }
  never_node(
    position_html(
      plane,
      focal_point.x,
      focal_point.y,
      x_off,
      y_off,
      attributes,
      children,
    ),
  )
}

///|
fn tooltip_pointer_style(
  direction : Direction,
  class_name : String,
  background : String,
  border_color : String,
) -> String {
  let (a, b, c) = match direction {
    Top | TopOrBottom => ("right", "top", "left")
    Bottom => ("right", "bottom", "left")
    Left | LeftOrRight => ("bottom", "left", "top")
    Right => ("bottom", "right", "top")
  }
  let style =
    $|
    $|  .\{class_name}:before, .\{class_name}:after {
    $|    content: "";
    $|    position: absolute;
    $|    border-\{c}: 5px solid transparent;
    $|    border-\{a}: 5px solid transparent;
    $|    \{b}: 100%;
    $|    \{c}: 50%;
    $|    margin-\{c}: -5px;
    $|  }
    $|
    $|  .\{class_name}:after {
    $|    border-\{b}: 5px solid \{background};
    $|    margin-\{b}: -1px;
    $|    z-index: 1;
    $|    height: 0px;
    $|  }
    $|
    $|  .\{class_name}:before {
    $|    border-\{b}: 5px solid \{border_color};
    $|    height: 0px;
    $|  }
    $|  
  style
}
