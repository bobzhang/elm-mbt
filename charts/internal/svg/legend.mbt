// LEGENDS

///|
pub(all) struct Legends {
  alignment : Alignment
  anchor : Anchor?
  x_off : Double
  y_off : Double
  spacing : Double
  background : String
  border : String
  border_width : Double
  html_attrs : Array[@vd.Attribute[Never]]
}

///|
#derive(Eq, Debug)
pub(all) enum Alignment {
  Row
  Column
}

///|
#derive(Eq, Debug)
pub(all) enum Anchor {
  End
  Start
  Middle
}

///|
pub fn default_legends() -> Legends {
  {
    alignment: Row,
    anchor: None,
    spacing: 10,
    x_off: 0,
    y_off: 0,
    background: "",
    border: "",
    border_width: 0,
    html_attrs: [],
  }
}

///|
pub fn[Msg] legends_at(
  plane : Plane,
  x : Double,
  y : Double,
  config : Legends,
  children : Array[Html[Msg]],
) -> Html[Msg] {
  let (alignment_attrs, direction) : (Array[@vd.Attribute[Msg]], String) = match
    config.alignment {
    Row =>
      (
        [@ha.style("display", "flex"), @ha.style("align-items", "center")],
        "right",
      )
    Column =>
      (
        [
          @ha.style("display", "flex"),
          @ha.style("flex-direction", "column"),
          @ha.style("align-items", "baseline"),
        ],
        "bottom",
      )
  }
  let other_attrs : Array[@vd.Attribute[Msg]] = [
    @ha.class("elm-charts__legends"),
    @ha.style("background", config.background),
    @ha.style("border-color", config.border),
    @ha.style("border-width", fs(config.border_width) + "px"),
    @ha.style("border-style", "solid"),
  ]
  let padding_style =
    $| .elm-charts__legends .elm-charts__legend {
    $|              margin-\{direction}:\{fs(config.spacing)}px;
    $|            }
    $|
    $|            .elm-charts__legends .elm-charts__legend:last-child {
    $|              margin-\{direction}: 0px;
    $|            }
    $|        
  let anchor_attrs : Array[@vd.Attribute[Msg]] = match config.anchor {
    None | Some(Start) => [@ha.style("transform", "translate(-0%, 0%)")]
    Some(End) => [@ha.style("transform", "translate(-100%, 0%)")]
    Some(Middle) => [@ha.style("transform", "translate(-50%, 0%)")]
  }
  position_html(
    plane,
    x,
    y,
    config.x_off,
    -config.y_off,
    [
      ..anchor_attrs,
      ..alignment_attrs,
      ..other_attrs,
      ..never_attrs(config.html_attrs),
    ],
    [@h.node("style", [@h.text(padding_style)]), ..children],
  )
}

// LEGEND

///|
pub(all) struct Legend {
  x_off : Double
  y_off : Double
  width : Double
  height : Double
  font_size : Int32?
  color : String
  spacing : Double
  title : String
  html_attrs : Array[@vd.Attribute[Never]]
}

///|
pub fn default_bar_legend() -> Legend {
  {
    x_off: 0,
    y_off: 0,
    width: 10,
    height: 10,
    font_size: None,
    color: "#808BAB",
    spacing: 10,
    title: "",
    html_attrs: [],
  }
}

///|
pub fn default_line_legend() -> Legend {
  {
    x_off: 0,
    y_off: 0,
    width: 30,
    height: 16,
    font_size: None,
    color: "#808BAB",
    spacing: 10,
    title: "",
    html_attrs: [],
  }
}

///|
fn[Msg] legend_label(config : Legend) -> Html[Msg] {
  let attrs : Array[@vd.Attribute[Msg]] = []
  match config.font_size {
    Some(size) => attrs.push(@ha.style("font-size", "\{size}px"))
    None => ()
  }
  attrs.push(@ha.style("margin-left", fs(config.spacing) + "px"))
  attrs.push(@ha.class("elm-charts__legend__label"))
  @h.div(attrs~, [@h.text(config.title)])
}

///|
fn[Msg] legend_container(
  config : Legend,
  symbol : Array[Svg[Msg]],
) -> Html[Msg] {
  @h.div(
    attrs=[
      @ha.class("elm-charts__legend"),
      @ha.style("display", "flex"),
      @ha.style("align-items", "center"),
      ..never_attrs(config.html_attrs),
    ],
    [
      @s.svg(
        attrs=[@sa.width(fs(config.width)), @sa.height(fs(config.height))],
        symbol,
      ),
      legend_label(config),
    ],
  )
}

///|
pub fn[Msg] bar_legend(config : Legend, bar_config : Bar) -> Html[Msg] {
  let plane = fake_plane(config.width, config.height)
  legend_container(config, [
    bar(plane, bar_config, { x1: 0, y1: 0, x2: 10, y2: 10, }),
  ])
}

///|
pub fn[Msg] line_legend(
  config : Legend,
  inter_config : Interpolation,
  dot_config : Dot,
) -> Html[Msg] {
  let plane = fake_plane(config.width, config.height)
  let points : Array[Point] = [{ x: 0, y: 5, }, { x: 10, y: 5, }]
  legend_container(config, [
    interpolation(
      plane,
      (p : Point) => p.x,
      (p : Point) => Some(p.y),
      inter_config,
      points,
    ),
    area(
      plane,
      (p : Point) => p.x,
      None,
      (p : Point) => Some(p.y),
      inter_config,
      points,
    ),
    dot(
      plane,
      (p : Point) => p.x,
      (p : Point) => p.y,
      dot_config,
      ({ x: 5, y: 5, } : Point),
    ),
  ])
}
