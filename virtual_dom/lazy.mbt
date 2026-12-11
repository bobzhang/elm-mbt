// Port of `VirtualDom.lazy`..`lazy8`.
//
// Elm compares the function and its arguments by reference. MoonBit has no
// cheap reference equality for arbitrary values, so -- like rabbita's
// `@html.memo` -- a lazy node is keyed by the `Hash` of its arguments: when a
// lazy node at the same position has the same key as in the previous render,
// its subtree is reused without calling the view function. Equal keys must
// therefore imply equal output; changing only the view function does not
// invalidate the cache.

///|
fn[Msg] lazy_node(key : Int32, render : () -> Node[Msg]) -> Node[Msg] {
  Lazy(key~, render~)
}

///|
/// Delay building a node until it is rendered, and skip rebuilding it when
/// `a` hashes to the same value as in the previous render.
pub fn[A : Hash, Msg] lazy1(view : (A) -> Node[Msg], a : A) -> Node[Msg] {
  let h = Hasher()
  h.combine(1)
  h.combine(a)
  lazy_node(h.finalize(), () => view(a))
}

///|
/// Same as [lazy1] but keyed on two arguments.
pub fn[A : Hash, B : Hash, Msg] lazy2(
  view : (A, B) -> Node[Msg],
  a : A,
  b : B,
) -> Node[Msg] {
  let h = Hasher()
  h.combine(2)
  h.combine(a)
  h.combine(b)
  lazy_node(h.finalize(), () => view(a, b))
}

///|
/// Same as [lazy1] but keyed on three arguments.
pub fn[A : Hash, B : Hash, C : Hash, Msg] lazy3(
  view : (A, B, C) -> Node[Msg],
  a : A,
  b : B,
  c : C,
) -> Node[Msg] {
  let h = Hasher()
  h.combine(3)
  h.combine(a)
  h.combine(b)
  h.combine(c)
  lazy_node(h.finalize(), () => view(a, b, c))
}

///|
/// Same as [lazy1] but keyed on four arguments.
pub fn[A : Hash, B : Hash, C : Hash, D : Hash, Msg] lazy4(
  view : (A, B, C, D) -> Node[Msg],
  a : A,
  b : B,
  c : C,
  d : D,
) -> Node[Msg] {
  let h = Hasher()
  h.combine(4)
  h.combine(a)
  h.combine(b)
  h.combine(c)
  h.combine(d)
  lazy_node(h.finalize(), () => view(a, b, c, d))
}

///|
/// Same as [lazy1] but keyed on five arguments.
pub fn[A : Hash, B : Hash, C : Hash, D : Hash, E : Hash, Msg] lazy5(
  view : (A, B, C, D, E) -> Node[Msg],
  a : A,
  b : B,
  c : C,
  d : D,
  e : E,
) -> Node[Msg] {
  let h = Hasher()
  h.combine(5)
  h.combine(a)
  h.combine(b)
  h.combine(c)
  h.combine(d)
  h.combine(e)
  lazy_node(h.finalize(), () => view(a, b, c, d, e))
}

///|
/// Same as [lazy1] but keyed on six arguments.
pub fn[A : Hash, B : Hash, C : Hash, D : Hash, E : Hash, F : Hash, Msg] lazy6(
  view : (A, B, C, D, E, F) -> Node[Msg],
  a : A,
  b : B,
  c : C,
  d : D,
  e : E,
  f : F,
) -> Node[Msg] {
  let h = Hasher()
  h.combine(6)
  h.combine(a)
  h.combine(b)
  h.combine(c)
  h.combine(d)
  h.combine(e)
  h.combine(f)
  lazy_node(h.finalize(), () => view(a, b, c, d, e, f))
}

///|
/// Same as [lazy1] but keyed on seven arguments.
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
  view : (A, B, C, D, E, F, G) -> Node[Msg],
  a : A,
  b : B,
  c : C,
  d : D,
  e : E,
  f : F,
  g : G,
) -> Node[Msg] {
  let h = Hasher()
  h.combine(7)
  h.combine(a)
  h.combine(b)
  h.combine(c)
  h.combine(d)
  h.combine(e)
  h.combine(f)
  h.combine(g)
  lazy_node(h.finalize(), () => view(a, b, c, d, e, f, g))
}

///|
/// Same as [lazy1] but keyed on eight arguments.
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
  view : (A, B, C, D, E, F, G, H) -> Node[Msg],
  a : A,
  b : B,
  c : C,
  d : D,
  e : E,
  f : F,
  g : G,
  i : H,
) -> Node[Msg] {
  let h = Hasher()
  h.combine(8)
  h.combine(a)
  h.combine(b)
  h.combine(c)
  h.combine(d)
  h.combine(e)
  h.combine(f)
  h.combine(g)
  h.combine(i)
  lazy_node(h.finalize(), () => view(a, b, c, d, e, f, g, i))
}
