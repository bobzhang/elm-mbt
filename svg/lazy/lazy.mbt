// Port of elm/svg `Svg.Lazy`.
//
// Elm compares the arguments by reference. Here a lazy node is keyed by the
// `Hash` of its arguments (like rabbita's `@html.memo`): when the key is the
// same as in the previous render, the subtree is reused without calling the
// view function. `lazy` is a reserved word in MoonBit, hence `lazy1`.

///|
/// Delay building `view(a)` and skip rebuilding it when `a` hashes the same
/// as in the previous render.
pub fn[A : Hash, Msg] lazy1(
  view : (A) -> @svg.Svg[Msg],
  a : A,
) -> @svg.Svg[Msg] {
  @virtual_dom.lazy1(view, a)
}

///|
/// Same as [lazy1] but keyed on 2 arguments.
pub fn[A : Hash, B : Hash, Msg] lazy2(
  view : (A, B) -> @svg.Svg[Msg],
  a : A,
  b : B,
) -> @svg.Svg[Msg] {
  @virtual_dom.lazy2(view, a, b)
}

///|
/// Same as [lazy1] but keyed on 3 arguments.
pub fn[A : Hash, B : Hash, C : Hash, Msg] lazy3(
  view : (A, B, C) -> @svg.Svg[Msg],
  a : A,
  b : B,
  c : C,
) -> @svg.Svg[Msg] {
  @virtual_dom.lazy3(view, a, b, c)
}

///|
/// Same as [lazy1] but keyed on 4 arguments.
pub fn[A : Hash, B : Hash, C : Hash, D : Hash, Msg] lazy4(
  view : (A, B, C, D) -> @svg.Svg[Msg],
  a : A,
  b : B,
  c : C,
  d : D,
) -> @svg.Svg[Msg] {
  @virtual_dom.lazy4(view, a, b, c, d)
}

///|
/// Same as [lazy1] but keyed on 5 arguments.
pub fn[A : Hash, B : Hash, C : Hash, D : Hash, E : Hash, Msg] lazy5(
  view : (A, B, C, D, E) -> @svg.Svg[Msg],
  a : A,
  b : B,
  c : C,
  d : D,
  e : E,
) -> @svg.Svg[Msg] {
  @virtual_dom.lazy5(view, a, b, c, d, e)
}

///|
/// Same as [lazy1] but keyed on 6 arguments.
pub fn[A : Hash, B : Hash, C : Hash, D : Hash, E : Hash, F : Hash, Msg] lazy6(
  view : (A, B, C, D, E, F) -> @svg.Svg[Msg],
  a : A,
  b : B,
  c : C,
  d : D,
  e : E,
  f : F,
) -> @svg.Svg[Msg] {
  @virtual_dom.lazy6(view, a, b, c, d, e, f)
}

///|
/// Same as [lazy1] but keyed on 7 arguments.
pub fn[
  A : Hash,
  B : Hash,
  C : Hash,
  D : Hash,
  E : Hash,
  F : Hash,
  G : Hash,
  Msg,
] lazy7(
  view : (A, B, C, D, E, F, G) -> @svg.Svg[Msg],
  a : A,
  b : B,
  c : C,
  d : D,
  e : E,
  f : F,
  g : G,
) -> @svg.Svg[Msg] {
  @virtual_dom.lazy7(view, a, b, c, d, e, f, g)
}

///|
/// Same as [lazy1] but keyed on 8 arguments.
pub fn[
  A : Hash,
  B : Hash,
  C : Hash,
  D : Hash,
  E : Hash,
  F : Hash,
  G : Hash,
  H : Hash,
  Msg,
] lazy8(
  view : (A, B, C, D, E, F, G, H) -> @svg.Svg[Msg],
  a : A,
  b : B,
  c : C,
  d : D,
  e : E,
  f : F,
  g : G,
  h : H,
) -> @svg.Svg[Msg] {
  @virtual_dom.lazy8(view, a, b, c, d, e, f, g, h)
}
