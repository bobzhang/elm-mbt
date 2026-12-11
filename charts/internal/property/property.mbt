// Port of elm-charts `Internal.Property`.

///|
using @helpers {type Attribute}

///|
/// A property of the data to chart (a bar or a line), possibly stacked.
pub(all) enum Property[Data, Inter, Deco] {
  NotStacked(Config[Data, Inter, Deco])
  Stacked(Array[Config[Data, Inter, Deco]])
}

///|
pub(all) struct Config[Data, Inter, Deco] {
  /// The y value of the property.
  to_y : (Data) -> Double?
  /// The y value of the property as stacked upon the ones below.
  to_y_sum : (Data) -> Double?
  interpolation : Array[Attribute[Inter]]
  presentation : Array[Attribute[Deco]]
  variation : (Identification, Data) -> Array[Attribute[Deco]]
  tooltip_name : String?
  tooltip_text : (Data) -> String
}

///|
/// Where an item comes from.
#derive(Eq, Debug, Hash)
pub(all) struct Identification {
  /// Index of the stack.
  stack_index : Int32
  /// Index of the series within a stack.
  series_index : Int32
  /// Index of series within the total set of series.
  absolute_index : Int32
  /// Index of data point within data.
  data_index : Int32
  /// Index of element within chart.
  element_index : Int32
}

///|
pub fn[Data, Inter, Deco] not_stacked(
  to_y : (Data) -> Double?,
  interpolation : Array[Attribute[Inter]],
  presentation : Array[Attribute[Deco]],
) -> Property[Data, Inter, Deco] {
  NotStacked({
    to_y,
    to_y_sum: to_y,
    interpolation,
    presentation,
    variation: (_, _) => [],
    tooltip_name: None,
    tooltip_text: datum => {
      match to_y(datum) {
        Some(y) => @helpers.float_to_string(y)
        None => "N/A"
      }
    },
  })
}

///|
/// Stack properties upon each other. Stacks inside stacks are flattened.
pub fn[Data, Inter, Deco] stacked(
  properties : Array[Property[Data, Inter, Deco]],
) -> Property[Data, Inter, Deco] {
  let configs : Array[Config[Data, Inter, Deco]] = []
  for i = properties.length() - 1; i >= 0; i = i - 1 {
    configs.append(to_configs(properties[i]))
  }
  // Collect the toY functions of the properties below the current one in
  // the stack and sum them to get the stacked y value.
  let result : Array[Config[Data, Inter, Deco]] = []
  let to_ys : Array[(Data) -> Double?] = []
  for config in configs {
    to_ys.push(config.to_y)
    let below = to_ys.copy()
    result.push({ ..config, to_y_sum: datum => to_y_sum(below, datum), })
  }
  result.rev_in_place()
  Stacked(result)
}

///|
fn[Data] to_y_sum(to_ys : Array[(Data) -> Double?], datum : Data) -> Double? {
  let mut sum = 0.0
  for to_y in to_ys {
    match to_y(datum) {
      Some(y) => sum = sum + y
      // If any value in the stack is missing, we cannot show it.
      None => return None
    }
  }
  Some(sum)
}

///|
fn[Data, Inter, Deco] map_configs(
  property : Property[Data, Inter, Deco],
  update : (Config[Data, Inter, Deco]) -> Config[Data, Inter, Deco],
) -> Property[Data, Inter, Deco] {
  match property {
    NotStacked(config) => NotStacked(update(config))
    Stacked(configs) => Stacked(configs.map(update))
  }
}

///|
pub fn[Data, Inter, Deco] tooltip_text(
  property : Property[Data, Inter, Deco],
  new_tooltip_text : (Double?) -> String,
) -> Property[Data, Inter, Deco] {
  map_configs(property, config => {
    ..config,
    tooltip_text: datum => new_tooltip_text((config.to_y)(datum)),
  })
}

///|
pub fn[Data, Inter, Deco] name(
  property : Property[Data, Inter, Deco],
  new_name : String,
) -> Property[Data, Inter, Deco] {
  map_configs(property, config => { ..config, tooltip_name: Some(new_name), })
}

///|
pub fn[Data, Inter, Deco] variation(
  property : Property[Data, Inter, Deco],
  new_variation : (Identification, Data) -> Array[Attribute[Deco]],
) -> Property[Data, Inter, Deco] {
  map_configs(property, config => {
    ..config,
    variation: (ids, datum) => {
      [..(config.variation)(ids, datum), ..new_variation(ids, datum)]
    },
  })
}

///|
pub fn[Data, Inter, Deco] to_configs(
  property : Property[Data, Inter, Deco],
) -> Array[Config[Data, Inter, Deco]] {
  match property {
    NotStacked(config) => [config]
    Stacked(configs) => configs
  }
}
