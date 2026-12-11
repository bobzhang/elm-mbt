// Port of the time half of `terezka/intervals` (`Intervals.Time`).
//
// Zones are fixed UTC offsets (see `@time.Zone`): daylight saving time and
// other offset changes are not supported.

///|
/// The unit of a time tick (Elm's `Intervals.Unit`; `Unit` is a reserved
/// type name in MoonBit). You can format your tick label differently
/// based on its unit.
#derive(Eq, Compare, Hash, Debug)
pub(all) enum TimeUnit {
  Millisecond
  Second
  Minute
  Hour
  Day
  Month
  Year
}

///|
/// A timestamp with extra info helpful for formatting:
///
/// - `timestamp` is the position where the tick goes on the axis.
/// - `is_first` is whether this is the first tick or not.
/// - `unit` and `multiple` give the interval at which all the ticks are
///   spaced (e.g. `Hour` and `2` for every two hours).
/// - `change` is `Some(unit)` when the tick is changing to a larger unit than
///   used in the interval. E.g. if the interval is 2 hours, then this will be
///   `Some(Day)` when the day changes. Useful if you want a different
///   formatting for those ticks!
#derive(Eq, Debug)
pub(all) struct Time {
  timestamp : @time.Posix
  zone : @time.Zone
  is_first : Bool
  unit : TimeUnit
  multiple : Int32
  change : TimeUnit?
}

///|
/// Produce a list of "nice" times.
///
/// Arguments:
/// 1. The time zone which the chart is being shown in.
/// 2. The maximum amount of times you'd like to have produced.
/// 3. The beginning and ending timestamps, in milliseconds since the epoch
///    (as floats for chart convenience; they are rounded to whole
///    milliseconds).
///
/// ```mbt check
/// test {
///   // 2020-01-01T00:00:00Z .. 2021-01-01T00:00:00Z
///   let ticks = @intervals.times(@time.utc, 6, {
///     min: 1577836800000,
///     max: 1609459200000,
///   })
///   debug_inspect(
///     ticks.map(t => {
///       @time.format([MonthNameAbbreviated, Text(" "), YearNumber], t.timestamp)
///     }),
///     content=(
///       #|["Jan 2020", "Apr 2020", "Jul 2020", "Oct 2020", "Jan 2021"]
///     ),
///   )
/// }
/// ```
pub fn times(zone : @time.Zone, amount : Int32, range : Range) -> Array[Time] {
  let from_ms = (ts : Double) => {
    @time.Posix::from_millis(elm_round(ts).to_int64())
  }
  time_values(zone, amount, from_ms(range.min), from_ms(range.max))
}

// ---------------------------------------------------------------------------
// Internal

///|
fn time_values(
  zone : @time.Zone,
  max_amount : Int32,
  min : @time.Posix,
  max : @time.Posix,
) -> Array[Time] {
  let (unit, mult) = to_best_unit(zone, max_amount, min, max)
  let amount = get_num_of_ticks(zone, unit, mult, min, max)
  let initial = ceiling_unit(zone, unit, mult, min)
  let interval = to_interval(unit)
  let ticks = []
  for x in 0..<amount.to_int() {
    let prev = initial.add(interval, (x - 1) * mult, zone~)
    let curr = initial.add(interval, x * mult, zone~)
    let change = get_change(zone, prev, curr)
    ticks.push({
      timestamp: curr,
      zone,
      is_first: x == 0,
      unit,
      multiple: mult,
      change: if unit_to_int(change) > unit_to_int(unit) {
        Some(change)
      } else {
        None
      },
    })
  }
  ticks
}

///|
/// The smallest unit, and within it the smallest nice multiple, that gives
/// at most `amount` ticks.
fn to_best_unit(
  zone : @time.Zone,
  amount : Int32,
  min : @time.Posix,
  max : @time.Posix,
) -> (TimeUnit, Int32) {
  let mut unit = Millisecond
  while true {
    for n in nice_multiples(unit) {
      if get_num_of_ticks(zone, unit, n, min, max) <= amount.to_int64() {
        return (unit, n)
      }
    }
    match larger_unit(unit) {
      Some(larger) => unit = larger
      None => break
    }
  }
  (Year, 100000000)
}

///|
/// Floored integer division.
fn floor_div(a : Int64, b : Int64) -> Int64 {
  let q = a / b
  if a % b != 0L && (a < 0L) != (b < 0L) {
    q - 1L
  } else {
    q
  }
}

