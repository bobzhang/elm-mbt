// Port of the upstream `tests/TestTimes.elm` (which tests internals).

///|
fn p(
  year : Int32,
  month : @time.Month,
  day : Int32,
  hour~ : Int32 = 0,
  minute~ : Int32 = 0,
  second~ : Int32 = 0,
  millisecond~ : Int32 = 0,
) -> @time.Posix {
  @time.Parts::new(year, month, day, hour~, minute~, second~, millisecond~).to_posix()
}

///|
fn tick(
  timestamp : @time.Posix,
  is_first : Bool,
  unit : TimeUnit,
  multiple : Int32,
  change : TimeUnit?,
) -> Time {
  { timestamp, zone: @time.utc, is_first, unit, multiple, change, }
}

///|
test "values: 12 hours with 24 ticks" {
  let initial : Array[Int64] = [
    1632992400000, 1632990600000, 1632988800000, 1632987000000, 1632985200000, 1632983400000,
    1632981600000, 1632979800000, 1632978000000, 1632976200000, 1632974400000, 1632972600000,
    1632970800000, 1632969000000, 1632967200000, 1632965400000, 1632963600000, 1632961800000,
    1632960000000, 1632958200000, 1632956400000, 1632954600000, 1632952800000, 1632951000000,
    1632949200000,
  ]
  let mut min = initial[0]
  let mut max = initial[0]
  for x in initial {
    if x < min {
      min = x
    }
    if x > max {
      max = x
    }
  }
  let result = time_values(
    @time.utc,
    25,
    @time.Posix::from_millis(min),
    @time.Posix::from_millis(max),
  )
  let expected = initial.copy()
  expected.sort()
  assert_eq(result.map(t => t.timestamp.to_millis()), expected)
}

///|
test "values: a year with six ticks" {
  assert_eq(time_values(@time.utc, 6, p(2020, Jan, 1), p(2021, Jan, 1)), [
    tick(p(2020, Jan, 1), true, Month, 3, Some(Year)),
    tick(p(2020, Apr, 1), false, Month, 3, None),
    tick(p(2020, Jul, 1), false, Month, 3, None),
    tick(p(2020, Oct, 1), false, Month, 3, None),
    tick(p(2021, Jan, 1), false, Month, 3, Some(Year)),
  ])
}

///|
test "values: a offset year with six ticks" {
  assert_eq(time_values(@time.utc, 6, p(2019, Nov, 1), p(2021, Jan, 1)), [
    tick(p(2020, Jan, 1), true, Month, 3, Some(Year)),
    tick(p(2020, Apr, 1), false, Month, 3, None),
    tick(p(2020, Jul, 1), false, Month, 3, None),
    tick(p(2020, Oct, 1), false, Month, 3, None),
    tick(p(2021, Jan, 1), false, Month, 3, Some(Year)),
  ])
}

///|
test "values: a more offset year with six ticks" {
  assert_eq(time_values(@time.utc, 6, p(2019, Oct, 1), p(2021, Jan, 1)), [
    tick(p(2019, Oct, 1), true, Month, 3, None),
    tick(p(2020, Jan, 1), false, Month, 3, Some(Year)),
    tick(p(2020, Apr, 1), false, Month, 3, None),
    tick(p(2020, Jul, 1), false, Month, 3, None),
    tick(p(2020, Oct, 1), false, Month, 3, None),
    tick(p(2021, Jan, 1), false, Month, 3, Some(Year)),
  ])
}

///|
test "values: a week with seven ticks" {
  let expected = []
  for d in 3..<=12 {
    expected.push(tick(p(2020, Jan, d), d == 3, Day, 1, None))
  }
  assert_eq(
    time_values(@time.utc, 10, p(2020, Jan, 3), p(2020, Jan, 12)),
    expected,
  )
}

///|
test "values: offset two days with 24 ticks" {
  assert_eq(
    time_values(@time.utc, 8, p(2020, Jan, 2, hour=13), p(2020, Jan, 4, hour=4)),
    [
      tick(p(2020, Jan, 2, hour=18), true, Hour, 6, None),
      tick(p(2020, Jan, 3), false, Hour, 6, Some(Day)),
      tick(p(2020, Jan, 3, hour=6), false, Hour, 6, None),
      tick(p(2020, Jan, 3, hour=12), false, Hour, 6, None),
      tick(p(2020, Jan, 3, hour=18), false, Hour, 6, None),
      tick(p(2020, Jan, 4), false, Hour, 6, Some(Day)),
    ],
  )
}

