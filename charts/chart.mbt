// Port of elm-charts `Chart`: the chart container and its elements.
//
// The configuration mirrors the pattern of HTML elements and attributes:
//
//   @chart.chart(attrs=[@ca.height(300), @ca.width(300)], [
//     @chart.x_labels(),
//     @chart.y_labels(),
//     @chart.bars(data, [@chart.bar(d => d.income, attrs=[@ca.color(@ca.red)])]),
//   ])
//
// Elements live in this package, attributes in `Chart.Attributes` (`@ca`),
// events in `Chart.Events` (`@ce`), functions for rendered items in
// `Chart.Item` (`@ci`) and drawing primitives in `Chart.Svg` (`@cs`).

///|
pub using @coord {type Plane, type Axis, type Point, type Position}

///|
pub using @config {
  type Container,
  type Box,
  type Scale,
  type AxisConfig,
  type Ticks,
  type Labels,
  type LabelConfig,
  type TickConfig,
  type Grid,
  type ItemLabel,
  type Bars,
}

///|
pub using @p {type Property}

///|
pub using @isvg {type Generator, floats, ints, times}

///|
using @helpers {type Attribute, type Never}

///|
using @i {type One, type Any}

///|
using @m {type Many}

///|
pub type Html[Msg] = @vd.Node[Msg]

///|
pub type Svg[Msg] = @vd.Node[Msg]

///|
fn fs(x : Double) -> String {
  @helpers.float_to_string(x)
}

// CHART

///|
/// The root container of your chart. All chart elements must be placed in
/// here. The chart is an HTML element containing the SVG, so it renders
/// with `.to_string()` and, in rabbita, with `.to_rabbita(emit)`.
///
///   @chart.chart(
///     attrs=[
///       @ca.width(300),     // Sets width dimension of chart
///       @ca.height(500),    // Sets height dimension of chart
///       @ca.margin(top=10, bottom=20, left=20, right=20),
///       @ca.padding(top=10, bottom=10, left=10, right=10),
///       @ca.range([@ca.lowest(-5, @ca.or_lower), @ca.highest(10, @ca.or_higher)]),
///       @ca.domain([@ca.lowest(0, @ca.exactly)]),
///       @ce.on_mouse_move(items => OnHovering(items), @ce.get_nearest(@ci.bars())),
///       @ce.on_mouse_leave(OnHovering([])),
///       @ca.html_attrs([@ha.style("background", "beige")]),
///     ],
///     [@chart.grid(), @chart.x_labels(), @chart.y_labels(), ...],
///   )
pub fn[Data, Msg] chart(
  attrs~ : Array[Attribute[Container[Data, Msg]]] = [],
  elements : Array[Element[Data, Msg]],
) -> Html[Msg] {
  chart_and_plane(attrs~, elements).0
}

///|
/// Like `chart`, except it also returns the plane generated from the data
/// in the chart.
pub fn[Data, Msg] chart_and_plane(
  attrs~ : Array[Attribute[Container[Data, Msg]]] = [],
  elements : Array[Element[Data, Msg]],
) -> (Html[Msg], Plane) {
  let config = @helpers.apply(attrs, @config.default_container())
  let plane_config : PlaneConfig = {
    padding: config.padding,
    margin: config.margin,
    range: config.range,
    domain: config.domain,
    viewport: config.viewport,
    width: config.width,
    height: config.height,
  }
  let (indexed_elements, _) = add_indexes(plane_config, 0, elements)
  let elements = add_grid_if_none(indexed_elements)
  let plane = define_plane(plane_config, elements)
  let items = get_items(plane, plane, elements)
  let legends = get_legends(elements)
  let tick_values = get_tick_values(plane, items, elements)
  let (before_els, chart_els, after_els) = view_elements(
    plane, plane, tick_values, items, legends, elements,
  )
  let events : Array[@isvg.Event[Msg]] = config.events.map(event => {
    name: event.name,
    handler: (p1, p2, point) => (event.decoder.run)(items, p1, p2, point),
  })
  let container = @isvg.container(
    plane,
    {
      attrs: @isvg.never_attrs(config.attrs),
      html_attrs: @isvg.never_attrs(config.html_attrs),
      viewport: config.viewport,
      events,
    },
    before_els,
    chart_els,
    after_els,
  )
  (container, plane)
}

// ELEMENTS

///|
/// The tick values collected from the elements, used to draw the grid.
#derive(Debug)
pub(all) struct TickValues {
  x_axis : Array[Double]
  y_axis : Array[Double]
  xs : Array[Double]
  ys : Array[Double]
}

///|
priv struct PlaneConfig {
  padding : Box
  margin : Box
  range : Array[Attribute[Axis]]
  domain : Array[Attribute[Axis]]
  viewport : @isvg.Viewport?
  width : Double
  height : Double
}

///|
/// A chart element: series, bars, axes, labels, grid, tooltips, ...
pub struct Element[Data, Msg] {
  priv kind : ElementKind[Data, Msg]
}

///|
priv enum ElementKind[Data, Msg] {
  Indexed((PlaneConfig, Int32) -> (Element[Data, Msg], Int32))
  SeriesElement(
    Position,
    (Plane, Plane) -> Array[One[Data, Any]],
    Array[@legend.Legend],
    (Plane, Plane) -> Svg[Msg],
  )
  BarsElement(
    Position,
    (Plane, Plane) -> Array[One[Data, Any]],
    Array[@legend.Legend],
    (Plane, TickValues) -> TickValues,
    (Plane, Plane) -> Svg[Msg],
  )
  CustomElement(
    Position,
    (Plane, Plane) -> One[Data, Any],
    (Plane, Plane) -> Svg[Msg],
  )
  /// Axes, ticks and labels: they may add tick values for the grid.
  AxisElement((Plane, TickValues) -> TickValues, (Plane) -> Svg[Msg])
  GridElement((Plane, TickValues) -> Svg[Msg])
  SubElements((Plane, Array[One[Data, Any]]) -> Array[Element[Data, Msg]])
  ListOfElements(Array[Element[Data, Msg]])
  ScaleElement(
    (Plane) -> Array[One[Data, Any]],
    Array[@legend.Legend],
    (Plane) -> (Array[Html[Msg]], Array[Svg[Msg]], Array[Html[Msg]]),
  )
  SvgElement((Plane) -> Svg[Msg])
  HtmlElement((Plane, Array[@legend.Legend]) -> Html[Msg])
}

///|
fn[Data, Msg] el(kind : ElementKind[Data, Msg]) -> Element[Data, Msg] {
  { kind, }
}

