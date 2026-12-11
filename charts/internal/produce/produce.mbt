// Port of elm-charts `Internal.Produce`: turns properties and data into
// rendered items.

///|
using @coord {type Plane, type Position}

///|
using @helpers {type Attribute, type Never}

///|
using @i {type One, type Any}

///|
using @m {type Many}

///|
using @p {type Property, type Identification}

///|
/// Elements produce their limits and, given the top level plane and their
/// local plane, their items.
pub type Produced[Data] = (
  Int32,
  Array[Position],
  (Plane, Plane) -> Array[Many[One[Data, Any]]],
)

///|
priv struct Bin[Data] {
  datum : Data
  start : Double
  end : Double
}

///|
fn[Data] to_bin(
  bars_config : @config.Bars[Data],
  index : Int32,
  prev : Data?,
  curr : Data,
  next : Data?,
) -> Bin[Data] {
  match (bars_config.x1, bars_config.x2) {
    (None, None) =>
      {
        datum: curr,
        start: (index + 1).to_double() - 0.5,
        end: (index + 1).to_double() + 0.5,
      }
    (Some(to_x1), None) =>
      match (prev, next) {
        (_, Some(next)) =>
          { datum: curr, start: to_x1(curr), end: to_x1(next), }
        (Some(prev), None) =>
          {
            datum: curr,
            start: to_x1(curr),
            end: to_x1(curr) + (to_x1(curr) - to_x1(prev)),
          }
        (None, None) =>
          { datum: curr, start: to_x1(curr), end: to_x1(curr) + 1, }
      }
    (None, Some(to_x2)) =>
      match (prev, next) {
        (Some(prev), _) =>
          { datum: curr, start: to_x2(prev), end: to_x2(curr), }
        (None, Some(next)) =>
          {
            datum: curr,
            start: to_x2(curr) - (to_x2(next) - to_x2(curr)),
            end: to_x2(curr),
          }
        (None, None) =>
          { datum: curr, start: to_x2(curr) - 1, end: to_x2(curr), }
      }
    (Some(to_x1), Some(to_x2)) =>
      { datum: curr, start: to_x1(curr), end: to_x2(curr), }
  }
}

///|
fn[Data] group_items(
  top_level : Plane,
  local_plane : Plane,
  items : Array[One[Data, Any]],
  render : () -> @vd.Node[Never],
) -> Many[One[Data, Any]]? {
  if items.is_empty() {
    return None
  }
  let group_limits = @coord.fold_position(@i.get_limits, items)
  let group_position = @coord.fold_position(@i.get_position, items)
  Some({
    meta: (items[0], items[1:].to_owned()),
    limits: group_limits,
    position: group_position,
    local_plane,
    limits_top: @coord.convert_pos(top_level, local_plane, group_limits),
    position_top: @coord.convert_pos(top_level, local_plane, group_position),
    plane_top: top_level,
    render,
    tooltip: () => {
      let rows = []
      for item in items {
        rows.append(@i.tooltip(item))
      }
      [@h.table(attrs=[@ha.style("margin", "0")], rows)]
    },
  })
}

