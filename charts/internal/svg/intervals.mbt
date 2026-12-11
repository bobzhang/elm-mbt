// INTERVALS

///|
/// Generates nice values within an axis, e.g. for ticks and labels.
pub(all) struct Generator[A] {
  run : (Int32, Axis) -> Array[A]
}

///|
pub let floats : Generator[Double] = {
  run: (i, b) => {
    @intervals.floats(@intervals.around(i), { min: b.min, max: b.max, })
  },
}

///|
pub let ints : Generator[Int32] = {
  run: (i, b) => {
    @intervals.ints(@intervals.around(i), { min: b.min, max: b.max, })
  },
}

///|
pub fn times(zone : @time.Zone) -> Generator[@intervals.Time] {
  { run: (i, b) => @intervals.times(zone, i, { min: b.min, max: b.max, }), }
}

///|
/// Generate about `amount` values within the axis.
pub fn[A] generate(
  amount : Int32,
  generator : Generator[A],
  limits : Axis,
) -> Array[A] {
  (generator.run)(amount, limits)
}

// FORMATTING

///|
/// Format a time according to the unit it was generated with.
pub fn format_time(zone : @time.Zone, time : @intervals.Time) -> String {
  let unit = match time.change {
    Some(u) => u
    None => time.unit
  }
  let tokens : Array[@time.Token] = match unit {
    Millisecond =>
      [
        HourMilitaryFixed,
        Text(":"),
        MinuteFixed,
        Text(":"),
        SecondFixed,
        Text(":"),
        MillisecondFixed,
      ]
    Second =>
      [HourMilitaryFixed, Text(":"), MinuteFixed, Text(":"), SecondFixed]
    Minute | Hour => [HourMilitaryFixed, Text(":"), MinuteFixed]
    Day =>
      if time.multiple == 7 {
        [DayOfWeekNameFull]
      } else {
        [MonthNumber, Text("/"), DayOfMonthNumber]
      }
    Month => [MonthNameAbbreviated]
    Year => [YearNumber]
  }
  @time.format(tokens, time.timestamp, zone~)
}

///|
/// `month/day/year hour:minute`, e.g. for tooltips.
pub fn format_full_time(zone : @time.Zone, posix : @time.Posix) -> String {
  @time.format(
    [
      MonthNumber,
      Text("/"),
      DayOfMonthNumber,
      Text("/"),
      YearNumberLastTwo,
      Text(" "),
      HourMilitaryFixed,
      Text(":"),
      MinuteFixed,
    ],
    posix,
    zone~,
  )
}

///|
/// `month/day/year`.
pub fn format_full_date(zone : @time.Zone, posix : @time.Posix) -> String {
  @time.format(
    [MonthNumber, Text("/"), DayOfMonthNumber, Text("/"), YearNumberLastTwo],
    posix,
    zone~,
  )
}