///|
fn[Data, Msg] define_plane(
  config : PlaneConfig,
  elements : Array[Element[Data, Msg]],
) -> Plane {
  let collected : Array[Position] = []
  fn collect_limits(element : Element[Data, Msg]) -> Unit {
    match element.kind {
      SeriesElement(lims, _, _, _) => collected.push(lims)
      BarsElement(lims, _, _, _, _) => collected.push(lims)
      CustomElement(lims, _, _) => collected.push(lims)
      ListOfElements(subs) => subs.each(collect_limits)
      _ => ()
    }
  }

  elements.each(collect_limits)
  let width = @helpers.fmax(
    1,
    config.width - config.padding.left - config.padding.right,
  )
  let height = @helpers.fmax(
    1,
    config.height - config.padding.bottom - config.padding.top,
  )
  let pos = @coord.fold_position(p => p, collected)
  let to_limit = (
    length : Double,
    margin_min : Double,
    margin_max : Double,
    min : Double,
    max : Double,
  ) => {
    let axis : Axis = {
      length,
      margin_min,
      margin_max,
      min,
      max,
      data_min: min,
      data_max: max,
      flip: false,
    }
    // Fix singles
    if axis.min == axis.max {
      { ..axis, max: axis.min + 10, }
    } else {
      axis
    }
  }
  let limits_x = to_limit(
    width,
    config.margin.left,
    config.margin.right,
    pos.x1,
    pos.x2,
  )
  let limits_y = to_limit(
    height,
    config.margin.top,
    config.margin.bottom,
    pos.y1,
    pos.y2,
  )
  let calc_range = if config.range.is_empty() {
    limits_x
  } else {
    @helpers.apply(config.range, limits_x)
  }
  let calc_domain = if config.domain.is_empty() {
    @helpers.apply([@ca.lowest(0, @ca.or_lower)], limits_y)
  } else {
    @helpers.apply(config.domain, limits_y)
  }
  let unpadded : Plane = { x: calc_range, y: calc_domain, }
  let scale_pad_x = v => @coord.scale_cartesian_x(unpadded, v)
  let scale_pad_y = v => @coord.scale_cartesian_y(unpadded, v)
  let x_min = calc_range.min -
    scale_pad_x(
      if calc_range.flip {
        config.padding.right
      } else {
        config.padding.left
      },
    )
  let x_max = calc_range.max +
    scale_pad_x(
      if calc_range.flip {
        config.padding.left
      } else {
        config.padding.right
      },
    )
  let y_min = calc_domain.min -
    scale_pad_y(
      if calc_domain.flip {
        config.padding.top
      } else {
        config.padding.bottom
      },
    )
  let y_max = calc_domain.max +
    scale_pad_y(
      if calc_domain.flip {
        config.padding.bottom
      } else {
        config.padding.top
      },
    )
  let (ratio_x, ratio_y) = match config.viewport {
    Some(vp) =>
      (
        vp.width.to_double() / config.width,
        vp.height.to_double() / config.height,
      )
    None => (1.0, 1.0)
  }
  {
    x: {
      ..calc_range,
      length: config.width * ratio_x,
      min: @helpers.fmin(x_min, x_max),
      max: @helpers.fmax(x_min, x_max),
    },
    y: {
      ..calc_domain,
      length: config.height * ratio_y,
      min: @helpers.fmin(y_min, y_max),
      max: @helpers.fmax(y_min, y_max),
    },
  }
}

///|
fn[Data, Msg] add_indexes(
  plane_config : PlaneConfig,
  start_index : Int32,
  elements : Array[Element[Data, Msg]],
) -> (Array[Element[Data, Msg]], Int32) {
  let all : Array[Element[Data, Msg]] = []
  let mut index = start_index
  fn go(element : Element[Data, Msg]) -> Unit {
    match element.kind {
      Indexed(func) => {
        let (indexed, next) = func(plane_config, index)
        all.push(indexed)
        index = next
      }
      ListOfElements(subs) => subs.each(go)
      _ => all.push(element)
    }
  }

  elements.each(go)
  (all, index)
}

///|
fn[Data, Msg] add_grid_if_none(
  elements : Array[Element[Data, Msg]],
) -> Array[Element[Data, Msg]] {
  if elements.iter().any(e => e.kind is GridElement(_)) {
    elements
  } else {
    [grid(), ..elements]
  }
}

///|
fn[Data, Msg] get_items(
  top_level : Plane,
  plane : Plane,
  elements : Array[Element[Data, Msg]],
) -> Array[One[Data, Any]] {
  let acc : Array[One[Data, Any]] = []
  fn to_items(element : Element[Data, Msg]) -> Unit {
    match element.kind {
      SeriesElement(_, items, _, _) => acc.append(items(top_level, plane))
      BarsElement(_, items, _, _, _) => acc.append(items(top_level, plane))
      CustomElement(_, item, _) => acc.push(item(top_level, plane))
      ListOfElements(subs) => subs.each(to_items)
      ScaleElement(items, _, _) => acc.append(items(top_level))
      _ => ()
    }
  }

  elements.each(to_items)
  acc
}

///|
fn[Data, Msg] get_legends(
  elements : Array[Element[Data, Msg]],
) -> Array[@legend.Legend] {
  let acc : Array[@legend.Legend] = []
  fn to_legends(element : Element[Data, Msg]) -> Unit {
    match element.kind {
      SeriesElement(_, _, legends, _) => acc.append(legends)
      BarsElement(_, _, legends, _, _) => acc.append(legends)
      ListOfElements(subs) => subs.each(to_legends)
      ScaleElement(_, legends, _) => acc.append(legends)
      _ => ()
    }
  }

  elements.each(to_legends)
  acc
}

///|
fn[Data, Msg] get_tick_values(
  plane : Plane,
  items : Array[One[Data, Any]],
  elements : Array[Element[Data, Msg]],
) -> TickValues {
  let mut acc : TickValues = { x_axis: [], y_axis: [], xs: [], ys: [], }
  fn to_values(element : Element[Data, Msg]) -> Unit {
    match element.kind {
      BarsElement(_, _, _, func, _) => acc = func(plane, acc)
      AxisElement(func, _) => acc = func(plane, acc)
      SubElements(func) => func(plane, items).each(to_values)
      ListOfElements(subs) => subs.each(to_values)
      _ => ()
    }
  }

  elements.each(to_values)
  acc
}

///|
fn[Data, Msg] view_elements(
  top_level : Plane,
  plane : Plane,
  tick_values : TickValues,
  all_items : Array[One[Data, Any]],
  all_legends : Array[@legend.Legend],
  elements : Array[Element[Data, Msg]],
) -> (Array[Html[Msg]], Array[Svg[Msg]], Array[Html[Msg]]) {
  // Elm folds from the right, consing onto three lists. These arrays hold
  // the lists reversed: pushing is consing.
  let before : Array[Html[Msg]] = []
  let chart_ : Array[Svg[Msg]] = []
  let after : Array[Html[Msg]] = []
  fn prepend_all(
    target : Array[@vd.Node[Msg]],
    xs : Array[@vd.Node[Msg]],
  ) -> Unit {
    for i = xs.length() - 1; i >= 0; i = i - 1 {
      target.push(xs[i])
    }
  }

  fn view_one(element : Element[Data, Msg]) -> Unit {
    match element.kind {
      Indexed(_) => ()
      SeriesElement(_, _, _, view) => chart_.push(view(top_level, plane))
      BarsElement(_, _, _, _, view) => chart_.push(view(top_level, plane))
      CustomElement(_, _, view) => chart_.push(view(top_level, plane))
      AxisElement(_, view) => chart_.push(view(plane))
      GridElement(view) => chart_.push(view(plane, tick_values))
      SubElements(func) => {
        let els = func(plane, all_items)
        for i = els.length() - 1; i >= 0; i = i - 1 {
          view_one(els[i])
        }
      }
      ListOfElements(els) =>
        for i = els.length() - 1; i >= 0; i = i - 1 {
          view_one(els[i])
        }
      ScaleElement(_, _, view) => {
        let (b, c, e) = view(top_level)
        prepend_all(before, b)
        prepend_all(chart_, c)
        prepend_all(after, e)
      }
      SvgElement(view) => chart_.push(view(plane))
      HtmlElement(view) =>
        if chart_.length() > 0 {
          before.push(view(plane, all_legends))
        } else {
          after.push(view(plane, all_legends))
        }
    }
  }

  for i = elements.length() - 1; i >= 0; i = i - 1 {
    view_one(elements[i])
  }
  before.rev_in_place()
  chart_.rev_in_place()
  after.rev_in_place()
  (before, chart_, after)
}

// SCALE