///|
/// The number of ticks of `mult` units between `a` (rounded up to a tick)
/// and `b`. Computed in `Int64`: for small units over long ranges the count
/// does not fit in 32 bits (Elm's `Int` is a JavaScript double).
fn get_num_of_ticks(
  zone : @time.Zone,
  unit : TimeUnit,
  mult : Int32,
  a : @time.Posix,
  b : @time.Posix,
) -> Int64 {
  let ceiled = ceiling_unit(zone, unit, mult, a)
  let mult64 = mult.to_int64()
  let time_diff = (ms : Int64) => {
    if ceiled.to_millis() > b.to_millis() {
      -1L
    } else {
      floor_div(floor_div(b.to_millis() - ceiled.to_millis(), ms), mult64)
    }
  }
  let diff = (property : (Diff) -> Int32) => {
    if ceiled.to_millis() > b.to_millis() {
      -1L
    } else {
      floor_div(property(get_diff(zone, ceiled, b)).to_int64(), mult64)
    }
  }
  match unit {
    Millisecond => time_diff(1L) + 1L
    Second => time_diff(1000L) + 1L
    Minute => time_diff(60000L) + 1L
    Hour => time_diff(3600000L) + 1L
    Day => time_diff(86400000L) + 1L
    Month =>
      diff(d => unit_from_diff(Month, d) + unit_from_diff(Year, d) * 12) + 1L
    Year => diff(d => unit_from_diff(Year, d)) + 1L
  }
}

///|
/// The largest calendar part that differs between `a` and `b`.
fn get_change(zone : @time.Zone, a : @time.Posix, b : @time.Posix) -> TimeUnit {
  let a_p = a.to_parts(zone~)
  let b_p = b.to_parts(zone~)
  if a_p.year != b_p.year {
    Year
  } else if a_p.month != b_p.month {
    Month
  } else if a_p.day != b_p.day {
    Day
  } else if a_p.hour != b_p.hour {
    Hour
  } else if a_p.minute != b_p.minute {
    Minute
  } else if a_p.second != b_p.second {
    Second
  } else {
    Millisecond
  }
}

///|
fn nice_multiples(unit : TimeUnit) -> Array[Int32] {
  match unit {
    Millisecond => [1, 2, 5, 10, 20, 25, 50, 100, 200, 500]
    Second => [1, 2, 5, 10, 15, 30]
    Minute => [1, 2, 5, 10, 15, 30]
    Hour => [1, 2, 3, 4, 6, 8, 12]
    Day => [1, 2, 3, 7, 14]
    Month => [1, 2, 3, 4, 6]
    Year =>
      [1, 2, 5, 10, 20, 25, 50, 100, 200, 500, 1000, 10000, 1000000, 10000000]
  }
}

///|
/// A calendar difference between two times.
priv struct Diff {
  year : Int32
  month : Int32
  day : Int32
  hour : Int32
  minute : Int32
  second : Int32
  millisecond : Int32
}

///|
fn get_diff(zone : @time.Zone, a : @time.Posix, b : @time.Posix) -> Diff {
  let (a_p, b_p) = if a.to_millis() < b.to_millis() {
    (a.to_parts(zone~), b.to_parts(zone~))
  } else {
    (b.to_parts(zone~), a.to_parts(zone~))
  }
  let d_ms_x = b_p.millisecond - a_p.millisecond
  let d_ms = if d_ms_x < 0 { 1000 + d_ms_x } else { d_ms_x }
  let d_second_x = b_p.second - a_p.second + (if d_ms_x < 0 { -1 } else { 0 })
  let d_second = if d_second_x < 0 { 60 + d_second_x } else { d_second_x }
  let d_minute_x = b_p.minute -
    a_p.minute +
    (if d_second_x < 0 { -1 } else { 0 })
  let d_minute = if d_minute_x < 0 { 60 + d_minute_x } else { d_minute_x }
  let d_hour_x = b_p.hour - a_p.hour + (if d_minute_x < 0 { -1 } else { 0 })
  let d_hour = if d_hour_x < 0 { 24 + d_hour_x } else { d_hour_x }
  let d_day_x = b_p.day - a_p.day + (if d_hour_x < 0 { -1 } else { 0 })
  let d_day = if d_day_x < 0 {
    @time.days_in_month(b_p.year, b_p.month) + d_day_x
  } else {
    d_day_x
  }
  let d_month_x = b_p.month.to_int() -
    a_p.month.to_int() +
    (if d_day_x < 0 { -1 } else { 0 })
  let d_month = if d_month_x < 0 { 12 + d_month_x } else { d_month_x }
  let d_year_x = b_p.year - a_p.year + (if d_month_x < 0 { -1 } else { 0 })
  // Sic: the Elm code adds the month number here; `d_year_x` is never
  // negative because the parts are ordered.
  let d_year = if d_year_x < 0 {
    b_p.month.to_int() + d_year_x
  } else {
    d_year_x
  }
  {
    year: d_year,
    month: d_month,
    day: d_day,
    hour: d_hour,
    minute: d_minute,
    second: d_second,
    millisecond: d_ms,
  }
}

