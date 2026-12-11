// Small Elm-style decoder combinators for event objects.
//
// A decoder is a plain function `(Value) -> T?`, so anything accepted by
// `@svg/events.on` or `@html/events.on` composes with these:
//
//   @se.on("mousemove", @decode.map2(
//     @decode.field("offsetX", @decode.double),
//     @decode.field("offsetY", @decode.double),
//     (x, y) => Move(x, y),
//   ))

///|
/// Reads a `T` from an event or JSON value, or fails with `None`.
pub type Decoder[T] = (@virtual_dom.Value) -> T?

///|
pub fn string(v : @virtual_dom.Value) -> String? {
  v.as_string()
}

///|
pub fn double(v : @virtual_dom.Value) -> Double? {
  v.as_double()
}

///|
/// Accepts only whole numbers.
pub fn int(v : @virtual_dom.Value) -> Int32? {
  v.as_int()
}

///|
pub fn bool(v : @virtual_dom.Value) -> Bool? {
  v.as_bool()
}

///|
/// Always succeeds with `value`, ignoring the input.
pub fn[T] succeed(value : T) -> Decoder[T] {
  _ => Some(value)
}

///|
/// Always fails.
pub fn[T] fail() -> Decoder[T] {
  _ => None
}

///|
/// Decodes the field `name` of an object.
pub fn[T] field(name : String, decoder : Decoder[T]) -> Decoder[T] {
  v => {
    guard v.field(name) is Some(f) else { None }
    decoder(f)
  }
}

///|
/// Decodes a nested field, e.g. `at(["target", "value"], string)`.
pub fn[T] at(path : Array[String], decoder : Decoder[T]) -> Decoder[T] {
  v => {
    guard v.at(path) is Some(f) else { None }
    decoder(f)
  }
}

///|
/// Decodes the element at `i` of an array.
pub fn[T] index(i : Int32, decoder : Decoder[T]) -> Decoder[T] {
  v => {
    guard v.index(i) is Some(e) else { None }
    decoder(e)
  }
}

///|
/// Decodes every element of an array; fails if any element fails.
pub fn[T] array(decoder : Decoder[T]) -> Decoder[Array[T]] {
  v => {
    guard v.as_array() is Some(items) else { None }
    let out = []
    for item in items {
      guard decoder(item) is Some(x) else { return None }
      out.push(x)
    }
    Some(out)
  }
}

///|
/// `null` decodes to `Some(None)`; anything else goes through `decoder`.
pub fn[T] nullable(decoder : Decoder[T]) -> Decoder[T?] {
  v => if v.is_null() { Some(None) } else { decoder(v).map(x => Some(x)) }
}

///|
/// Never fails: a failed `decoder` gives `Some(None)`.
pub fn[T] maybe(decoder : Decoder[T]) -> Decoder[T?] {
  v => Some(decoder(v))
}

///|
/// The first decoder that succeeds wins.
pub fn[T] one_of(decoders : Array[Decoder[T]]) -> Decoder[T] {
  v => {
    for d in decoders {
      if d(v) is Some(x) {
        return Some(x)
      }
    }
    None
  }
}

///|
pub fn[A, B] map(decoder : Decoder[A], f : (A) -> B) -> Decoder[B] {
  v => decoder(v).map(f)
}

///|
pub fn[A, B, C] map2(
  a : Decoder[A],
  b : Decoder[B],
  f : (A, B) -> C,
) -> Decoder[C] {
  v => {
    guard a(v) is Some(x) && b(v) is Some(y) else { None }
    Some(f(x, y))
  }
}

///|
pub fn[A, B, C, D] map3(
  a : Decoder[A],
  b : Decoder[B],
  c : Decoder[C],
  f : (A, B, C) -> D,
) -> Decoder[D] {
  v => {
    guard a(v) is Some(x) && b(v) is Some(y) && c(v) is Some(z) else { None }
    Some(f(x, y, z))
  }
}

///|
/// Picks the next decoder from what was decoded so far, e.g. to branch on
/// a `type` field.
pub fn[A, B] and_then(
  decoder : Decoder[A],
  f : (A) -> Decoder[B],
) -> Decoder[B] {
  v => {
    guard decoder(v) is Some(x) else { None }
    f(x)(v)
  }
}

///|
/// Keeps only values satisfying `pred`, e.g. a specific key.
pub fn[T] filter(decoder : Decoder[T], pred : (T) -> Bool) -> Decoder[T] {
  v => {
    guard decoder(v) is Some(x) && pred(x) else { None }
    Some(x)
  }
}