///|
/// Use a different scale within a chart.
///
///   @chart.scale(attrs=[@ca.domain([@ca.lowest(0, @ca.exactly)])], [
///     @chart.series(data2, d => d.year, [@chart.scatter(d => d.education)]),
///     @chart.y_labels(attrs=[@ca.pinned(@ca.max), @ca.flip]),
///   ])
pub fn[Data, Msg] scale(
  attrs~ : Array[Attribute[Scale]] = [],
  elements : Array[Element[Data, Msg]],
) -> Element[Data, Msg] {
  el(
    Indexed((parent, index) => {
      let config = @helpers.apply(attrs, { range: [], domain: [], })
      let plane_config = {
        ..parent,
        range: config.range,
        domain: config.domain,
      }
      let (indexed_elements, new_index) = add_indexes(
        plane_config, index, elements,
      )
      let elements = add_grid_if_none(indexed_elements)
      let plane = define_plane(plane_config, elements)
      let legends = get_legends(elements)
      let to_items = (top_level : Plane) => {
        get_items(top_level, plane, elements)
      }
      (
        el(
          ScaleElement(to_items, legends, top_level => {
            let items = to_items(top_level)
            let tick_values = get_tick_values(plane, items, elements)
            view_elements(
              top_level, plane, tick_values, items, legends, elements,
            )
          }),
        ),
        new_index,
      )
    }),
  )
}

// TOOLTIP

///|
/// Add a tooltip for a specific item. Without `content` the default
/// tooltip of the item is shown.
///
///   @chart.each(model.hovering, (_, item) => [@chart.tooltip(item)])
pub fn[X, Data, Msg] tooltip(
  item : @i.Rendered[X],
  attrs~ : Array[Attribute[@isvg.Tooltip]] = [],
  html_attrs~ : Array[@vd.Attribute[Never]] = [],
  content~ : Array[Html[Never]] = [],
) -> Element[Data, Msg] {
  html(p => {
    let pos = @i.get_limits_in(p, item)
    let content = if content.is_empty() { @i.tooltip(item) } else { content }
    if @isvg.is_within_plane(p, pos.x1, pos.y2) {
      @cs.tooltip(p, @i.get_position_in(p, item), attrs~, html_attrs~, content)
    } else {
      @vd.text("")
    }
  })
}

// AXIS

///|
fn default_axis_config() -> AxisConfig {
  { limits: [], pinned: @ca.zero, color: "", arrow: true, width: 1, attrs: [], }
}

///|
/// Add an x-axis line to your chart.
///
///   @chart.x_axis(attrs=[
///     @ca.color("red"),  // Change color of line
///     @ca.width(2),      // Change width of line
///     @ca.no_arrow,      // Remove arrow from line
///     @ca.pinned(@ca.max), // Change what y position the axis is set at
///     @ca.limits([@ca.lowest(2, @ca.exactly), @ca.highest(8, @ca.exactly)]),
///   ])
pub fn[Data, Msg] x_axis(
  attrs~ : Array[Attribute[AxisConfig]] = [],
) -> Element[Data, Msg] {
  let config = @helpers.apply(attrs, default_axis_config())
  el(
    AxisElement(
      (p, ts) => { ..ts, y_axis: [(config.pinned)(p.y), ..ts.y_axis], },
      p => {
        let x_limit = @helpers.apply(config.limits, p.x)
        @s.g(attrs=[@sa.class("elm-charts__x-axis")], [
          @cs.line(p, attrs=[
            @ca.color(config.color),
            @ca.width(config.width),
            @ca.y1((config.pinned)(p.y)),
            @ca.x1(@helpers.fmax(p.x.min, x_limit.min)),
            @ca.x2(@helpers.fmin(p.x.max, x_limit.max)),
            @ca.attrs(config.attrs),
          ]),
          if config.arrow {
            @cs.arrow(
              p,
              attrs=[
                @ca.color(config.color),
                @ca.rotate(if p.x.flip { 180 } else { 0 }),
              ],
              { x: x_limit.max, y: (config.pinned)(p.y), },
            )
          } else {
            @vd.text("")
          },
        ])
      },
    ),
  )
}

///|
/// Add a y-axis line to your chart. See `x_axis` for the options.
pub fn[Data, Msg] y_axis(
  attrs~ : Array[Attribute[AxisConfig]] = [],
) -> Element[Data, Msg] {
  let config = @helpers.apply(attrs, default_axis_config())
  el(
    AxisElement(
      (p, ts) => { ..ts, x_axis: [(config.pinned)(p.x), ..ts.x_axis], },
      p => {
        let y_limit = @helpers.apply(config.limits, p.y)
        @s.g(attrs=[@sa.class("elm-charts__y-axis")], [
          @cs.line(p, attrs=[
            @ca.color(config.color),
            @ca.width(config.width),
            @ca.x1((config.pinned)(p.x)),
            @ca.y1(@helpers.fmax(p.y.min, y_limit.min)),
            @ca.y2(@helpers.fmin(p.y.max, y_limit.max)),
            @ca.attrs(config.attrs),
          ]),
          if config.arrow {
            @cs.arrow(
              p,
              attrs=[
                @ca.color(config.color),
                @ca.rotate(if p.y.flip { 90 } else { -90 }),
              ],
              { x: (config.pinned)(p.x), y: y_limit.max, },
            )
          } else {
            @vd.text("")
          },
        ])
      },
    ),
  )
}

// TICKS

///|
fn default_ticks() -> Ticks {
  {
    color: "",
    limits: [],
    pinned: @ca.zero,
    amount: 5,
    generate: Floats,
    height: 5,
    flip: false,
    grid: true,
    width: 1,
  }
}

///|
/// Produce a set of ticks at "nice" numbers on the x-axis.
///
///   @chart.x_ticks(attrs=[
///     @ca.color("red"), @ca.height(8), @ca.width(2), @ca.pinned(@ca.max),
///     @ca.limits([@ca.lowest(2, @ca.exactly)]), @ca.amount(15), @ca.flip,
///     @ca.no_grid, @ca.ints,
///   ])
pub fn[Data, Msg] x_ticks(
  attrs~ : Array[Attribute[Ticks]] = [],
) -> Element[Data, Msg] {
  let config = @helpers.apply(attrs, default_ticks())
  let to_ticks = (p : Plane) => {
    generate_values(
      config.amount,
      config.generate,
      None,
      @helpers.apply(config.limits, p.x),
    ).map(t => t.value)
  }
  el(
    AxisElement(
      (p, ts) => {
        if config.grid {
          { ..ts, xs: [..ts.xs, ..to_ticks(p)], }
        } else {
          ts
        }
      },
      p => {
        @s.g(
          attrs=[@sa.class("elm-charts__x-ticks")],
          to_ticks(p).map(x => {
            @cs.x_tick(
              p,
              attrs=[
                @ca.color(config.color),
                @ca.length(
                  if config.flip {
                    -config.height
                  } else {
                    config.height
                  },
                ),
                @ca.width(config.width),
              ],
              { x, y: (config.pinned)(p.y), },
            )
          }),
        )
      },
    ),
  )
}

///|
/// Produce a set of ticks at "nice" numbers on the y-axis. See `x_ticks`.
pub fn[Data, Msg] y_ticks(
  attrs~ : Array[Attribute[Ticks]] = [],
) -> Element[Data, Msg] {
  let config = @helpers.apply(attrs, default_ticks())
  let to_ticks = (p : Plane) => {
    generate_values(
      config.amount,
      config.generate,
      None,
      @helpers.apply(config.limits, p.y),
    ).map(t => t.value)
  }
  el(
    AxisElement(
      // Elm-charts always adds y ticks to the grid.
      (p, ts) => { ..ts, ys: [..ts.ys, ..to_ticks(p)], },
      p => {
        @s.g(
          attrs=[@sa.class("elm-charts__y-ticks")],
          to_ticks(p).map(y => {
            @cs.y_tick(
              p,
              attrs=[
                @ca.color(config.color),
                @ca.length(
                  if config.flip {
                    -config.height
                  } else {
                    config.height
                  },
                ),
                @ca.width(config.width),
              ],
              { x: (config.pinned)(p.x), y, },
            )
          }),
        )
      },
    ),
  )
}

