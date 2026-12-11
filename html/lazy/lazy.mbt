// Port of `elm/html`'s `Html.Lazy` module.
//
// The `lazy` functions bundle a view function with its arguments instead of
// calling it right away. When diffing, if the arguments are the same as in
// the previous render, the view function is skipped and the old subtree is
// reused.
//
// Difference from Elm: Elm compares arguments by *reference*. MoonBit has no
// cheap reference equality for arbitrary values, so here a lazy node is keyed
// by the `Hash` of its arguments (every argument must implement `Hash`).
// Equal hashes must imply equal output, and changing only the view function
// does not invalidate the cache. `lazy` is a reserved word in MoonBit, so
// Elm's `lazy` is `lazy1`.

///|
using @html {type Html}

///|
/// A performance optimization that delays building virtual DOM nodes.
/// `lazy1(view, model)` calls `view(model)` only when the node is rendered,
/// and skips it entirely when `model` hashes to the same value as in the
/// previous render.
pub fn[A : Hash, Msg] lazy1(view : (A) -> Html[Msg], a : A) -> Html[Msg] {
  @virtual_dom.lazy1(view, a)
}

///|
/// Same as [lazy1] but checks on two arguments.
pub fn[A : Hash, B : Hash, Msg] lazy2(
  view : (A, B) -> Html[Msg],
  a : A,
  b : B,
) -> Html[Msg] {
  @virtual_dom.lazy2(view, a, b)
}

///|
/// Same as [lazy1] but checks on three arguments.
pub fn[A : Hash, B : Hash, C : Hash, Msg] lazy3(
  view : (A, B, C) -> Html[Msg],
  a : A,
  b : B,
  c : C,
) -> Html[Msg] {
  @virtual_dom.lazy3(view, a, b, c)
}

///|
/// Same as [lazy1] but checks on four arguments.
pub fn[A : Hash, B : Hash, C : Hash, D : Hash, Msg] lazy4(
  view : (A, B, C, D) -> Html[Msg],
  a : A,
  b : B,
  c : C,
  d : D,
) -> Html[Msg] {
  @virtual_dom.lazy4(view, a, b, c, d)
}

///|
/// Same as [lazy1] but checks on five arguments.
pub fn[A : Hash, B : Hash, C : Hash, D : Hash, E : Hash, Msg] lazy5(
  view : (A, B, C, D, E) -> Html[Msg],
  a : A,
  b : B,
  c : C,
  d : D,
  e : E,
) -> Html[Msg] {
  @virtual_dom.lazy5(view, a, b, c, d, e)
}

///|
/// Same as [lazy1] but checks on six arguments.
pub fn[A : Hash, B : Hash, C : Hash, D : Hash, E : Hash, F : Hash, Msg] lazy6(
  view : (A, B, C, D, E, F) -> Html[Msg],
  a : A,
  b : B,
  c : C,
  d : D,
  e : E,
  f : F,
) -> Html[Msg] {
  @virtual_dom.lazy6(view, a, b, c, d, e, f)
}

///|
/// Same as [lazy1] but checks on seven arguments.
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
  view : (A, B, C, D, E, F, G) -> Html[Msg],
  a : A,
  b : B,
  c : C,
  d : D,
  e : E,
  f : F,
  g : G,
) -> Html[Msg] {
  @virtual_dom.lazy7(view, a, b, c, d, e, f, g)
}

///|
/// Same as [lazy1] but checks on eight arguments.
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
  view : (A, B, C, D, E, F, G, H) -> Html[Msg],
  a : A,
  b : B,
  c : C,
  d : D,
  e : E,
  f : F,
  g : G,
  i : H,
) -> Html[Msg] {
  @virtual_dom.lazy8(view, a, b, c, d, e, f, g, i)
}