///|
fn check_best_unit(
  amount : Int32,
  a : @time.Posix,
  b : @time.Posix,
  expected : (TimeUnit, Int32),
) -> Unit raise {
  let (unit, mult) = to_best_unit(@time.utc, amount, a, b)
  assert_eq((unit, mult), expected)
  assert_true(
    get_num_of_ticks(@time.utc, unit, mult, a, b) <= amount.to_int64(),
  )
}

///|
test "best unit" {
  check_best_unit(3, p(2020, Jan, 4), p(2020, Apr, 1), (Month, 1))
  check_best_unit(3, p(2020, Jan, 4), p(2020, Jan, 10), (Day, 3))
  check_best_unit(7, p(2020, Jan, 4), p(2020, Jan, 10), (Day, 1))
  check_best_unit(18, p(2020, Jan, 4), p(2024, Jan, 10), (Month, 3))
  check_best_unit(5, p(2020, Jan, 4), p(2024, Jan, 10), (Year, 1))
  check_best_unit(105, p(2020, Jan, 4), p(2024, Jan, 10), (Day, 14))
  check_best_unit(210, p(2020, Jan, 4), p(2124, Jan, 10), (Month, 6))
  check_best_unit(2, p(2020, Jan, 4), p(2224, Jan, 10), (Year, 100))
  check_best_unit(2, p(2020, Jan, 4), p(4224, Jan, 10), (Year, 1000))
  check_best_unit(210, p(2020, Feb, 1), p(2020, Feb, 1, hour=16), (Minute, 5))
  check_best_unit(
    4,
    p(2020, Jan, 1, minute=15),
    p(2020, Jan, 1, hour=2),
    (Minute, 30),
  )
  check_best_unit(
    10,
    p(2020, Jan, 1, minute=15),
    p(2020, Jan, 1, hour=2),
    (Minute, 15),
  )
  check_best_unit(
    22,
    p(2020, Jan, 1, minute=15),
    p(2020, Jan, 1, hour=2),
    (Minute, 5),
  )
  check_best_unit(
    4,
    p(2020, Jan, 1, minute=4),
    p(2020, Jan, 1, minute=49),
    (Minute, 10),
  )
  check_best_unit(
    7,
    p(2020, Jan, 1, minute=4),
    p(2020, Jan, 1, minute=49),
    (Minute, 10),
  )
  check_best_unit(
    10,
    p(2020, Jan, 1, minute=4),
    p(2020, Jan, 1, minute=49),
    (Minute, 5),
  )
  check_best_unit(
    4,
    p(2020, Jan, 1, second=4),
    p(2020, Jan, 1, second=49),
    (Second, 10),
  )
  check_best_unit(
    4,
    p(2020, Jan, 1, millisecond=256),
    p(2020, Jan, 1, millisecond=940),
    (Millisecond, 200),
  )
}

///|
test "number of ticks" {
  let n = (unit, mult, a, b) => get_num_of_ticks(@time.utc, unit, mult, a, b)
  assert_eq(n(Month, 1, p(2020, Jan, 4), p(2020, Apr, 1)), 3L)
  assert_eq(n(Month, 1, p(2020, Jan, 4), p(2021, Apr, 1)), 15L)
  assert_eq(n(Day, 1, p(2020, Jan, 4), p(2020, Jan, 9)), 6L)
  assert_eq(n(Day, 1, p(2020, Jan, 4), p(2020, Jan, 10)), 7L)
  assert_eq(
    n(
      Millisecond,
      1,
      p(2020, Jan, 1, millisecond=1),
      p(2020, Jan, 1, millisecond=3),
    ),
    3L,
  )
  let same = p(2020, Jan, 1, hour=1, minute=1, second=1, millisecond=1)
  assert_eq(n(Millisecond, 1, same, same), 1L)
  // Counts that do not fit in 32 bits (Elm's Int is a double).
  assert_eq(n(Millisecond, 1, p(2000, Jan, 1), p(2020, Jan, 1)), 631152000001L)
}