// LABELS

///|
fn default_labels(x_off : Double, y_off : Double) -> Labels {
  {
    color: "#808BAB",
    limits: [],
    pinned: @ca.zero,
    amount: 5,
    generate: Floats,
    flip: false,
    anchor: None,
    x_off,
    y_off,
    grid: false,
    format: None,
    uppercase: false,
    rotate: 0,
    font_size: None,
    attrs: [],
    hide_overflow: false,
    ellipsis: None,
  }
}

///|
/// Produce a set of labels at "nice" numbers on the x-axis.
///
///   @chart.x_labels(attrs=[
///     @ca.color("red"), @ca.pinned(@ca.max), @ca.amount(15), @ca.flip,
///     @ca.move_down(5), @ca.ints, @ca.with_grid,
///     @ca.format(x => x.to_string() + "°"),
///   ])
pub fn[Data, Msg] x_labels(
  attrs~ : Array[Attribute[Labels]] = [],
) -> Element[Data, Msg] {
  let config = @helpers.apply(attrs, default_labels(0, 18))
  let to_ticks = (p : Plane) => {
    generate_values(
      config.amount,
      config.generate,
      config.format,
      @helpers.apply(config.limits, p.x),
    )
  }
  el(
    AxisElement(
      (p, ts) => {
        if config.grid {
          { ..ts, xs: [..ts.xs, ..to_ticks(p).map(t => t.value)], }
        } else {
          ts
        }
      },
      p => {
        let label_config : @isvg.Label = {
          ..@isvg.default_label(),
          x_off: config.x_off,
          y_off: if config.flip {
            -config.y_off + 10
          } else {
            config.y_off
          },
          color: config.color,
          anchor: config.anchor,
          font_size: config.font_size,
          uppercase: config.uppercase,
          rotate: config.rotate,
          attrs: config.attrs,
          hide_overflow: config.hide_overflow,
          ellipsis: config.ellipsis,
        }
        @s.g(
          attrs=[@sa.class("elm-charts__x-labels")],
          to_ticks(p).map(item => {
            @isvg.label(p, label_config, [@s.text(item.label)], {
              x: item.value,
              y: (config.pinned)(p.y),
            })
          }),
        )
      },
    ),
  )
}

///|
/// Produce a set of labels at "nice" numbers on the y-axis. See `x_labels`.
pub fn[Data, Msg] y_labels(
  attrs~ : Array[Attribute[Labels]] = [],
) -> Element[Data, Msg] {
  let config = @helpers.apply(attrs, default_labels(-10, 3))
  let to_ticks = (p : Plane) => {
    generate_values(
      config.amount,
      config.generate,
      config.format,
      @helpers.apply(config.limits, p.y),
    )
  }
  el(
    AxisElement(
      (p, ts) => {
        if config.grid {
          { ..ts, ys: [..ts.ys, ..to_ticks(p).map(t => t.value)], }
        } else {
          ts
        }
      },
      p => {
        let label_config : @isvg.Label = {
          ..@isvg.default_label(),
          x_off: if config.flip {
            -config.x_off
          } else {
            config.x_off
          },
          y_off: config.y_off,
          color: config.color,
          font_size: config.font_size,
          uppercase: config.uppercase,
          rotate: config.rotate,
          attrs: config.attrs,
          ellipsis: config.ellipsis,
          hide_overflow: config.hide_overflow,
          anchor: match config.anchor {
            None => Some(if config.flip { Start } else { End })
            Some(anchor) => Some(anchor)
          },
        }
        @s.g(
          attrs=[@sa.class("elm-charts__y-labels")],
          to_ticks(p).map(item => {
            @isvg.label(p, label_config, [@s.text(item.label)], {
              x: (config.pinned)(p.x),
              y: item.value,
            })
          }),
        )
      },
    ),
  )
}

///|
fn default_label_config(
  x : Double,
  y : Double,
  x_off : Double,
  y_off : Double,
) -> LabelConfig {
  {
    x,
    y,
    x_off,
    y_off,
    border: "white",
    border_width: 0.1,
    uppercase: false,
    font_size: None,
    color: "#808BAB",
    anchor: None,
    rotate: 0,
    flip: false,
    grid: false,
    attrs: [],
    hide_overflow: false,
    ellipsis: None,
  }
}

///|
fn label_config_to_label(config : LabelConfig) -> @isvg.Label {
  {
    x_off: config.x_off,
    y_off: config.y_off,
    border: config.border,
    border_width: config.border_width,
    font_size: config.font_size,
    uppercase: config.uppercase,
    color: config.color,
    anchor: config.anchor,
    rotate: config.rotate,
    attrs: config.attrs,
    ellipsis: config.ellipsis,
    hide_overflow: config.hide_overflow,
  }
}

///|
/// Add a single label on the x-axis (by default in the middle, below the
/// axis). Without `inner` the x value is shown.
pub fn[Data, Msg] x_label(
  attrs~ : Array[Attribute[LabelConfig]] = [],
  inner~ : Array[Svg[Msg]] = [],
) -> Element[Data, Msg] {
  let to_config = (p : Plane) => {
    @helpers.apply(
      attrs,
      default_label_config(@ca.middle(p.x), @ca.zero(p.y), 0, 20),
    )
  }
  el(
    AxisElement(
      (p, ts) => {
        let config = to_config(p)
        if config.grid {
          { ..ts, xs: [..ts.xs, config.x], }
        } else {
          ts
        }
      },
      p => {
        let config = to_config(p)
        let string = if inner.is_empty() {
          [@s.text(fs(config.x))]
        } else {
          inner
        }
        @isvg.label(
          p,
          {
            ..label_config_to_label(config),
            y_off: if config.flip {
              -config.y_off + 10
            } else {
              config.y_off
            },
          },
          string,
          { x: config.x, y: config.y, },
        )
      },
    ),
  )
}

///|
/// Add a single label on the y-axis (by default in the middle, left of the
/// axis). Without `inner` the y value is shown.
pub fn[Data, Msg] y_label(
  attrs~ : Array[Attribute[LabelConfig]] = [],
  inner~ : Array[Svg[Msg]] = [],
) -> Element[Data, Msg] {
  let to_config = (p : Plane) => {
    @helpers.apply(
      attrs,
      default_label_config(@ca.zero(p.x), @ca.middle(p.y), -8, 3),
    )
  }
  el(
    AxisElement(
      (p, ts) => {
        let config = to_config(p)
        if config.grid {
          { ..ts, ys: [..ts.ys, config.y], }
        } else {
          ts
        }
      },
      p => {
        let config = to_config(p)
        let string = if inner.is_empty() {
          [@s.text(fs(config.y))]
        } else {
          inner
        }
        @isvg.label(
          p,
          {
            ..label_config_to_label(config),
            x_off: if config.flip {
              -config.x_off
            } else {
              config.x_off
            },
            anchor: match config.anchor {
              None => Some(if config.flip { Start } else { End })
              Some(anchor) => Some(anchor)
            },
          },
          string,
          { x: config.x, y: config.y, },
        )
      },
    ),
  )
}

