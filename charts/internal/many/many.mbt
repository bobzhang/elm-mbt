// Port of elm-charts `Internal.Many`: groups of items.

///|
using @coord {type Position, type Point}

///|
using @i {type Rendered, type One, type Any}

///|
/// A group of items: the first one and the rest.
pub type Many[X] = Rendered[(X, Array[X])]

///|
pub fn[X] get_members(many : Many[X]) -> Array[X] {
  let (x, xs) = many.meta
  [x, ..xs]
}

///|
pub fn[X] get_member(many : Many[X]) -> X {
  many.meta.0
}

///|
pub fn[Data, X] generalize(many : Many[One[Data, X]]) -> Array[One[Data, Any]] {
  get_members(many).map(@i.generalize)
}

///|
pub fn[Data, X] get_datas(many : Many[One[Data, X]]) -> Array[Data] {
  get_members(many).map(@i.get_datum)
}

///|
pub fn[Data, X] get_data(many : Many[One[Data, X]]) -> Data {
  @i.get_datum(many.meta.0)
}

///|
pub fn[A, B, X] map_data(
  func : (A) -> B,
  many : Many[One[A, X]],
) -> Many[One[B, X]] {
  let (x, xs) = many.meta
  to_group(@i.map(func, x), xs.map(y => @i.map(func, y)))
}

// GROUPING

///|
/// A way to select and group items: `func` transforms the items and
/// `to_position` tells where a resulting item is (for searching).
pub(all) struct Remodel[A, B] {
  to_position : (B) -> Position
  func : (Array[A]) -> Array[B]
}

///|
pub fn[A, B] apply(remodel : Remodel[A, B], items : Array[A]) -> Array[B] {
  (remodel.func)(items)
}

///|
/// First apply `first`, then `second`.
pub fn[A, X, Y] and_then(
  second : Remodel[X, Y],
  first : Remodel[A, X],
) -> Remodel[A, Y] {
  {
    to_position: second.to_position,
    func: items => (second.func)((first.func)(items)),
  }
}

// BASIC GROUPING

///|
pub fn[Data] any() -> Remodel[One[Data, Any], One[Data, Any]] {
  { to_position: @i.get_top_level_position, func: items => items, }
}

///|
pub fn[Data] dots() -> Remodel[One[Data, Any], One[Data, @isvg.Dot]] {
  {
    to_position: item => {
      from_point(@coord.center(@i.get_top_level_position(item)))
    },
    func: items => items.filter_map(@i.is_dot),
  }
}

///|
pub fn[Data] bars() -> Remodel[One[Data, Any], One[Data, @isvg.Bar]] {
  {
    to_position: @i.get_top_level_position,
    func: items => items.filter_map(@i.is_bar),
  }
}

///|
pub fn[Data, X] real() -> Remodel[One[Data, X], One[Data, X]] {
  {
    to_position: @i.get_top_level_position,
    func: items => items.filter(@i.is_real),
  }
}

///|
pub fn[Data, X] named(
  names : Array[String],
) -> Remodel[One[Data, X], One[Data, X]] {
  {
    to_position: @i.get_top_level_position,
    func: items => items.filter(i => names.contains(@i.get_name(i))),
  }
}

// SAME X

///|
pub fn[Data, X] same_x() -> Remodel[One[Data, X], Many[One[Data, X]]] {
  {
    to_position: item => {
      let plane = @i.get_top_level_plane(item)
      { ..@i.get_top_level_position(item), y1: plane.y.min, y2: plane.y.max, }
    },
    func: items => {
      grouping_help(
        items,
        (a, b) => a.meta.x1 == b.meta.x1 && a.meta.x2 == b.meta.x2,
        g => g,
      )
    },
  }
}

// SAME STACK

///|
pub fn[Data, X] stacks() -> Remodel[One[Data, X], Many[One[Data, X]]] {
  {
    to_position: @i.get_position,
    func: items => {
      grouping_help(
        items,
        (a, b) => {
          a.meta.x1 == b.meta.x1 &&
          a.meta.x2 == b.meta.x2 &&
          a.meta.identification.stack_index == b.meta.identification.stack_index
        },
        g => g,
      )
    },
  }
}

// SAME BIN

///|
pub fn[Data, X] bins() -> Remodel[One[Data, X], Many[One[Data, X]]] {
  {
    to_position: @i.get_position,
    func: items => {
      grouping_help(
        items,
        (a, b) => {
          a.meta.x1 == b.meta.x1 &&
          a.meta.x2 == b.meta.x2 &&
          a.meta.identification.element_index ==
          b.meta.identification.element_index &&
          a.meta.identification.data_index == b.meta.identification.data_index
        },
        group => {
          let x = group.meta.0
          {
            ..group,
            limits: { ..group.limits, x1: @i.get_x1(x), x2: @i.get_x2(x), },
          }
        },
      )
    },
  }
}

// HELPERS

///|
fn[X] grouping_help(
  items : Array[Rendered[X]],
  equality : (Rendered[X], Rendered[X]) -> Bool,
  edits : (Many[Rendered[X]]) -> Many[Rendered[X]],
) -> Array[Many[Rendered[X]]] {
  @helpers.gather_with(equality, items).map(group => {
    let (first, rest) = group
    edits(to_group(first, rest))
  })
}

///|
/// Make a group out of items.
pub fn[X] to_group(
  first : Rendered[X],
  rest : Array[Rendered[X]],
) -> Many[Rendered[X]] {
  let all = [first, ..rest]
  let limits = @coord.fold_position(@i.get_top_level_limits, all)
  let position = @coord.fold_position(@i.get_top_level_position, all)
  let plane = @i.get_top_level_plane(first)
  {
    meta: (first, rest),
    limits,
    position,
    local_plane: plane,
    limits_top: limits,
    position_top: position,
    plane_top: plane,
    render: () => {
      @s.g(attrs=[@sa.class("elm-charts__group")], all.map(@i.render))
    },
    tooltip: () => {
      let rows = []
      for item in all {
        rows.append(@i.tooltip(item))
      }
      [@h.table(rows)]
    },
  }
}

///|
fn from_point(point : Point) -> Position {
  { x1: point.x, y1: point.y, x2: point.x, y2: point.y, }
}
