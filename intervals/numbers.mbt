// Port of the number half of `terezka/intervals` (`Intervals`).
//
// "Nice" numbers are intervals that begin with 10, 5, 3, 2, 1 (adjusted to
// magnitude). The arithmetic mirrors the Elm code, which runs on JavaScript
// doubles, including its quirks (e.g. the magnitude is computed with
// `ln x / ln 10`, so `ln 1000 / ln 10 = 2.9999999999999996`).

///|
/// How many values to aim for.
#derive(Eq, Debug)
pub(all) enum Amount {
  /// Get closer to this many values (via `exactly`).
  Exactly(Int32)
  /// Get around this many values, prioritising "nice" numbers (via
  /// `around`).
  Around(Int32)
}

///|
/// Get around `n` values, although "nice" numbers take priority.
pub fn around(n : Int32) -> Amount {
  Around(n)
}

///|
/// Get *closer* to `n` values than `around` does, although not exactly,
/// since you still want decently "nice" numbers.
pub fn exactly(n : Int32) -> Amount {
  Exactly(n)
}

///|
/// The lower and upper bound of your numbers (or timestamps, in
/// milliseconds).
#derive(Eq, Debug)
pub(all) struct Range {
  min : Double
  max : Double
}

///|
/// Produce a list of "nice" integers within `range`.
///
/// ```mbt check
/// test {
///   debug_inspect(
///     @intervals.ints(@intervals.around(10), { min: 0, max: 100, }),
///     content=(
///       #|[0, 10, 20, 30, 40, 50, 60, 70, 80, 90, 100]
///     ),
///   )
/// }
/// ```
pub fn ints(amount : Amount, range : Range) -> Array[Int32] {
  let floats = match amount {
    Exactly(n) => values(false, true, n, range)
    Around(n) => values(false, false, n, range)
  }
  floats.map(x => elm_round(x).to_int())
}

///|
/// Produce a list of "nice" floats within `range`.
///
/// ```mbt check
/// test {
///   debug_inspect(
///     @intervals.floats(@intervals.around(5), { min: 0, max: 1, }),
///     content=(
///       #|[0, 0.2, 0.4, 0.6, 0.8, 1]
///     ),
///   )
/// }
/// ```
pub fn floats(amount : Amount, range : Range) -> Array[Double] {
  match amount {
    Exactly(n) => values(true, true, n, range)
    Around(n) => values(true, false, n, range)
  }
}

///|
/// Make evenly spaced floats.
///
/// Arguments:
/// 1. A number which must be in your resulting numbers (commonly 0).
/// 2. The interval between your numbers.
/// 3. The range which your numbers must be between.
///
/// Returns `[]` when `interval` is not a finite positive number (Elm would
/// loop forever).
///
/// ```mbt check
/// test {
///   debug_inspect(
///     @intervals.custom(45, 10, { min: 25, max: 100, }),
///     content=(
///       #|[25, 35, 45, 55, 65, 75, 85, 95]
///     ),
///   )
///   debug_inspect(
///     @intervals.custom(30, 20, { min: 25, max: 100, }),
///     content=(
///       #|[30, 50, 70, 90]
///     ),
///   )
/// }
/// ```
pub fn custom(
  intersection : Double,
  interval : Double,
  range : Range,
) -> Array[Double] {
  if !(interval > 0.0) || interval.is_inf() {
    return []
  }
  let offset = (value : Double) => interval * (value / interval).floor()
  let beginning = intersection - offset(intersection - range.min)
  positions(range, beginning, interval)
}

// ---------------------------------------------------------------------------
// Internal

///|
/// Elm's `round` (JavaScript `Math.round`): halves round towards +infinity.
fn elm_round(x : Double) -> Double {
  let f = x.floor()
  if x - f >= 0.5 {
    f + 1.0
  } else {
    f
  }
}

///|
fn values(
  allow_decimals : Bool,
  exact : Bool,
  amount_rough : Int32,
  range : Range,
) -> Array[Double] {
  // NB: like the Elm code, this divides by `amount_rough` itself, not by a
  // zero-safe version of it.
  let interval_rough = (range.max - range.min) / amount_rough.to_double()
  let interval = get_interval(interval_rough, allow_decimals, exact)
  let interval_safe = if interval == 0.0 { 1.0 } else { interval }
  let beginning = get_beginning(range.min, interval_safe)
  positions(range, beginning, interval_safe)
}

///|
fn get_beginning(min : Double, interval : Double) -> Double {
  let multiple = min / interval
  if multiple == elm_round(multiple) {
    min
  } else {
    ceiling_to(interval, min)
  }
}

///|
/// `beginning + m * interval` for m = 0, 1, 2, ... while not above
/// `range.max`, each corrected to the interval's precision.
///
/// Inputs on which the Elm code never terminates (an upper bound that is NaN
/// or +infinity, a non-positive interval, a non-finite start) give `[]`.
fn positions(
  range : Range,
  beginning : Double,
  interval : Double,
) -> Array[Double] {
  let acc = []
  if range.max.is_nan() ||
    range.max.is_pos_inf() ||
    !(interval > 0.0) ||
    beginning.is_nan() ||
    beginning.is_inf() {
    return acc
  }
  let precision = get_precision(interval)
  for m = 0.0; ; m = m + 1.0 {
    let next = correct_float(precision, beginning + m * interval)
    if next > range.max {
      break
    }
    acc.push(next)
  }
  acc
}

///|
fn get_interval(
  interval_raw : Double,
  allow_decimals : Bool,
  has_tick_amount : Bool,
) -> Double {
  let magnitude = to_magnitude(interval_raw)
  let normalized = interval_raw / magnitude
  let multiples = get_multiples(magnitude, allow_decimals, has_tick_amount)
  let multiple = if has_tick_amount {
    find_multiple_exact(multiples, magnitude, interval_raw)
  } else {
    find_multiple(multiples, normalized)
  }
  let precision = get_precision(magnitude) + get_precision(multiple)
  correct_float(precision, multiple * magnitude)
}