///|
fn default_tick_config(x : Double, y : Double) -> TickConfig {
  {
    x,
    y,
    length: 5,
    color: "rgb(210, 210, 210)",
    width: 1,
    flip: false,
    grid: true,
  }
}

///|
/// Add a single tick on the x-axis (by default in the middle).
pub fn[Data, Msg] x_tick(
  attrs~ : Array[Attribute[TickConfig]] = [],
) -> Element[Data, Msg] {
  let to_config = (p : Plane) => {
    @helpers.apply(attrs, default_tick_config(@ca.middle(p.x), @ca.zero(p.y)))
  }
  el(
    AxisElement(
      (p, ts) => {
        let config = to_config(p)
        if config.grid {
          { ..ts, xs: [..ts.xs, config.x], }
        } else {
          ts
        }
      },
      p => {
        let config = to_config(p)
        @cs.x_tick(
          p,
          attrs=[
            @ca.length(if config.flip { -config.length } else { config.length }),
            @ca.color(config.color),
            @ca.width(config.width),
          ],
          { x: config.x, y: config.y, },
        )
      },
    ),
  )
}

///|
/// Add a single tick on the y-axis (by default in the middle).
pub fn[Data, Msg] y_tick(
  attrs~ : Array[Attribute[TickConfig]] = [],
) -> Element[Data, Msg] {
  let to_config = (p : Plane) => {
    @helpers.apply(attrs, default_tick_config(@ca.zero(p.x), @ca.middle(p.y)))
  }
  el(
    AxisElement(
      (p, ts) => {
        let config = to_config(p)
        if config.grid {
          { ..ts, ys: [..ts.ys, config.y], }
        } else {
          ts
        }
      },
      p => {
        let config = to_config(p)
        @cs.y_tick(
          p,
          attrs=[
            @ca.length(if config.flip { -config.length } else { config.length }),
            @ca.color(config.color),
            @ca.width(config.width),
          ],
          { x: config.x, y: config.y, },
        )
      },
    ),
  )
}

// GRID

///|
/// Add a grid to your chart, through the values of ticks and labels with
/// grid enabled. A grid is added by default if you don't add one.
///
///   @chart.grid(attrs=[@ca.color("blue"), @ca.width(3), @ca.dashed([5, 5]), @ca.dot_grid])
pub fn[Data, Msg] grid(
  attrs~ : Array[Attribute[Grid]] = [],
) -> Element[Data, Msg] {
  let config = @helpers.apply(attrs, {
    color: "",
    width: 0,
    dot_grid: false,
    dashed: [],
  })
  let color = if config.color.is_empty() {
    if config.dot_grid {
      @helpers.dark_gray
    } else {
      @helpers.gray
    }
  } else {
    config.color
  }
  let width = if config.width == 0 {
    if config.dot_grid {
      0.5
    } else {
      1
    }
  } else {
    config.width
  }
  el(
    GridElement((p, vs) => {
      let children : Array[Svg[Msg]] = if config.dot_grid {
        let dots = []
        for x in vs.xs {
          for y in vs.ys {
            if !(vs.x_axis.contains(x) || vs.y_axis.contains(y)) {
              dots.push(
                @cs.dot(p, ({ x, y, } : Point), pt => pt.x, pt => pt.y, attrs=[
                  @ca.color(color),
                  @ca.size(width),
                  @ca.circle,
                ]),
              )
            }
          }
        }
        dots
      } else {
        [
          @s.g(
            attrs=[@sa.class("elm-charts__x-grid")],
            vs.xs.filter_map(v => {
              if vs.x_axis.contains(v) {
                None
              } else {
                Some(
                  @cs.line(p, attrs=[
                    @ca.color(color),
                    @ca.width(width),
                    @ca.x1(v),
                    @ca.dashed(config.dashed),
                  ]),
                )
              }
            }),
          ),
          @s.g(
            attrs=[@sa.class("elm-charts__y-grid")],
            vs.ys.filter_map(v => {
              if vs.y_axis.contains(v) {
                None
              } else {
                Some(
                  @cs.line(p, attrs=[
                    @ca.color(color),
                    @ca.width(width),
                    @ca.y1(v),
                    @ca.dashed(config.dashed),
                  ]),
                )
              }
            }),
          ),
        ]
      }
      @s.g(attrs=[@sa.class("elm-charts__grid")], children)
    }),
  )
}

// PROPERTIES

///|
/// A bar of a bar chart: `@chart.bar(d => d.income, attrs=[@ca.color(@ca.red)])`.
pub fn[Data] bar(
  y : (Data) -> Double,
  attrs~ : Array[Attribute[@isvg.Bar]] = [],
) -> Property[Data, Unit, @isvg.Bar] {
  @p.not_stacked(d => Some(y(d)), [], attrs)
}

///|
/// Like `bar`, but for data with missing values.
pub fn[Data] bar_maybe(
  y : (Data) -> Double?,
  attrs~ : Array[Attribute[@isvg.Bar]] = [],
) -> Property[Data, Unit, @isvg.Bar] {
  @p.not_stacked(y, [], attrs)
}

///|
/// Dots of a scatter chart:
/// `@chart.scatter(d => d.y, attrs=[@ca.circle, @ca.size(10)])`.
pub fn[Data] scatter(
  y : (Data) -> Double,
  attrs~ : Array[Attribute[@isvg.Dot]] = [],
) -> Property[Data, @isvg.Interpolation, @isvg.Dot] {
  @p.not_stacked(d => Some(y(d)), [], attrs)
}

///|
/// Like `scatter`, but for data with missing values.
pub fn[Data] scatter_maybe(
  y : (Data) -> Double?,
  attrs~ : Array[Attribute[@isvg.Dot]] = [],
) -> Property[Data, @isvg.Interpolation, @isvg.Dot] {
  @p.not_stacked(y, [], attrs)
}

///|
/// A line through the data, `attrs` editing the line and `dots` the dots:
///
///   @chart.interpolated(d => d.y, attrs=[@ca.monotone, @ca.width(2)], dots=[@ca.circle])
pub fn[Data] interpolated(
  y : (Data) -> Double,
  attrs~ : Array[Attribute[@isvg.Interpolation]] = [],
  dots~ : Array[Attribute[@isvg.Dot]] = [],
) -> Property[Data, @isvg.Interpolation, @isvg.Dot] {
  @p.not_stacked(d => Some(y(d)), [@ca.linear, ..attrs], dots)
}

///|
/// Like `interpolated`, but for data with missing values: the line breaks.
pub fn[Data] interpolated_maybe(
  y : (Data) -> Double?,
  attrs~ : Array[Attribute[@isvg.Interpolation]] = [],
  dots~ : Array[Attribute[@isvg.Dot]] = [],
) -> Property[Data, @isvg.Interpolation, @isvg.Dot] {
  @p.not_stacked(y, [@ca.linear, ..attrs], dots)
}

///|
/// Name a property, e.g. for tooltips and legends:
/// `@chart.bar(d => d.income) |> @chart.named("Income")`.
pub fn[Data, Inter, Deco] named(
  property : Property[Data, Inter, Deco],
  name : String,
) -> Property[Data, Inter, Deco] {
  @p.name(property, name)
}

///|
/// Change the formatting of the value in the default tooltip.
pub fn[Data, Inter, Deco] format(
  property : Property[Data, Inter, Deco],
  func : (Double) -> String,
) -> Property[Data, Inter, Deco] {
  @p.tooltip_text(property, v => {
    match v {
      Some(v) => func(v)
      None => "N/A"
    }
  })
}

///|
/// Like `format`, but also formats missing values.
pub fn[Data, Inter, Deco] format_maybe(
  property : Property[Data, Inter, Deco],
  func : (Double?) -> String,
) -> Property[Data, Inter, Deco] {
  @p.tooltip_text(property, func)
}

