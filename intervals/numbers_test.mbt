// Upstream tests (tests/Tests.elm) and doc examples of `Intervals`.

///|
test "ints: upstream examples" {
  assert_eq(@intervals.ints(@intervals.around(10), { min: 0, max: 100, }), [
    0, 10, 20, 30, 40, 50, 60, 70, 80, 90, 100,
  ])
  assert_eq(@intervals.ints(@intervals.around(15), { min: 0, max: 100, }), [
    0, 5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 55, 60, 65, 70, 75, 80, 85, 90, 95,
    100,
  ])
  assert_eq(@intervals.ints(@intervals.around(3), { min: 0, max: 10, }), [
    0, 2, 4, 6, 8, 10,
  ])
  assert_eq(@intervals.ints(@intervals.around(2), { min: 0, max: 10, }), [
    0, 5, 10,
  ])
  assert_eq(@intervals.ints(@intervals.around(6), { min: 0, max: 2000, }), [
    0, 250, 500, 750, 1000, 1250, 1500, 1750, 2000,
  ])
}

///|
test "ints: around 3 over 0..100" {
  assert_eq(@intervals.ints(@intervals.around(3), { min: 0, max: 100, }), [
    0, 25, 50, 75, 100,
  ])
}

///|
test "floats: upstream examples" {
  assert_eq(@intervals.floats(@intervals.around(5), { min: 0, max: 1, }), [
    0, 0.2, 0.4, 0.6, 0.8, 1,
  ])
  assert_eq(@intervals.floats(@intervals.around(5), { min: 0, max: 10, }), [
    0, 2, 4, 6, 8, 10,
  ])
  assert_eq(@intervals.floats(@intervals.around(5), { min: -5, max: 10, }), [
    -5, -2.5, 0, 2.5, 5, 7.5, 10,
  ])
  assert_eq(@intervals.floats(@intervals.around(30), { min: -5, max: 5, }), [
    -5, -4.75, -4.5, -4.25, -4, -3.75, -3.5, -3.25, -3, -2.75, -2.5, -2.25, -2, -1.75,
    -1.5, -1.25, -1, -0.75, -0.5, -0.25, 0, 0.25, 0.5, 0.75, 1, 1.25, 1.5, 1.75,
    2, 2.25, 2.5, 2.75, 3, 3.25, 3.5, 3.75, 4, 4.25, 4.5, 4.75, 5,
  ])
}

///|
test "custom: doc examples" {
  assert_eq(@intervals.custom(45, 10, { min: 25, max: 100, }), [
    25, 35, 45, 55, 65, 75, 85, 95,
  ])
  assert_eq(@intervals.custom(30, 20, { min: 25, max: 100, }), [30, 50, 70, 90])
}

///|
test "custom: decimals are corrected" {
  assert_eq(@intervals.custom(0, 0.1, { min: 0, max: 0.5, }), [
    0, 0.1, 0.2, 0.3, 0.4, 0.5,
  ])
  assert_eq(@intervals.custom(0, 0.1, { min: -0.35, max: 0, }), [
    -0.3, -0.2, -0.1, 0,
  ])
}

///|
test "custom: degenerate intervals give no values" {
  assert_eq(@intervals.custom(0, 0, { min: 0, max: 10, }), [])
  assert_eq(@intervals.custom(0, -1, { min: 0, max: 10, }), [])
  assert_eq(@intervals.custom(0, @double.not_a_number, { min: 0, max: 10, }), [])
}

///|
test "exactly: tick amounts" {
  debug_inspect(
    @intervals.ints(@intervals.exactly(3), { min: 0, max: 100, }),
    content=(
      #|[0, 40, 80]
    ),
  )
  debug_inspect(
    @intervals.ints(@intervals.exactly(7), { min: 0, max: 100, }),
    content=(
      #|[0, 15, 30, 45, 60, 75, 90]
    ),
  )
  debug_inspect(
    @intervals.floats(@intervals.exactly(7), { min: 0, max: 1, }),
    content=(
      #|[0, 0.15, 0.3, 0.45, 0.6, 0.75, 0.9]
    ),
  )
  debug_inspect(
    @intervals.floats(@intervals.exactly(4), { min: -0.33, max: 0.75, }),
    content=(
      #|[-0.3, 0, 0.3, 0.6]
    ),
  )
}

///|
test "floats: small and large magnitudes" {
  debug_inspect(
    @intervals.floats(@intervals.around(5), { min: 0, max: 0.001, }),
    content=(
      #|[0, 0.0002, 0.0004, 0.0006, 0.0008, 0.001]
    ),
  )
  debug_inspect(
    @intervals.floats(@intervals.around(4), { min: 0.0000001, max: 0.0000005, }),
    content=(
      #|[1e-7, 2e-7, 3e-7, 4e-7, 5e-7]
    ),
  )
  debug_inspect(
    @intervals.floats(@intervals.around(5), { min: 0, max: 1000, }),
    content=(
      #|[0, 200, 400, 600, 800, 1000]
    ),
  )
  debug_inspect(
    @intervals.floats(@intervals.around(4), { min: 1.0e6, max: 5.0e6, }),
    content=(
      #|[1000000, 2000000, 3000000, 4000000, 5000000]
    ),
  )
  debug_inspect(
    @intervals.floats(@intervals.around(5), { min: 0.13, max: 0.87, }),
    content=(
      #|[0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8]
    ),
  )
}

///|
test "ints: small ranges" {
  // magnitude 0.1 < 1: only whole numbers.
  debug_inspect(
    @intervals.ints(@intervals.around(10), { min: 0, max: 1, }),
    content=(
      #|[0, 1]
    ),
  )
  debug_inspect(
    @intervals.ints(@intervals.around(5), { min: 0, max: 3, }),
    content=(
      #|[0, 1, 2, 3]
    ),
  )
  debug_inspect(
    @intervals.ints(@intervals.around(5), { min: -7, max: 13, }),
    content=(
      #|[-5, 0, 5, 10]
    ),
  )
  // ln 1000 / ln 10 < 3, so the magnitude of 1000 is 100.
  debug_inspect(
    @intervals.ints(@intervals.around(1), { min: 0, max: 1000, }),
    content=(
      #|[0, 1000]
    ),
  )
}

///|
test "degenerate amounts and ranges" {
  // Like Elm: dividing by a zero amount gives an infinite interval, and the
  // first position (min + 0 * inf = NaN) is corrected to 0.
  debug_inspect(
    @intervals.ints(@intervals.around(0), { min: 0, max: 100, }),
    content=(
      #|[0]
    ),
  )
  debug_inspect(
    @intervals.ints(@intervals.around(5), { min: 10, max: 10, }),
    content=(
      #|[10]
    ),
  )
  debug_inspect(
    @intervals.ints(@intervals.around(5), { min: 10, max: 0, }),
    content=(
      #|[]
    ),
  )
  debug_inspect(
    @intervals.floats(@intervals.around(5), { min: 0, max: @double.infinity, }),
    content=(
      #|[]
    ),
  )
}