///|
fn diff_of(a : @time.Posix, b : @time.Posix) -> Array[Int32] {
  let d = get_diff(@time.utc, a, b)
  [
    unit_from_diff(Year, d),
    unit_from_diff(Month, d),
    unit_from_diff(Day, d),
    unit_from_diff(Hour, d),
    unit_from_diff(Minute, d),
    unit_from_diff(Second, d),
    unit_from_diff(Millisecond, d),
  ]
}

///|
test "difference between two dates" {
  assert_eq(diff_of(p(2020, Jan, 4), p(2020, Apr, 1)), [0, 2, 27, 0, 0, 0, 0])
  assert_eq(diff_of(p(2020, Jan, 1), p(2021, Jan, 1)), [1, 0, 0, 0, 0, 0, 0])
  assert_eq(diff_of(p(2020, Jan, 1), p(2020, Mar, 1)), [0, 2, 0, 0, 0, 0, 0])
  assert_eq(diff_of(p(2020, Jan, 1, hour=16), p(2020, Jan, 3, hour=14)), [
    0, 0, 1, 22, 0, 0, 0,
  ])
  assert_eq(
    diff_of(
      p(2020, Jan, 1, hour=16, minute=45),
      p(2020, Jan, 3, hour=14, minute=30),
    ),
    [0, 0, 1, 21, 45, 0, 0],
  )
  assert_eq(
    diff_of(
      p(2020, Jan, 1, hour=16, minute=45, second=45),
      p(2020, Jan, 3, hour=14, minute=30, second=30),
    ),
    [0, 0, 1, 21, 44, 45, 0],
  )
  assert_eq(diff_of(p(2020, Feb, 1), p(2021, Jan, 3)), [0, 11, 2, 0, 0, 0, 0])
  assert_eq(diff_of(p(2020, Feb, 2), p(2022, Jan, 1)), [1, 10, 30, 0, 0, 0, 0])
  assert_eq(
    diff_of(
      p(2020, Feb, 1, hour=16, minute=45, second=45, millisecond=500),
      p(2021, Jan, 3, hour=14, minute=30, second=30, millisecond=200),
    ),
    [0, 11, 1, 21, 44, 44, 700],
  )
  // The order of the arguments does not matter.
  assert_eq(diff_of(p(2021, Jan, 1), p(2020, Jan, 1)), [1, 0, 0, 0, 0, 0, 0])
}

///|
fn check_ceiling(
  unit : TimeUnit,
  mult : Int32,
  stamp : @time.Posix,
  expected : @time.Posix,
) -> Unit raise {
  assert_eq(
    ceiling_unit(@time.utc, unit, mult, stamp).to_parts(),
    expected.to_parts(),
  )
}

///|
test "ceiling: years" {
  check_ceiling(Year, 100, p(2020, Jan, 4), p(2100, Jan, 1))
  check_ceiling(Year, 10, p(2020, Jan, 4), p(2030, Jan, 1))
  check_ceiling(Year, 25, p(2020, Jan, 5), p(2025, Jan, 1))
  check_ceiling(Year, 200, p(2020, Jan, 1), p(2200, Jan, 1))
  check_ceiling(Year, 1000, p(2020, Dec, 1), p(3000, Jan, 1))
  check_ceiling(Year, 10, p(2020, Jan, 1), p(2020, Jan, 1))
}

///|
test "ceiling: months" {
  check_ceiling(Month, 2, p(2020, Jan, 4), p(2020, Mar, 1))
  check_ceiling(Month, 3, p(2020, May, 1), p(2020, Jul, 1))
  check_ceiling(Month, 6, p(2020, May, 1), p(2020, Jul, 1))
  check_ceiling(Month, 6, p(2020, Jan, 1), p(2020, Jan, 1))
  check_ceiling(Month, 3, p(2020, Dec, 1), p(2021, Jan, 1))
}

///|
test "ceiling: days" {
  check_ceiling(Day, 2, p(2020, Jan, 4, hour=2), p(2020, Jan, 5))
  check_ceiling(Day, 7, p(2020, Dec, 31, hour=2), p(2021, Jan, 4))
  check_ceiling(Day, 2, p(2020, Jan, 4), p(2020, Jan, 4))
  check_ceiling(Day, 2, p(2020, Dec, 31, hour=2), p(2021, Jan, 1))
}