///|
/// Change the style of individual bars or dots, given the index of the
/// datum and the datum:
///
///   @chart.bar(d => d.y) |> @chart.variation((i, _) => if i == 2 { [@ca.color(@ca.red)] } else { [] })
pub fn[Data, Inter, Deco] variation(
  property : Property[Data, Inter, Deco],
  func : (Int32, Data) -> Array[Attribute[Deco]],
) -> Property[Data, Inter, Deco] {
  @p.variation(property, (ids, datum) => func(ids.data_index, datum))
}

///|
/// Change the style of the bars or dots which are among the given items,
/// e.g. to highlight hovered items:
///
///   @chart.scatter(d => d.y) |> @chart.amongst(model.hovering, _ => [@ca.highlight(0.5)])
pub fn[Data : Eq, Inter, Deco, X] amongst(
  property : Property[Data, Inter, Deco],
  in_question : Array[One[Data, X]],
  func : (Data) -> Array[Attribute[Deco]],
) -> Property[Data, Inter, Deco] {
  @p.variation(property, (ids, datum) => {
    let result = []
    for product in in_question {
      if @i.get_identification(product) == ids && @i.get_datum(product) == datum {
        result.append(func(datum))
      }
    }
    result
  })
}

///|
/// Stack properties upon each other: the last property is at the bottom.
pub fn[Data, Inter, Deco] stacked(
  properties : Array[Property[Data, Inter, Deco]],
) -> Property[Data, Inter, Deco] {
  @p.stacked(properties)
}

// LABEL EXTRAS

///|
fn[X] default_item_label() -> ItemLabel[X] {
  let d = @isvg.default_label()
  {
    x_off: d.x_off,
    y_off: d.y_off,
    border: d.border,
    border_width: d.border_width,
    font_size: d.font_size,
    color: d.color,
    anchor: d.anchor,
    rotate: d.rotate,
    uppercase: d.uppercase,
    attrs: d.attrs,
    hide_overflow: d.hide_overflow,
    ellipsis: d.ellipsis,
    position: (_, _) => { x: 0, y: 0, },
    format: None,
  }
}

///|
fn[X] item_label_to_label(config : ItemLabel[X]) -> @isvg.Label {
  {
    x_off: config.x_off,
    y_off: config.y_off,
    color: config.color,
    border: config.border,
    border_width: config.border_width,
    anchor: config.anchor,
    font_size: config.font_size,
    uppercase: config.uppercase,
    rotate: config.rotate,
    ellipsis: config.ellipsis,
    hide_overflow: config.hide_overflow,
    attrs: config.attrs,
  }
}

///|
fn[X, Data, Msg] view_item_label(
  p : Plane,
  config : ItemLabel[X],
  item : X,
  text : String,
) -> Array[Element[Data, Msg]] {
  [
    svg(_ => {
      @isvg.label(
        p,
        item_label_to_label(config),
        [@s.text(text)],
        (config.position)(p, item),
      )
    }),
  ]
}

///|
/// Add a label to each bin, e.g. the name of the bin:
/// `@chart.bin_labels(d => d.country, attrs=[@ca.move_down(15)])`.
pub fn[Data, Msg] bin_labels(
  to_label : (Data) -> String,
  attrs~ : Array[Attribute[ItemLabel[Many[One[Data, @isvg.Bar]]]]] = [],
) -> Element[Data, Msg] {
  each_custom(@m.and_then(@m.bins(), @m.bars()), (p, item) => {
    let config = @helpers.apply(attrs, {
      ..default_item_label(),
      position: @ci.get_bottom,
    })
    let text = match config.format {
      Some(formatting) => formatting(item)
      None => to_label(@m.get_data(item))
    }
    view_item_label(p, config, item, text)
  })
}

///|
/// Add a label to each bar, by default its y value.
pub fn[Data, Msg] bar_labels(
  attrs~ : Array[Attribute[ItemLabel[One[Data, @isvg.Bar]]]] = [],
) -> Element[Data, Msg] {
  each_bar((p, item) => {
    let config = @helpers.apply(attrs, {
      ..default_item_label(),
      position: @ci.get_top,
    })
    let text = match config.format {
      Some(formatting) => formatting(item)
      None => fs(@i.get_y(item))
    }
    view_item_label(p, config, item, text)
  })
}

///|
/// Add a label to a single item, by default its y value.
pub fn[Data, X, Msg] product_label(
  attrs~ : Array[Attribute[ItemLabel[One[Data, X]]]] = [],
  item : One[Data, X],
) -> Element[Data, Msg] {
  with_plane(p => {
    let config = @helpers.apply(attrs, {
      ..default_item_label(),
      position: @ci.get_top,
    })
    let text = match config.format {
      Some(formatting) => formatting(item)
      None => fs(@i.get_y(item))
    }
    view_item_label(p, config, item, text)
  })
}

///|
/// Add a label to each dot, by default its y value.
pub fn[Data, Msg] dot_labels(
  attrs~ : Array[Attribute[ItemLabel[One[Data, @isvg.Dot]]]] = [],
) -> Element[Data, Msg] {
  each_dot((p, item) => {
    let config = @helpers.apply(attrs, {
      ..default_item_label(),
      position: @ci.get_center,
    })
    let text = match config.format {
      Some(formatting) => formatting(item)
      None => fs(@i.get_y(item))
    }
    view_item_label(p, config, item, text)
  })
}

// BARS

///|
/// Add a bar series to your chart. Each datum is a bin; each property a
/// bar in each bin.
///
///   @chart.bars(
///     data,
///     [@chart.bar(d => d.income), @chart.bar(d => d.spending)],
///     attrs=[@ca.round_top(0.2), @ca.bin_margin(0.2), @ca.spacing(0.05)],
///   )
///
/// The data comes first so that MoonBit can infer the type of `d`.
pub fn[Data, Msg] bars(
  data : Array[Data],
  properties : Array[Property[Data, Unit, @isvg.Bar]],
  attrs~ : Array[Attribute[Bars[Data]]] = [],
) -> Element[Data, Msg] {
  bars_map(data, d => d, properties, attrs~)
}

///|
/// Like `bars`, but the data of the items is mapped, e.g. to combine
/// several series with different data in one chart.
pub fn[Data, A, Msg] bars_map(
  data : Array[Data],
  map_data : (Data) -> A,
  properties : Array[Property[Data, Unit, @isvg.Bar]],
  attrs~ : Array[Attribute[Bars[Data]]] = [],
) -> Element[A, Msg] {
  el(
    Indexed((_, index) => {
      let bars_config = @helpers.apply(attrs, @config.default_bars())
      let (new_element_index, limits, items) = @produce.to_bar_series(
        index, attrs, properties, data,
      )
      let to_items = (top_level : Plane, local_plane : Plane) => {
        let result = []
        for many in items(top_level, local_plane) {
          for m_ in @m.get_members(many) {
            result.push(@i.map(map_data, m_))
          }
        }
        result
      }
      let legends = @legend.to_bar_legends(index, attrs, properties)
      let to_ticks = (_ : Plane, acc : TickValues) => {
        if bars_config.grid {
          let xs = acc.xs.copy()
          for limit in limits {
            xs.push(limit.x1)
            xs.push(limit.x2)
          }
          { ..acc, xs, }
        } else {
          acc
        }
      }
      (
        el(
          BarsElement(
            @coord.fold_position(p => p, limits),
            to_items,
            legends,
            to_ticks,
            (top_level, plane) => {
              @isvg.never_node(
                @s.g(
                  attrs=[@sa.class("elm-charts__bar-series")],
                  items(top_level, plane).map(@i.render),
                ),
              )
            },
          ),
        ),
        new_element_index,
      )
    }),
  )
}