///|
fn larger_unit(unit : TimeUnit) -> TimeUnit? {
  match unit {
    Millisecond => Some(Second)
    Second => Some(Minute)
    Minute => Some(Hour)
    Hour => Some(Day)
    Day => Some(Month)
    Month => Some(Year)
    Year => None
  }
}

///|
fn unit_to_int(unit : TimeUnit) -> Int32 {
  match unit {
    Millisecond => 0
    Second => 1
    Minute => 2
    Hour => 3
    Day => 4
    Month => 5
    Year => 6
  }
}

///|
fn to_interval(unit : TimeUnit) -> @time.Interval {
  match unit {
    Millisecond => @time.Interval::Millisecond
    Second => @time.Interval::Second
    Minute => @time.Interval::Minute
    Hour => @time.Interval::Hour
    Day => @time.Interval::Day
    Month => @time.Interval::Month
    Year => @time.Interval::Year
  }
}

// ---------------------------------------------------------------------------
// Rounding up to a tick (`ceilingUnit`)

///|
fn ceiling_unit(
  zone : @time.Zone,
  unit : TimeUnit,
  mult : Int32,
  stamp : @time.Posix,
) -> @time.Posix {
  match unit {
    Millisecond => {
      let parts = stamp.to_parts(zone~)
      let rem = parts.millisecond % mult
      if rem == 0 {
        parts.to_posix(zone~)
      } else {
        stamp.add(@time.Interval::Millisecond, mult - rem, zone~)
      }
    }
    Second =>
      ceiling_clock(zone, mult, stamp, @time.Interval::Second, p => p.second)
    Minute =>
      ceiling_clock(zone, mult, stamp, @time.Interval::Minute, p => p.minute)
    Hour => ceiling_clock(zone, mult, stamp, @time.Interval::Hour, p => p.hour)
    Day =>
      if mult == 7 {
        stamp.ceiling(@time.Interval::Week, zone~)
      } else {
        stamp.ceiling(@time.Interval::Day, zone~)
      }
    Month => {
      let parts = stamp.ceiling(@time.Interval::Month, zone~).to_parts(zone~)
      let month_int = parts.month.to_int()
      let rem = (month_int - 1) % mult
      let new_month = if rem == 0 { month_int } else { month_int - rem + mult }
      let parts = if new_month > 12 {
        {
          ..parts,
          year: parts.year + 1,
          month: @time.Month::from_int(new_month - 12),
        }
      } else {
        { ..parts, month: @time.Month::from_int(new_month), }
      }
      parts.to_posix(zone~)
    }
    Year => {
      let parts = stamp.ceiling(@time.Interval::Year, zone~).to_parts(zone~)
      let rem = parts.year % mult
      let new_year = if rem == 0 { parts.year } else { parts.year - rem + mult }
      { ..parts, year: new_year, }.to_posix(zone~)
    }
  }
}

///|
/// `ceilingSecond`, `ceilingMinute` and `ceilingHour`.
fn ceiling_clock(
  zone : @time.Zone,
  mult : Int32,
  stamp : @time.Posix,
  interval : @time.Interval,
  part : (@time.Parts) -> Int32,
) -> @time.Posix {
  let parts = stamp.ceiling(interval, zone~).to_parts(zone~)
  let rem = part(parts) % mult
  let new = parts.to_posix(zone~)
  if rem == 0 {
    new
  } else {
    new.add(interval, mult - rem, zone~)
  }
}

///|
fn unit_from_diff(unit : TimeUnit, diff : Diff) -> Int32 {
  match unit {
    Millisecond => diff.millisecond
    Second => diff.second
    Minute => diff.minute
    Hour => diff.hour
    Day => diff.day
    Month => diff.month
    Year => diff.year
  }
}