///|
test "ceiling: hours" {
  check_ceiling(Hour, 2, p(2020, Jan, 4, hour=3), p(2020, Jan, 4, hour=4))
  check_ceiling(Hour, 3, p(2020, Jan, 4, hour=4), p(2020, Jan, 4, hour=6))
  check_ceiling(Hour, 12, p(2020, Jan, 4, hour=3), p(2020, Jan, 4, hour=12))
  check_ceiling(Hour, 6, p(2020, Jan, 4), p(2020, Jan, 4))
  check_ceiling(Hour, 6, p(2020, Dec, 31, hour=23), p(2021, Jan, 1))
}

///|
test "ceiling: minutes" {
  check_ceiling(
    Minute,
    2,
    p(2020, Jan, 4, hour=3, minute=1),
    p(2020, Jan, 4, hour=3, minute=2),
  )
  check_ceiling(
    Minute,
    15,
    p(2020, Jan, 4, hour=3, minute=2),
    p(2020, Jan, 4, hour=3, minute=15),
  )
  check_ceiling(Minute, 15, p(2020, Jan, 4, hour=3), p(2020, Jan, 4, hour=3))
  check_ceiling(
    Minute,
    15,
    p(2020, Dec, 31, hour=23, minute=59),
    p(2021, Jan, 1),
  )
}

///|
test "ceiling: seconds" {
  check_ceiling(
    Second,
    2,
    p(2020, Jan, 4, hour=3, second=1),
    p(2020, Jan, 4, hour=3, second=2),
  )
  check_ceiling(
    Second,
    15,
    p(2020, Jan, 4, hour=3, second=2),
    p(2020, Jan, 4, hour=3, second=15),
  )
  check_ceiling(Second, 15, p(2020, Jan, 4, hour=3), p(2020, Jan, 4, hour=3))
  check_ceiling(
    Second,
    15,
    p(2020, Dec, 31, hour=23, minute=59, second=58),
    p(2021, Jan, 1),
  )
}

///|
test "ceiling: milliseconds" {
  check_ceiling(
    Millisecond,
    200,
    p(2020, Jan, 4, hour=3, millisecond=1),
    p(2020, Jan, 4, hour=3, millisecond=200),
  )
  check_ceiling(
    Millisecond,
    200,
    p(2020, Dec, 31, hour=23, minute=59, second=59, millisecond=987),
    p(2021, Jan, 1),
  )
  check_ceiling(
    Millisecond,
    300,
    p(2020, Jan, 4, hour=3),
    p(2020, Jan, 4, hour=3),
  )
}

///|
test "correct_float and get_precision" {
  assert_eq(get_precision(0.1), 1)
  assert_eq(get_precision(2.5), 1)
  assert_eq(get_precision(100), 0)
  assert_eq(get_precision(1.5e-7), 7)
  assert_eq(get_precision(1.0e21), 21)
  assert_eq(get_precision(0.000001), 6)
  assert_eq(correct_float(1, 0.1 + 0.2), 0.3)
  assert_eq(correct_float(2, 1.005), 1.01) // decimal-string rounding
  assert_eq(correct_float(0, 2.5), 3)
  assert_eq(correct_float(0, -2.5), -2) // halves go towards +infinity
  assert_eq(correct_float(0, -2.51), -3)
  assert_eq(correct_float(2, -0.001), 0)
  assert_eq(correct_float(3, 123.4), 123.4)
  assert_eq(correct_float(1, 0.04), 0)
  assert_eq(correct_float(1, 0.05), 0.1)
  assert_eq(correct_float(5, 1.0e-7), 0)
  assert_eq(correct_float(0, 999.5), 1000)
  assert_eq(correct_float(2, @double.not_a_number), 0)
  assert_eq(correct_float(2, @double.infinity), @double.infinity)
  assert_eq(to_magnitude(1000), 100) // ln 1000 / ln 10 = 2.9999999999999996
  assert_eq(to_magnitude(999), 100)
  assert_eq(to_magnitude(0.05), 0.01)
  assert_eq(to_magnitude(0), 0)
}
