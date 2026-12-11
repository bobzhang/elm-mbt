// Port of elm-charts `Internal.Svg`: the drawing primitives.

///|
pub using @coord {type Plane, type Axis, type Point, type Position}

///|
using @helpers {type Attribute, type Never}

///|
pub type Svg[Msg] = @vd.Node[Msg]

///|
pub type Html[Msg] = @vd.Node[Msg]

///|
fn fs(x : Double) -> String {
  @helpers.float_to_string(x)
}

///|
/// Embed attributes that can't produce messages.
pub fn[Msg] never_attrs(
  attrs : Array[@vd.Attribute[Never]],
) -> Array[@vd.Attribute[Msg]] {
  attrs.map(a => a.map(@helpers.never))
}

///|
/// Embed a view that can't produce messages (Elm's `Html.map never`).
pub fn[Msg] never_node(node : @vd.Node[Never]) -> @vd.Node[Msg] {
  node.map(@helpers.never)
}

///|
/// Elm's `withAttrs`: the default attributes followed by the custom ones.
fn[Msg] with_attrs(
  attrs : Array[@vd.Attribute[Never]],
  defaults : Array[@vd.Attribute[Msg]],
) -> Array[@vd.Attribute[Msg]] {
  [..defaults, ..never_attrs(attrs)]
}

///|
/// Clip an element to the chart area.
pub fn[Msg] within_chart_area(plane : Plane) -> @vd.Attribute[Msg] {
  @sa.clip_path("url(#" + @coord.to_id(plane) + ")")
}

///|
fn degrees(d : Double) -> Double {
  d * @math.PI / 180
}

///|
/// The plane used to draw legend symbols.
fn fake_plane(width : Double, height : Double) -> Plane {
  {
    x: {
      length: width,
      margin_min: 0,
      margin_max: 0,
      data_min: 0,
      data_max: 10,
      min: 0,
      max: 10,
      flip: false,
    },
    y: {
      length: height,
      margin_min: 0,
      margin_max: 0,
      data_min: 0,
      data_max: 10,
      min: 0,
      max: 10,
      flip: false,
    },
  }
}

// CONTAINER

///|
#derive(Eq, Debug)
pub(all) struct Viewport {
  width : Int32
  height : Int32
}

///|
pub(all) struct Container[Msg] {
  attrs : Array[@vd.Attribute[Msg]]
  html_attrs : Array[@vd.Attribute[Msg]]
  viewport : Viewport?
  events : Array[Event[Msg]]
}

///|
/// A chart event: `handler` gets the plane of the chart, the plane as
/// measured in the browser, and the searched point in cartesian coordinates.
pub(all) struct Event[Msg] {
  name : String
  handler : (Plane, Plane, Point) -> Msg
}

///|
pub fn[Msg] default_container() -> Container[Msg] {
  {
    attrs: [@vd.style("overflow", "visible")],
    html_attrs: [],
    viewport: None,
    events: [],
  }
}

///|
pub fn[Msg] container(
  plane : Plane,
  config : Container[Msg],
  below : Array[Html[Msg]],
  chart_els : Array[Svg[Msg]],
  above : Array[Html[Msg]],
) -> Html[Msg] {
  let html_attrs : Array[@vd.Attribute[Msg]] = [
    @ha.class("elm-charts__container-inner"),
    @ha.style("width", "100%"),
    @ha.style("height", "100%"),
    ..config.html_attrs,
  ]
  let view_box = match config.viewport {
    Some(vp) => "0 0 \{vp.width} \{vp.height}"
    None => "0 0 " + fs(plane.x.length) + " " + fs(plane.y.length)
  }
  let svg_attrs_size : Array[@vd.Attribute[Msg]] = [
    @sa.view_box(view_box),
    @ha.style("display", "block"),
  ]
  let chart_position : Array[@vd.Attribute[Msg]] = [
    @sa.x(fs(plane.x.margin_min)),
    @sa.y(fs(plane.y.margin_min)),
    @sa.width(fs(@coord.inner_width(plane))),
    @sa.height(fs(@coord.inner_height(plane))),
    @sa.fill("transparent"),
  ]
  let catcher = @s.rect(
    attrs=[
      ..chart_position,
      ..config.events.map(event => {
        @vd.on(event.name, Normal(decoder(plane, event.handler)))
      }),
    ],
  )
  let clip_path_defs = @s.defs([
    @s.clip_path(attrs=[@sa.id(@coord.to_id(plane))], [
      @s.rect(attrs=chart_position),
    ]),
  ])
  let chart = @s.svg(
    attrs=[..svg_attrs_size, ..config.attrs],
    [clip_path_defs, ..chart_els, catcher],
  )
  @h.div(
    attrs=[
      @ha.class("elm-charts__container"),
      @ha.style("position", "relative"),
    ],
    [@h.div(attrs=html_attrs, [..below, chart, ..above])],
  )
}

// TICK

///|
/// How tick values are generated.
pub(all) enum TickType {
  Floats
  Ints
  Times(@time.Zone)
}

///|
pub(all) struct Tick {
  color : String
  width : Double
  length : Double
  attrs : Array[@vd.Attribute[Never]]
}

///|
pub fn default_tick() -> Tick {
  { length: 5, color: "rgb(210, 210, 210)", width: 1, attrs: [], }
}

///|
pub fn[Msg] x_tick(plane : Plane, config : Tick, point : Point) -> Svg[Msg] {
  tick(plane, config, true, point)
}

///|
pub fn[Msg] y_tick(plane : Plane, config : Tick, point : Point) -> Svg[Msg] {
  tick(plane, config, false, point)
}

///|
pub fn[Msg] tick(
  plane : Plane,
  config : Tick,
  is_x : Bool,
  point : Point,
) -> Svg[Msg] {
  let x = @coord.to_svg_x(plane, point.x)
  let y = @coord.to_svg_y(plane, point.y)
  @s.line(
    attrs=with_attrs(config.attrs, [
      @sa.class("elm-charts__tick"),
      @sa.stroke(config.color),
      @sa.stroke_width(fs(config.width)),
      @sa.x1(fs(x)),
      @sa.x2(fs(x + (if is_x { 0 } else { -config.length }))),
      @sa.y1(fs(y)),
      @sa.y2(fs(y + (if is_x { config.length } else { 0 }))),
    ]),
  )
}