///|
/// Produce the items of a bar series.
pub fn[Data, Inter] to_bar_series(
  element_index : Int32,
  bars_attrs : Array[Attribute[@config.Bars[Data]]],
  properties : Array[Property[Data, Inter, @isvg.Bar]],
  data : Array[Data],
) -> Produced[Data] {
  let bars_config = @helpers.apply(bars_attrs, @config.default_bars())
  let num_of_stacks = if bars_config.grouped {
    properties.length().to_double()
  } else {
    1
  }
  let bins = @helpers.with_surround(data, (i, prev, curr, next) => {
    to_bin(bars_config, i, prev, curr, next)
  })
  fn for_each_data_point(
    absolute_index : Int32,
    stack_index : Int32,
    series_index : Int32,
    num_of_bars_in_stack : Int32,
    config : @p.Config[Data, Inter, @isvg.Bar],
    data_index : Int32,
    bin : Bin[Data],
  ) -> (Position, (Plane, Plane) -> One[Data, Any]) {
    let identification : Identification = {
      stack_index,
      series_index,
      absolute_index,
      data_index,
      element_index,
    }
    let y_sum = (config.to_y_sum)(bin.datum)
    let y = (config.to_y)(bin.datum)
    let length = bin.end - bin.start
    let margin = length * bars_config.margin
    let spacing = length * bars_config.spacing
    let width = (length - margin * 2 - (num_of_stacks - 1) * spacing) /
      num_of_stacks
    let offset = if bars_config.grouped {
      stack_index.to_double() * width + stack_index.to_double() * spacing
    } else {
      0
    }
    let x1 = bin.start + margin + offset
    let x2 = bin.start + margin + offset + width
    let min_y = (v : Double) => {
      if num_of_bars_in_stack > 1 {
        @helpers.fmax(0, v)
      } else {
        v
      }
    }
    let y1 = min_y(y_sum.unwrap_or(0) - y.unwrap_or(0))
    let y2 = min_y(y_sum.unwrap_or(0))
    let is_top = series_index == 0
    let is_bottom = series_index == num_of_bars_in_stack - 1
    let is_single = num_of_bars_in_stack == 1
    let round_top = if is_single || is_top { bars_config.round_top } else { 0 }
    let round_bottom = if is_single || is_bottom {
      bars_config.round_bottom
    } else {
      0
    }
    let default_color = @helpers.to_default_color(absolute_index)
    let basic_attributes : Array[Attribute[@isvg.Bar]] = [
      @ca.round_top(round_top),
      @ca.round_bottom(round_bottom),
      @ca.color(default_color),
      @ca.border(default_color),
    ]
    let presentation = update_border(
      default_color,
      update_color_if_gradient_is_set(
        default_color,
        @helpers.apply(
          [
            ..basic_attributes,
            ..config.presentation,
            ..(config.variation)(identification, bin.datum),
          ],
          @isvg.default_bar(),
        ),
      ),
    )
    let limits : Position = {
      x1: bin.start,
      x2: bin.end,
      y1: @helpers.fmin(y1, y2),
      y2: @helpers.fmax(y1, y2),
    }
    let position : Position = { x1, x2, y1, y2, }
    let tooltip_text = (config.tooltip_text)(bin.datum)
    (
      limits,
      (top_level, local_plane) => {
        meta: {
          presentation: Bar(presentation),
          color: presentation.color,
          datum: bin.datum,
          x1: bin.start,
          x2: bin.end,
          y: y.unwrap_or(0),
          is_real: y is Some(_),
          identification,
          name: config.tooltip_name,
          tooltip_text,
          to_any: a => a,
        },
        limits,
        position,
        local_plane,
        limits_top: @coord.convert_pos(top_level, local_plane, limits),
        position_top: @coord.convert_pos(top_level, local_plane, position),
        plane_top: top_level,
        render: () => @isvg.bar(local_plane, presentation, position),
        tooltip: () => {
          [
            tooltip_row(
              presentation.color,
              to_default_name(identification, config.tooltip_name),
              tooltip_text,
            ),
          ]
        },
      },
    )
  }

  fn for_each_bar_series_config(
    absolute_index : Int32,
    stack_index : Int32,
    num_of_bars_in_stack : Int32,
    series_index : Int32,
    config : @p.Config[Data, Inter, @isvg.Bar],
  ) -> (Array[Position], (Plane, Plane) -> Many[One[Data, Any]]?) {
    let absolute_index_new = absolute_index + series_index
    let points = bins.mapi((data_index, bin) => {
      for_each_data_point(
        absolute_index_new, stack_index, series_index, num_of_bars_in_stack, config,
        data_index, bin,
      )
    })
    (
      points.map(p => p.0),
      (top_level, local_plane) => {
        let bar_items = points.map(p => (p.1)(top_level, local_plane))
        group_items(top_level, local_plane, bar_items, () => {
          @s.g(
            attrs=[@sa.class("elm-charts__series")],
            bar_items.map(@i.render),
          )
        })
      },
    )
  }

  let limits : Array[Position] = []
  let item_fns : Array[(Plane, Plane) -> Many[One[Data, Any]]?] = []
  let mut absolute_index = element_index
  for stack_index, property in properties {
    let series = match property {
      NotStacked(config) =>
        [for_each_bar_series_config(absolute_index, stack_index, 1, 0, config)]
      Stacked(configs) =>
        configs.mapi((i, config) => {
          for_each_bar_series_config(
            absolute_index,
            stack_index,
            configs.length(),
            i,
            config,
          )
        })
    }
    for s in series {
      limits.append(s.0)
      item_fns.push(s.1)
    }
    absolute_index = absolute_index + series.length()
  }
  (
    absolute_index,
    limits,
    (top_level, local_plane) => {
      item_fns.filter_map(f => f(top_level, local_plane))
    },
  )
}