// SERIES

///|
/// Add a scatter or line series to your chart:
///
///   @chart.series(data, d => d.x, [
///     @chart.interpolated(d => d.y, attrs=[@ca.monotone]),
///     @chart.scatter(d => d.z, attrs=[@ca.circle]),
///   ])
///
/// The data comes first so that MoonBit can infer the type of `d`.
pub fn[Data, Msg] series(
  data : Array[Data],
  to_x : (Data) -> Double,
  properties : Array[Property[Data, @isvg.Interpolation, @isvg.Dot]],
) -> Element[Data, Msg] {
  series_map(data, d => d, to_x, properties)
}

///|
/// Like `series`, but the data of the items is mapped.
pub fn[Data, A, Msg] series_map(
  data : Array[Data],
  map_data : (Data) -> A,
  to_x : (Data) -> Double,
  properties : Array[Property[Data, @isvg.Interpolation, @isvg.Dot]],
) -> Element[A, Msg] {
  el(
    Indexed((_, index) => {
      let (new_element_index, limits, items) = @produce.to_dot_series(
        index, to_x, properties, data,
      )
      let to_items = (top_level : Plane, local_plane : Plane) => {
        let result = []
        for many in items(top_level, local_plane) {
          for m_ in @m.get_members(many) {
            result.push(@i.map(map_data, m_))
          }
        }
        result
      }
      let legends = @legend.to_dot_legends(index, properties)
      (
        el(
          SeriesElement(
            @coord.fold_position(p => p, limits),
            to_items,
            legends,
            (top_level, p) => {
              @isvg.never_node(
                @s.g(
                  attrs=[@sa.class("elm-charts__dot-series")],
                  items(top_level, p).map(@i.render),
                ),
              )
            },
          ),
        ),
        new_element_index,
      )
    }),
  )
}

// OTHER

///|
/// Group elements, e.g. to return several from a conditional.
pub fn[Data, Msg] list(
  elements : Array[Element[Data, Msg]],
) -> Element[Data, Msg] {
  el(ListOfElements(elements))
}

///|
/// Make a custom element which can be found by events like the built in
/// bars and dots.
pub fn[Data, Msg] custom(
  name~ : String,
  color~ : String,
  position~ : Position,
  format~ : (Data) -> String,
  data~ : Data,
  render~ : (Plane) -> Svg[Never],
) -> Element[Data, Msg] {
  el(
    Indexed((_, el_index) => {
      let item : (Plane, Plane) -> One[Data, Any] = (top_level, plane) => {
        meta: {
          presentation: Any::Custom,
          color,
          datum: data,
          x1: position.x1,
          x2: position.x2,
          y: position.y2,
          is_real: true,
          identification: {
            stack_index: -1,
            series_index: -1,
            data_index: -1,
            absolute_index: -1,
            element_index: el_index,
          },
          name: Some(name),
          tooltip_text: format(data),
          to_any: _ => Any::Custom,
        },
        limits: position,
        position,
        local_plane: plane,
        limits_top: @coord.convert_pos(top_level, plane, position),
        position_top: @coord.convert_pos(top_level, plane, position),
        plane_top: top_level,
        render: () => render(plane),
        tooltip: () => [@produce.tooltip_row(color, name, format(data))],
      }
      (
        el(
          CustomElement(position, item, (top_level, p) => {
            @isvg.never_node(@i.render(item(top_level, p)))
          }),
        ),
        el_index + 1,
      )
    }),
  )
}

///|
/// Add elements given the plane of the chart.
pub fn[Data, Msg] with_plane(
  func : (Plane) -> Array[Element[Data, Msg]],
) -> Element[Data, Msg] {
  el(SubElements((p, _) => func(p)))
}

///|
/// Add elements given all bins of the chart.
pub fn[Data, Msg] with_bins(
  func : (Plane, Array[Many[One[Data, Any]]]) -> Array[Element[Data, Msg]],
) -> Element[Data, Msg] {
  el(SubElements((p, items) => func(p, @m.apply(@m.bins(), items))))
}

///|
/// Add elements given all stacks of the chart.
pub fn[Data, Msg] with_stacks(
  func : (Plane, Array[Many[One[Data, Any]]]) -> Array[Element[Data, Msg]],
) -> Element[Data, Msg] {
  el(SubElements((p, items) => func(p, @m.apply(@m.stacks(), items))))
}

///|
/// Add elements given all bars of the chart.
pub fn[Data, Msg] with_bars(
  func : (Plane, Array[One[Data, @isvg.Bar]]) -> Array[Element[Data, Msg]],
) -> Element[Data, Msg] {
  el(SubElements((p, items) => func(p, @m.apply(@m.bars(), items))))
}

///|
/// Add elements given all dots of the chart.
pub fn[Data, Msg] with_dots(
  func : (Plane, Array[One[Data, @isvg.Dot]]) -> Array[Element[Data, Msg]],
) -> Element[Data, Msg] {
  el(SubElements((p, items) => func(p, @m.apply(@m.dots(), items))))
}

///|
/// Add elements given all items of the chart.
pub fn[Data, Msg] with_items(
  func : (Plane, Array[One[Data, Any]]) -> Array[Element[Data, Msg]],
) -> Element[Data, Msg] {
  el(SubElements((p, items) => func(p, items)))
}

///|
/// Add elements for each of the given values, e.g. hovered items:
///
///   @chart.each(model.hovering, (_, item) => [@chart.tooltip(item)])
pub fn[A, Data, Msg] each(
  items : Array[A],
  func : (Plane, A) -> Array[Element[Data, Msg]],
) -> Element[Data, Msg] {
  el(SubElements((p, _) => flat_map(items, a => func(p, a))))
}

///|
fn[A, B] flat_map(items : Array[A], func : (A) -> Array[B]) -> Array[B] {
  let result = []
  for item in items {
    result.append(func(item))
  }
  result
}

///|
/// Add elements for each bin (with real values).
pub fn[Data, Msg] each_bin(
  func : (Plane, Many[One[Data, Any]]) -> Array[Element[Data, Msg]],
) -> Element[Data, Msg] {
  each_custom(@m.and_then(@m.bins(), @m.and_then(@m.real(), @m.any())), func)
}

///|
/// Add elements for each stack (with real values).
pub fn[Data, Msg] each_stack(
  func : (Plane, Many[One[Data, Any]]) -> Array[Element[Data, Msg]],
) -> Element[Data, Msg] {
  each_custom(@m.and_then(@m.stacks(), @m.and_then(@m.real(), @m.any())), func)
}

///|
/// Add elements for each bar (with a real value).
pub fn[Data, Msg] each_bar(
  func : (Plane, One[Data, @isvg.Bar]) -> Array[Element[Data, Msg]],
) -> Element[Data, Msg] {
  each_custom(@m.and_then(@m.real(), @m.bars()), func)
}

///|
/// Add elements for each dot (with a real value).
pub fn[Data, Msg] each_dot(
  func : (Plane, One[Data, @isvg.Dot]) -> Array[Element[Data, Msg]],
) -> Element[Data, Msg] {
  each_custom(@m.and_then(@m.real(), @m.dots()), func)
}

///|
/// Add elements for each item (with a real value).
pub fn[Data, Msg] each_item(
  func : (Plane, One[Data, Any]) -> Array[Element[Data, Msg]],
) -> Element[Data, Msg] {
  each_custom(@m.and_then(@m.real(), @m.any()), func)
}

