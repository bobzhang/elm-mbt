// Port of elm-charts `Chart.Item`: functions for working with rendered
// chart items, e.g. those found by `Chart.Events` for a tooltip:
//
//   @chart.each(model.hovering, (p, item) => [
//     @chart.tooltip(item),
//     @chart.label(attrs=[], [@s.text(@ci.get_name(item))], @ci.get_top(p, item)),
//   ])

///|
pub using @coord {type Plane, type Point, type Position}

///|
pub using @i {type Rendered, type One, type Any, type OneMeta}

///|
pub using @m {type Many, type Remodel}

///|
using @helpers {type Never}

///|
/// Any rendered item: a single item (`One`) or a group (`Many`).
pub type Item[X] = Rendered[X]

///|
/// The presentation of a bar.
pub type Bar = @isvg.Bar

///|
/// The presentation of a dot.
pub type Dot = @isvg.Dot

///|
/// The default tooltip of the item.
pub fn[X] get_tooltip(item : Item[X]) -> Array[@vd.Node[Never]] {
  @i.tooltip(item)
}

///|
pub fn[X] get_center(p : Plane, item : Item[X]) -> Point {
  @coord.center(@i.get_position_in(p, item))
}

///|
pub fn[X] get_left(p : Plane, item : Item[X]) -> Point {
  @coord.left(@i.get_position_in(p, item))
}

///|
pub fn[X] get_right(p : Plane, item : Item[X]) -> Point {
  @coord.right(@i.get_position_in(p, item))
}

///|
pub fn[X] get_top(p : Plane, item : Item[X]) -> Point {
  @coord.top(@i.get_position_in(p, item))
}

///|
pub fn[X] get_top_left(p : Plane, item : Item[X]) -> Point {
  @coord.top_left(@i.get_position_in(p, item))
}

///|
pub fn[X] get_top_right(p : Plane, item : Item[X]) -> Point {
  @coord.top_right(@i.get_position_in(p, item))
}

///|
pub fn[X] get_bottom(p : Plane, item : Item[X]) -> Point {
  @coord.bottom(@i.get_position_in(p, item))
}

///|
pub fn[X] get_bottom_left(p : Plane, item : Item[X]) -> Point {
  @coord.bottom_left(@i.get_position_in(p, item))
}

///|
pub fn[X] get_bottom_right(p : Plane, item : Item[X]) -> Point {
  @coord.bottom_right(@i.get_position_in(p, item))
}

///|
/// The position of the item in the given plane.
pub fn[X] get_position(p : Plane, item : Item[X]) -> Position {
  @i.get_position_in(p, item)
}

///|
/// The limits of the item, in its own plane.
pub fn[X] get_limits(item : Item[X]) -> Position {
  @i.get_limits(item)
}

// ONE

///|
pub fn[Data, X] get_data(item : One[Data, X]) -> Data {
  @i.get_datum(item)
}

///|
pub fn[Data, X] get_x(item : One[Data, X]) -> Double {
  @i.get_x(item)
}

///|
pub fn[Data, X] get_x1(item : One[Data, X]) -> Double {
  @i.get_x1(item)
}

///|
pub fn[Data, X] get_x2(item : One[Data, X]) -> Double {
  @i.get_x2(item)
}

///|
pub fn[Data, X] get_y(item : One[Data, X]) -> Double {
  @i.get_y(item)
}

///|
/// The name of the property (`@chart.named`), or `Property #n`.
pub fn[Data, X] get_name(item : One[Data, X]) -> String {
  @i.get_name(item)
}

///|
pub fn[Data, X] get_color(item : One[Data, X]) -> String {
  @i.get_color(item)
}

///|
/// The formatted value, as shown in the default tooltip.
pub fn[Data, X] get_tooltip_value(item : One[Data, X]) -> String {
  @i.get_tooltip_value(item)
}

///|
pub fn[Data] get_size(item : One[Data, Dot]) -> Double {
  @i.get_size(item)
}

///|
/// Whether the item has a y value (and is not just a placeholder for a
/// missing one).
pub fn[Data, X] is_real(item : One[Data, X]) -> Bool {
  @i.is_real(item)
}

///|
pub fn[Data, X] is_same(a : One[Data, X], b : One[Data, X]) -> Bool {
  @i.is_same(a, b)
}

///|
/// Change the data of items, dropping those for which `func` gives `None`.
pub fn[A, B, X] filter(
  func : (A) -> B?,
  items : Array[One[A, X]],
) -> Array[One[B, X]] {
  @i.filter_map(func, items)
}

// MANY

///|
pub fn[Data, X] get_members(many : Many[One[Data, X]]) -> Array[One[Data, X]] {
  @m.get_members(many)
}

///|
pub fn[Data, X] get_member(many : Many[One[Data, X]]) -> One[Data, X] {
  @m.get_member(many)
}

///|
pub fn[Data, X] get_datas(many : Many[One[Data, X]]) -> Array[Data] {
  @m.get_datas(many)
}

///|
pub fn[Data, X] get_one_data(many : Many[One[Data, X]]) -> Data {
  @m.get_data(many)
}

// REMODELLING

///|
pub fn[A, B] apply(remodel : Remodel[A, B], items : Array[A]) -> Array[B] {
  @m.apply(remodel, items)
}

///|
/// Remodel with `first`, then with `second`:
/// `@ci.and_then(@ci.bins(), @ci.bars())`.
pub fn[A, B, C] and_then(
  second : Remodel[B, C],
  first : Remodel[A, B],
) -> Remodel[A, C] {
  @m.and_then(second, first)
}

///|
/// All items.
pub fn[Data] any() -> Remodel[One[Data, Any], One[Data, Any]] {
  @m.any()
}

///|
/// Only dots.
pub fn[Data] dots() -> Remodel[One[Data, Any], One[Data, Dot]] {
  @m.dots()
}

///|
/// Only bars.
pub fn[Data] bars() -> Remodel[One[Data, Any], One[Data, Bar]] {
  @m.bars()
}

///|
/// Only items with a y value.
pub fn[Data, X] real() -> Remodel[One[Data, X], One[Data, X]] {
  @m.real()
}

///|
/// Only items of properties with one of the names.
pub fn[Data, X] named(
  names : Array[String],
) -> Remodel[One[Data, X], One[Data, X]] {
  @m.named(names)
}

///|
/// Group items in the same bin.
pub fn[Data, X] bins() -> Remodel[One[Data, X], Many[One[Data, X]]] {
  @m.bins()
}

///|
/// Group items in the same stack.
pub fn[Data, X] stacks() -> Remodel[One[Data, X], Many[One[Data, X]]] {
  @m.stacks()
}

///|
/// Group items with the same x value.
pub fn[Data, X] same_x() -> Remodel[One[Data, X], Many[One[Data, X]]] {
  @m.same_x()
}