///|
fn update_color_if_gradient_is_set(
  default_color : String,
  product : @isvg.Bar,
) -> @isvg.Bar {
  match product.design {
    Some(Gradient(colors)) if colors.length() > 0 =>
      if product.color == default_color {
        { ..product, color: colors[0], }
      } else {
        product
      }
    _ => product
  }
}

///|
fn update_border(default_color : String, product : @isvg.Bar) -> @isvg.Bar {
  if product.border == default_color {
    { ..product, border: product.color, }
  } else {
    product
  }
}

// SERIES

///|
/// Produce the items of a scatter or line series.
pub fn[Data] to_dot_series(
  element_index : Int32,
  to_x : (Data) -> Double,
  properties : Array[Property[Data, @isvg.Interpolation, @isvg.Dot]],
  data : Array[Data],
) -> Produced[Data] {
  fn for_each_data_point(
    absolute_index : Int32,
    stack_index : Int32,
    series_index : Int32,
    config : @p.Config[Data, @isvg.Interpolation, @isvg.Dot],
    interpolation_config : @isvg.Interpolation,
    data_index : Int32,
    datum : Data,
  ) -> (Position, (Plane, Plane) -> One[Data, Any]) {
    let identification : Identification = {
      stack_index,
      series_index,
      absolute_index,
      data_index,
      element_index,
    }
    let default_attrs : Array[Attribute[@isvg.Dot]] = [
      @ca.color(interpolation_config.color),
      @ca.border(interpolation_config.color),
      if interpolation_config.method_ is None {
        @ca.circle
      } else {
        @ca.no_change
      },
    ]
    let dot_config = @helpers.apply(
      [
        ..default_attrs,
        ..config.presentation,
        ..(config.variation)(identification, datum),
      ],
      @isvg.default_dot(),
    )
    let radius = match dot_config.shape {
      Some(shape) => @isvg.to_radius(dot_config.size, shape)
      None => 0
    }
    let y = (config.to_y_sum)(datum).unwrap_or(0)
    let x = to_x(datum)
    let tooltip_text_color = if dot_config.color == "white" {
      if dot_config.border == "white" {
        interpolation_config.color
      } else {
        dot_config.border
      }
    } else {
      dot_config.color
    }
    let limits : Position = { x1: x, x2: x, y1: y, y2: y, }
    let tooltip_text = (config.tooltip_text)(datum)
    let is_real = (config.to_y)(datum) is Some(_)
    (
      limits,
      (top_level, local_plane) => {
        let radius_x = @coord.scale_cartesian_x(local_plane, radius)
        let radius_y = @coord.scale_cartesian_y(local_plane, radius)
        let position : Position = {
          x1: x - radius_x,
          x2: x + radius_x,
          y1: y - radius_y,
          y2: y + radius_y,
        }
        {
          meta: {
            presentation: Dot(dot_config),
            color: tooltip_text_color,
            datum,
            x1: x,
            x2: x,
            y,
            is_real,
            identification,
            name: config.tooltip_name,
            tooltip_text,
            to_any: a => a,
          },
          limits,
          position,
          local_plane,
          limits_top: @coord.convert_pos(top_level, local_plane, limits),
          position_top: @coord.convert_pos(top_level, local_plane, position),
          plane_top: top_level,
          render: () => {
            if is_real {
              @isvg.dot(
                local_plane,
                (p : @coord.Point) => p.x,
                (p : @coord.Point) => p.y,
                dot_config,
                { x, y, },
              )
            } else {
              @vd.text("")
            }
          },
          tooltip: () => {
            [
              tooltip_row(
                tooltip_text_color,
                to_default_name(identification, config.tooltip_name),
                tooltip_text,
              ),
            ]
          },
        }
      },
    )
  }

  fn for_each_line(
    is_stacked : Bool,
    absolute_index : Int32,
    stack_index : Int32,
    series_index : Int32,
    config : @p.Config[Data, @isvg.Interpolation, @isvg.Dot],
  ) -> (Array[Position], (Plane, Plane) -> Many[One[Data, Any]]?) {
    let absolute_index_new = absolute_index + series_index
    let default_color = @helpers.to_default_color(absolute_index_new)
    let default_opacity = if is_stacked { 0.4 } else { 0 }
    let interpolation_attrs : Array[Attribute[@isvg.Interpolation]] = [
      @ca.color(default_color),
      @ca.opacity(default_opacity),
    ]
    let interpolation_config = @helpers.apply(
      [..interpolation_attrs, ..config.interpolation],
      @isvg.default_interpolation(),
    )
    let points = data.mapi((data_index, datum) => {
      for_each_data_point(
        absolute_index_new, stack_index, series_index, config, interpolation_config,
        data_index, datum,
      )
    })
    let to_bottom = (datum : Data) => {
      match ((config.to_y)(datum), (config.to_y_sum)(datum)) {
        (Some(y), Some(y_sum)) => Some(y_sum - y)
        _ => None
      }
    }
    (
      points.map(p => p.0),
      (top_level, local_plane) => {
        let dot_items = points.map(p => (p.1)(top_level, local_plane))
        group_items(top_level, local_plane, dot_items, () => {
          @s.g(attrs=[@sa.class("elm-charts__series")], [
            @isvg.area(
              local_plane,
              to_x,
              Some(to_bottom),
              config.to_y_sum,
              interpolation_config,
              data,
            ),
            @isvg.interpolation(
              local_plane,
              to_x,
              config.to_y_sum,
              interpolation_config,
              data,
            ),
            @s.g(
              attrs=[@sa.class("elm-charts__dots")],
              dot_items.map(@i.render),
            ),
          ])
        })
      },
    )
  }

  let limits : Array[Position] = []
  let item_fns : Array[(Plane, Plane) -> Many[One[Data, Any]]?] = []
  let mut absolute_index = element_index
  for stack_index, property in properties {
    let series = match property {
      NotStacked(config) =>
        [for_each_line(false, absolute_index, stack_index, 0, config)]
      Stacked(configs) =>
        configs.mapi((i, config) => {
          for_each_line(true, absolute_index, stack_index, i, config)
        })
    }
    for s in series {
      limits.append(s.0)
      item_fns.push(s.1)
    }
    absolute_index = absolute_index + series.length()
  }
  (
    absolute_index,
    limits,
    (top_level, local_plane) => {
      item_fns.filter_map(f => f(top_level, local_plane))
    },
  )
}

// RENDER

///|
/// A row of the default tooltip.
pub fn[Msg] tooltip_row(
  color : String,
  title : String,
  text : String,
) -> @vd.Node[Msg] {
  @h.tr([
    @h.td(
      attrs=[
        @ha.style("color", color),
        @ha.style("padding", "0"),
        @ha.style("padding-right", "3px"),
      ],
      [@h.text(title + ":")],
    ),
    @h.td(attrs=[@ha.style("text-align", "right"), @ha.style("padding", "0")], [
      @h.text(text),
    ]),
  ])
}

///|
pub fn to_default_name(ids : Identification, name : String?) -> String {
  match name {
    Some(name) => name
    None => "Property #\{ids.absolute_index + 1}"
  }
}
