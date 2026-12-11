// Port of elm-charts `Internal.Helpers`.

///|
/// An attribute edits a configuration (Elm's `c -> c`).
pub type Attribute[C] = (C) -> C

///|
/// A type without values, standing in for Elm's `Never`: views that can't
/// produce messages are `Node[Never]` and are embedded with `never_node`.
pub enum Never {}

///|
/// Elm's `never`.
pub fn[A] never(n : Never) -> A {
  match n {

  }
}

///|
/// Apply attributes to a default configuration, left to right.
pub fn[C] apply(attrs : Array[Attribute[C]], default : C) -> C {
  let mut acc = default
  for attr in attrs {
    acc = attr(acc)
  }
  acc
}

///|
/// The attribute that changes nothing.
pub fn[C] no_change(c : C) -> C {
  c
}

///|
/// Map each element together with its index and neighbours.
pub fn[A, B] with_surround(
  all : Array[A],
  func : (Int32, A?, A, A?) -> B,
) -> Array[B] {
  let n = all.length()
  Array::makei(n, i => {
    let prev = if i > 0 { Some(all[i - 1]) } else { None }
    let next = if i + 1 < n { Some(all[i + 1]) } else { None }
    func(i, prev, all[i], next)
  })
}

///|
/// Gather elements into groups of elements that are "equal" to the first
/// element of the group, keeping the order of first appearance.
pub fn[A] gather_with(
  same : (A, A) -> Bool,
  list : Array[A],
) -> Array[(A, Array[A])] {
  let result : Array[(A, Array[A])] = []
  let mut scattered = list
  while scattered.length() > 0 {
    let first = scattered[0]
    let gathering = []
    let remaining = []
    for i in 1..<scattered.length() {
      let x = scattered[i]
      if same(first, x) {
        gathering.push(x)
      } else {
        remaining.push(x)
      }
    }
    result.push((first, gathering))
    scattered = remaining
  }
  result
}

///|
/// Elm's `String.fromFloat`.
pub fn float_to_string(x : Double) -> String {
  x.to_string()
}

///|
/// Elm's `clamp low high x`.
pub fn clamp(low : Double, high : Double, x : Double) -> Double {
  if x < low {
    low
  } else if x > high {
    high
  } else {
    x
  }
}

// DEFAULTS

///|
/// The default color of the series with the given index.
pub fn to_default_color(index : Int32) -> String {
  to_default(
    pink,
    [purple, pink, blue, green, red, yellow, turquoise, orange, moss, brown],
    index,
  )
}

///|
pub fn[A] to_default(default : A, items : Array[A], index : Int32) -> A {
  let n = items.length()
  if n == 0 {
    return default
  }
  // Elm's `remainderBy` keeps the sign of the dividend.
  let i = index % n
  if i < 0 {
    default
  } else {
    items[i]
  }
}

// COLORS

///|
pub let pink : String = "#ea60df"

///|
pub let purple : String = "#7b4dff"

///|
pub let blue : String = "#12A5ED"

///|
pub let moss : String = "#92b42c"

///|
pub let green : String = "#71c614"

///|
pub let orange : String = "#FF8400"

///|
pub let turquoise : String = "#22d2ba"

///|
pub let red : String = "#F5325B"

///|
pub let dark_yellow : String = "#eabd39"

///|
pub let dark_blue : String = "#7345f6"

///|
pub let coral : String = "#ea7369"

///|
pub let magenta : String = "#db4cb2"

///|
pub let brown : String = "#871c1c"

///|
pub let mint : String = "#6df0d2"

///|
pub let yellow : String = "#FFCA00"

///|
pub let gray : String = "#EFF2FA"

///|
pub let dark_gray : String = "rgb(200 200 200)"

///|
pub let label_gray : String = "#808BAB"

///|
/// Elm's `min` on floats.
pub fn fmin(a : Double, b : Double) -> Double {
  if a < b {
    a
  } else {
    b
  }
}

///|
/// Elm's `max` on floats.
pub fn fmax(a : Double, b : Double) -> Double {
  if a > b {
    a
  } else {
    b
  }
}
