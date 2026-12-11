// Port of elm-charts `Internal.Legend`.

///|
using @helpers {type Attribute}

///|
/// The legend of a property, collected from bar and line series.
pub(all) enum Legend {
  BarLegend(String, Array[Attribute[@isvg.Bar]])
  LineLegend(
    String,
    Array[Attribute[@isvg.Interpolation]],
    Array[Attribute[@isvg.Dot]],
  )
}

///|
pub fn[Data, Inter] to_bar_legends(
  el_index : Int32,
  bars_attrs : Array[Attribute[@config.Bars[Data]]],
  properties : Array[@p.Property[Data, Inter, @isvg.Bar]],
) -> Array[Legend] {
  let bars_config = @helpers.apply(bars_attrs, @config.default_bars())
  let configs = []
  for property in properties {
    configs.append(@p.to_configs(property))
  }
  configs.mapi((prop_index, prop) => {
    let color_index = el_index + prop_index
    let default_name = "Property #\{color_index + 1}"
    let default_color = @helpers.to_default_color(color_index)
    let rounding = @helpers.fmax(
      bars_config.round_top,
      bars_config.round_bottom,
    )
    let default_attrs : Array[Attribute[@isvg.Bar]] = [
      @ca.round_top(rounding),
      @ca.round_bottom(rounding),
      @ca.color(default_color),
      @ca.border(default_color),
    ]
    let attrs_org = [..default_attrs, ..prop.presentation]
    let product_org = @helpers.apply(attrs_org, @isvg.default_bar())
    let attrs = if product_org.border == default_color {
      [..attrs_org, @ca.border(product_org.color)]
    } else {
      attrs_org
    }
    BarLegend(prop.tooltip_name.unwrap_or(default_name), attrs)
  })
}

///|
pub fn[Data] to_dot_legends(
  el_index : Int32,
  properties : Array[@p.Property[Data, @isvg.Interpolation, @isvg.Dot]],
) -> Array[Legend] {
  let result = []
  for property in properties {
    let props = @p.to_configs(property)
    for prop in props {
      let color_index = el_index + result.length()
      let default_opacity = if props.length() > 1 { 0.4 } else { 0 }
      let inter_attrs : Array[Attribute[@isvg.Interpolation]] = [
        @ca.color(@helpers.to_default_color(color_index)),
        @ca.opacity(default_opacity),
        ..prop.interpolation,
      ]
      let inter_config = @helpers.apply(
        inter_attrs,
        @isvg.default_interpolation(),
      )
      let default_attrs : Array[Attribute[@isvg.Dot]] = [
        @ca.color(inter_config.color),
        @ca.border(inter_config.color),
        if inter_config.method_ is None {
          @ca.circle
        } else {
          @ca.no_change
        },
      ]
      let dot_attrs = [..default_attrs, ..prop.presentation]
      let default_name = "Property #\{color_index + 1}"
      result.push(
        LineLegend(
          prop.tooltip_name.unwrap_or(default_name),
          inter_attrs,
          dot_attrs,
        ),
      )
    }
  }
  result
}
