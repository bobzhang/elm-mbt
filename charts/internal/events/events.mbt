// Port of elm-charts `Internal.Events`.

///|
using @coord {type Plane, type Point}

///|
using @i {type One, type Any}

///|
/// A chart event: the name of the DOM event and how to decode it.
pub(all) struct Event[Data, Msg] {
  name : String
  decoder : Decoder[Data, Msg]
}

///|
/// Decodes a chart event. It gets all the items of the chart, two planes
/// and the searched point in cartesian coordinates. The first plane is the
/// plane as calculated from configuration and data; the second is the plane
/// with the height and width actually measured in the browser.
pub(all) struct Decoder[Data, Msg] {
  run : (Array[One[Data, Any]], Plane, Plane, Point) -> Msg
}

///|
pub fn[Data, Msg] get_custom(
  func : (Array[One[Data, Any]], Plane, Plane, Point) -> Msg,
) -> Decoder[Data, Msg] {
  { run: func, }
}

///|
pub fn[Data] get_coords() -> Decoder[Data, Point] {
  { run: (_, _, _, searched) => searched, }
}

///|
pub fn[Data] get_offset() -> Decoder[Data, Point] {
  {
    run: (_, _, plane, searched) => {
      x: searched.x - (plane.x.min + @coord.range(plane.x) / 2),
      y: searched.y - (plane.y.min + @coord.range(plane.y) / 2),
    },
  }
}

///|
pub fn[Data] get_svg_coords() -> Decoder[Data, Point] {
  { run: (_, _, plane, searched) => @isvg.from_cartesian(plane, searched), }
}

///|
pub fn[Data, R] get_nearest(
  grouping : @m.Remodel[One[Data, Any], @i.Rendered[R]],
) -> Decoder[Data, Array[@i.Rendered[R]]] {
  {
    run: (items, old_plane, plane, searched) => {
      @isvg.get_nearest(
        grouping.to_position,
        @m.apply(grouping, items),
        old_plane,
        plane,
        searched,
      )
    },
  }
}

///|
pub fn[Data, R] get_nearest_and_nearby(
  radius : Double,
  grouping : @m.Remodel[One[Data, Any], @i.Rendered[R]],
) -> Decoder[Data, (Array[@i.Rendered[R]], Array[@i.Rendered[R]])] {
  {
    run: (items, old_plane, plane, searched) => {
      @isvg.get_nearest_and_nearby(
        radius,
        grouping.to_position,
        @m.apply(grouping, items),
        old_plane,
        plane,
        searched,
      )
    },
  }
}

///|
pub fn[Data, R] get_nearest_within(
  radius : Double,
  grouping : @m.Remodel[One[Data, Any], @i.Rendered[R]],
) -> Decoder[Data, Array[@i.Rendered[R]]] {
  {
    run: (items, old_plane, plane, searched) => {
      @isvg.get_nearest_within(
        radius,
        grouping.to_position,
        @m.apply(grouping, items),
        old_plane,
        plane,
        searched,
      )
    },
  }
}

///|
pub fn[Data, R] get_nearest_x(
  grouping : @m.Remodel[One[Data, Any], @i.Rendered[R]],
) -> Decoder[Data, Array[@i.Rendered[R]]] {
  {
    run: (items, old_plane, plane, searched) => {
      @isvg.get_nearest_x(
        grouping.to_position,
        @m.apply(grouping, items),
        old_plane,
        plane,
        searched,
      )
    },
  }
}

///|
pub fn[Data, R] get_nearest_within_x(
  radius : Double,
  grouping : @m.Remodel[One[Data, Any], @i.Rendered[R]],
) -> Decoder[Data, Array[@i.Rendered[R]]] {
  {
    run: (items, old_plane, plane, searched) => {
      @isvg.get_nearest_within_x(
        radius,
        grouping.to_position,
        @m.apply(grouping, items),
        old_plane,
        plane,
        searched,
      )
    },
  }
}

///|
pub fn[Data, R] get_all_within(
  radius : Double,
  grouping : @m.Remodel[One[Data, Any], @i.Rendered[R]],
) -> Decoder[Data, Array[@i.Rendered[R]]] {
  {
    run: (items, old_plane, plane, searched) => {
      @isvg.get_all_within(
        radius,
        grouping.to_position,
        @m.apply(grouping, items),
        old_plane,
        plane,
        searched,
      )
    },
  }
}

///|
pub fn[Data, A, Msg] map(
  f : (A) -> Msg,
  a : Decoder[Data, A],
) -> Decoder[Data, Msg] {
  { run: (ps, s, p1, p2) => f((a.run)(ps, s, p1, p2)), }
}

///|
pub fn[Data, A, B, Msg] map2(
  f : (A, B) -> Msg,
  a : Decoder[Data, A],
  b : Decoder[Data, B],
) -> Decoder[Data, Msg] {
  { run: (ps, s, p1, p2) => f((a.run)(ps, s, p1, p2), (b.run)(ps, s, p1, p2)), }
}

///|
pub fn[Data, A, B, C, Msg] map3(
  f : (A, B, C) -> Msg,
  a : Decoder[Data, A],
  b : Decoder[Data, B],
  c : Decoder[Data, C],
) -> Decoder[Data, Msg] {
  {
    run: (ps, s, p1, p2) => {
      f((a.run)(ps, s, p1, p2), (b.run)(ps, s, p1, p2), (c.run)(ps, s, p1, p2))
    },
  }
}

///|
pub fn[Data, A, B, C, D, Msg] map4(
  f : (A, B, C, D) -> Msg,
  a : Decoder[Data, A],
  b : Decoder[Data, B],
  c : Decoder[Data, C],
  d : Decoder[Data, D],
) -> Decoder[Data, Msg] {
  {
    run: (ps, s, p1, p2) => {
      f(
        (a.run)(ps, s, p1, p2),
        (b.run)(ps, s, p1, p2),
        (c.run)(ps, s, p1, p2),
        (d.run)(ps, s, p1, p2),
      )
    },
  }
}