///|
/// Add elements for each item of a custom remodelling of the items.
pub fn[Data, A, Msg] each_custom(
  grouping : @m.Remodel[One[Data, Any], A],
  func : (Plane, A) -> Array[Element[Data, Msg]],
) -> Element[Data, Msg] {
  el(
    SubElements((p, items) => {
      flat_map(@m.apply(grouping, items), a => func(p, a))
    }),
  )
}

///|
/// Add legends for the properties of the chart at a point of the plane:
///
///   @chart.legends_at(@ca.min, @ca.max, attrs=[@ca.column, @ca.move_right(15)])
pub fn[Data, Msg] legends_at(
  to_x : (Axis) -> Double,
  to_y : (Axis) -> Double,
  attrs~ : Array[Attribute[@isvg.Legends]] = [],
  legend~ : Array[Attribute[@isvg.Legend]] = [],
) -> Element[Data, Msg] {
  el(
    HtmlElement((p, legends) => {
      let view_legend = (l : @legend.Legend) => {
        match l {
          BarLegend(name, bar_attrs) =>
            @cs.bar_legend(attrs=[@ca.title(name), ..legend], bar=bar_attrs)
          LineLegend(name, inter_attrs, dot_attrs) =>
            @cs.line_legend(
              attrs=[@ca.title(name), ..legend],
              interpolation=inter_attrs,
              dot=dot_attrs,
            )
        }
      }
      @cs.legends_at(p, to_x(p.x), to_y(p.y), attrs~, legends.map(view_legend))
    }),
  )
}

///|
/// Generate "nice" values within an axis and add elements for each:
///
///   @chart.generate(10, @chart.ints, p => p.x, (p, v) => [@chart.x_tick(attrs=[@ca.x(v.to_double())])])
pub fn[A, Data, Msg] generate(
  num : Int32,
  gen : Generator[A],
  limit : (Plane) -> Axis,
  attrs~ : Array[Attribute[Axis]] = [],
  func : (Plane, A) -> Array[Element[Data, Msg]],
) -> Element[Data, Msg] {
  el(
    SubElements((p, _) => {
      let items = @isvg.generate(num, gen, @helpers.apply(attrs, limit(p)))
      flat_map(items, a => func(p, a))
    }),
  )
}

///|
/// Add a label at a point of the plane.
pub fn[Data, Msg] label(
  attrs~ : Array[Attribute[@isvg.Label]] = [],
  inner : Array[Svg[Msg]],
  point : Point,
) -> Element[Data, Msg] {
  el(SvgElement(p => @cs.label(p, attrs~, inner, point)))
}

///|
/// Add a label at a point given by functions of the axes, e.g.
/// `@chart.label_at(@ca.middle, @ca.max, [@s.text("Title")])`.
pub fn[Data, Msg] label_at(
  to_x : (Axis) -> Double,
  to_y : (Axis) -> Double,
  attrs~ : Array[Attribute[@isvg.Label]] = [],
  inner : Array[Svg[Msg]],
) -> Element[Data, Msg] {
  el(
    SvgElement(p => @cs.label(p, attrs~, inner, { x: to_x(p.x), y: to_y(p.y), })),
  )
}

///|
/// Add a line (see `@cs.line` for how to place it).
pub fn[Data, Msg] line(
  attrs~ : Array[Attribute[@isvg.Line]] = [],
) -> Element[Data, Msg] {
  el(SvgElement(p => @cs.line(p, attrs~)))
}

///|
/// Add a rectangle.
pub fn[Data, Msg] rect(
  attrs~ : Array[Attribute[@isvg.Rect]] = [],
) -> Element[Data, Msg] {
  el(SvgElement(p => @cs.rect(p, attrs~)))
}

///|
/// Add arbitrary SVG.
pub fn[Data, Msg] svg(func : (Plane) -> Svg[Msg]) -> Element[Data, Msg] {
  el(SvgElement(func))
}

///|
/// Add arbitrary HTML, positioned over (or under) the chart.
pub fn[Data, Msg] html(func : (Plane) -> Html[Msg]) -> Element[Data, Msg] {
  el(HtmlElement((p, _) => func(p)))
}

///|
/// Add arbitrary SVG at a point given by functions of the axes, offset by
/// some SVG units.
pub fn[Data, Msg] svg_at(
  to_x : (Axis) -> Double,
  to_y : (Axis) -> Double,
  x_off : Double,
  y_off : Double,
  view : Array[Svg[Msg]],
) -> Element[Data, Msg] {
  el(
    SvgElement(p => {
      @s.g(
        attrs=[@isvg.position(p, 0, to_x(p.x), to_y(p.y), x_off, y_off)],
        view,
      )
    }),
  )
}

///|
/// Add arbitrary HTML at a point given by functions of the axes.
pub fn[Data, Msg] html_at(
  to_x : (Axis) -> Double,
  to_y : (Axis) -> Double,
  x_off : Double,
  y_off : Double,
  attrs~ : Array[@vd.Attribute[Msg]] = [],
  view : Array[Html[Msg]],
) -> Element[Data, Msg] {
  el(
    HtmlElement((p, _) => {
      @isvg.position_html(p, to_x(p.x), to_y(p.y), x_off, y_off, attrs, view)
    }),
  )
}

///|
/// An element which shows nothing.
pub fn[Data, Msg] none() -> Element[Data, Msg] {
  el(HtmlElement((_, _) => @vd.text("")))
}

// DATA HELPERS

///|
/// A bin of data, see `binned`.
#derive(Eq, Debug)
pub(all) struct Bin[Data] {
  bin : Double
  data : Array[Data]
}

///|
/// Gather data into bins of the given width, e.g. for histograms. Empty bins
/// between the smallest and largest one are included.
pub fn[Data] binned(
  data : Array[Data],
  bin_width : Double,
  func : (Data) -> Double,
) -> Array[Bin[Data]] {
  let bins : Map[Int32, Array[Data]] = Map([])
  for datum in data {
    let key = (func(datum) / bin_width).floor().to_int()
    match bins.get(key) {
      Some(ds) => ds.push(datum)
      None => bins[key] = [datum]
    }
  }
  let keys = bins.keys().to_array()
  if keys.length() > 0 {
    let smallest = keys.fold(init=keys[0], (a, b) => if a < b { a } else { b })
    let largest = keys.fold(init=keys[0], (a, b) => if a > b { a } else { b })
    // Elm-charts fills the holes up to (but not including) the largest key.
    let mut k = smallest
    while k + 1 < largest {
      if !bins.contains(k + 1) {
        bins[k + 1] = []
      }
      k = k + 1
    }
  }
  let sorted = bins.keys().to_array()
  sorted.sort()
  sorted.map(key => {
    bin: key.to_double() * bin_width,
    data: bins.get(key).unwrap(),
  })
}

// HELPERS

///|
priv struct TickValue {
  value : Double
  label : String
}

///|
fn generate_values(
  amount : Int32,
  tick : @isvg.TickType,
  maybe_format : ((Double) -> String)?,
  axis : Axis,
) -> Array[TickValue] {
  fn label(value : Double, default : String) -> String {
    match maybe_format {
      Some(formatter) => formatter(value)
      None => default
    }
  }

  match tick {
    Floats =>
      @isvg.generate(amount, @isvg.floats, axis).map(v => {
        value: v,
        label: label(v, fs(v)),
      })
    Ints =>
      @isvg.generate(amount, @isvg.ints, axis).map(i => {
        value: i.to_double(),
        label: label(i.to_double(), i.to_string()),
      })
    Times(zone) =>
      @isvg.generate(amount, @isvg.times(zone), axis).map(t => {
        let value = t.timestamp.to_millis().to_double()
        { value, label: label(value, @isvg.format_time(zone, t)), }
      })
  }
}