///|
fn find_multiple(multiples : Array[Double], normalized : Double) -> Double {
  let n = multiples.length()
  for i in 0..<n {
    let m1 = multiples[i]
    if i + 1 < n {
      if normalized <= (m1 + multiples[i + 1]) / 2.0 {
        return m1
      }
    } else if normalized <= m1 {
      return m1
    }
  }
  1.0
}

///|
fn find_multiple_exact(
  multiples : Array[Double],
  magnitude : Double,
  interval_raw : Double,
) -> Double {
  for m1 in multiples {
    if m1 * magnitude >= interval_raw {
      return m1
    }
  }
  1.0
}

///|
fn get_multiples(
  magnitude : Double,
  allow_decimals : Bool,
  has_tick_amount : Bool,
) -> Array[Double] {
  let defaults : Array[Double] = if has_tick_amount {
    [1, 1.2, 1.5, 2, 2.5, 3, 4, 5, 6, 8, 10]
  } else {
    [1, 2, 2.5, 5, 10]
  }
  if allow_decimals {
    defaults
  } else if magnitude == 1.0 {
    defaults.filter(n => elm_round(n) == n)
  } else if magnitude <= 0.1 {
    [1.0 / magnitude]
  } else {
    defaults
  }
}

///|
fn ceiling_to(prec : Double, number : Double) -> Double {
  prec * (number / prec).ceil()
}

///|
/// `10 ^ floor (logBase e num / logBase e 10)`.
fn to_magnitude(num : Double) -> Double {
  pow10((@math.ln(num) / @math.ln(10.0)).floor())
}

///|
/// `10 ^ k` for an integral `k`, correctly rounded (what `Math.pow` gives
/// in current JavaScript engines).
fn pow10(k : Double) -> Double {
  if k.is_nan() {
    k
  } else if k > 400.0 {
    @double.infinity
  } else if k < -400.0 {
    0.0
  } else {
    @string.parse_double("1e" + k.to_int().to_string()) catch {
      _ => @math.pow(10.0, k)
    }
  }
}

///|
/// `getPrecision`: the number of decimals in Elm's `String.fromFloat`
/// rendering of `number`, or the absolute exponent when that rendering uses
/// exponent notation (`1.5e-7` gives 7).
fn get_precision(number : Double) -> Int32 {
  // MoonBit renders doubles exactly like JavaScript's `Number#toString`.
  let s = number.to_string()
  match s.find("e") {
    Some(i) => {
      let exponent = s.clamped_view(start=i + 1)
      let exponent = if exponent.has_prefix("+") {
        exponent.clamped_view(start=1)
      } else {
        exponent
      }
      let n = @string.parse_int(exponent) catch { _ => 0 }
      n.abs()
    }
    None =>
      match s.find(".") {
        Some(i) => s.length() - i - 1
        None => 0
      }
  }
}

///|
/// `correctFloat prec = Round.round prec >> String.toFloat >> withDefault 0`.
///
/// `myrho/elm-round` rounds the *shortest decimal rendering* of the float
/// (not its exact binary value) to `prec` decimals, halves going towards
/// +infinity, and the result is parsed back into a double. NaN gives 0.
fn correct_float(prec : Int32, x : Double) -> Double {
  if x.is_nan() {
    return 0.0
  }
  if x.is_inf() || x == 0.0 {
    return x + 0.0
  }
  let negative = x < 0.0
  let (digits, point) = shortest_digits(x.abs())
  let keep = point + prec
  let len = digits.length()
  if keep >= len {
    return x
  }
  if keep < 0 {
    return 0.0
  }
  let first = digits[keep]
  let rest_nonzero = keep + 1 < len
  let increase = if negative {
    first > 5 || (first == 5 && rest_nonzero)
  } else {
    first >= 5
  }
  let mut n = 0L
  for i in 0..<keep {
    n = n * 10L + digits[i].to_int64()
  }
  if increase {
    n = n + 1L
  }
  if n == 0L {
    return 0.0
  }
  let v = @string.parse_double(n.to_string() + "e-" + prec.to_string()) catch {
    _ => n.to_double() / pow10(prec.to_double())
  }
  if negative {
    -v
  } else {
    v
  }
}

///|
/// The shortest round-trip decimal digits of a positive finite double, with
/// no leading or trailing zeros, and the position of the decimal point:
/// `x = 0.d1 d2 ... dn * 10^point`.
fn shortest_digits(x : Double) -> (Array[Int32], Int32) {
  let s = x.to_string()
  let digits : Array[Int32] = []
  let mut int_len = -1
  let mut exponent = 0
  let mut i = 0
  while i < s.length() {
    let c = s[i]
    if c == '.' {
      int_len = digits.length()
    } else if c == 'e' || c == 'E' {
      let rest = s.clamped_view(start=i + 1)
      let rest = if rest.has_prefix("+") {
        rest.clamped_view(start=1)
      } else {
        rest
      }
      exponent = @string.parse_int(rest) catch { _ => 0 }
      break
    } else if c >= '0' && c <= '9' {
      digits.push(c.to_int() - '0'.to_int())
    }
    i = i + 1
  }
  if int_len < 0 {
    int_len = digits.length()
  }
  let mut point = int_len + exponent
  let mut start = 0
  while start < digits.length() && digits[start] == 0 {
    start = start + 1
    point = point - 1
  }
  let mut end = digits.length()
  while end > start && digits[end - 1] == 0 {
    end = end - 1
  }
  (digits[start:end].to_owned(), point)
}
