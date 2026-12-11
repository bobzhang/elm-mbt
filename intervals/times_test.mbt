///|
fn ms(
  year : Int32,
  month : @time.Month,
  day : Int32,
  hour~ : Int32 = 0,
  minute~ : Int32 = 0,
  second~ : Int32 = 0,
  millisecond~ : Int32 = 0,
  zone~ : @time.Zone = @time.utc,
) -> Double {
  @time.Parts::new(year, month, day, hour~, minute~, second~, millisecond~)
  .to_posix(zone~)
  .to_millis()
  .to_double()
}

///|
/// One line per tick: local time, unit x multiple, change, first marker.
fn render(ticks : Array[@intervals.Time]) -> String {
  let buf = StringBuilder()
  for t in ticks {
    buf.write_string(
      @time.format(
        [
          YearNumber,
          Text("-"),
          MonthNumber,
          Text("-"),
          DayOfMonthNumber,
          Text(" "),
          HourMilitaryFixed,
          Text(":"),
          MinuteFixed,
          Text(":"),
          SecondFixed,
          Text("."),
          MillisecondFixed,
        ],
        t.timestamp,
        zone=t.zone,
      ),
    )
    buf.write_string(
      " " + @debug.to_string(t.unit) + "x" + t.multiple.to_string(),
    )
    match t.change {
      Some(c) => buf.write_string(" change=" + @debug.to_string(c))
      None => ()
    }
    if t.is_first {
      buf.write_string(" first")
    }
    buf.write_string("\n")
  }
  buf.to_string()
}

///|
test "times: milliseconds" {
  let r : @intervals.Range = {
    min: ms(2020, Jan, 1, hour=23, minute=59, second=59, millisecond=130),
    max: ms(2020, Jan, 2, millisecond=420),
  }
  inspect(
    render(@intervals.times(@time.utc, 6, r)),
    content=(
      #|2020-1-1 23:59:59.500 Millisecondx500 first
      #|2020-1-2 00:00:00.000 Millisecondx500 change=Day
      #|
    ),
  )
}

///|
test "times: seconds" {
  let r : @intervals.Range = {
    min: ms(2020, Jan, 1, hour=10, minute=59, second=17),
    max: ms(2020, Jan, 1, hour=11, minute=1, second=2),
  }
  inspect(
    render(@intervals.times(@time.utc, 8, r)),
    content=(
      #|2020-1-1 10:59:30.000 Secondx15 first
      #|2020-1-1 10:59:45.000 Secondx15
      #|2020-1-1 11:00:00.000 Secondx15 change=Hour
      #|2020-1-1 11:00:15.000 Secondx15
      #|2020-1-1 11:00:30.000 Secondx15
      #|2020-1-1 11:00:45.000 Secondx15
      #|2020-1-1 11:01:00.000 Secondx15 change=Minute
      #|
    ),
  )
}

///|
test "times: minutes" {
  let r : @intervals.Range = {
    min: ms(2020, Jan, 1, hour=23, minute=7),
    max: ms(2020, Jan, 2, hour=0, minute=50),
  }
  inspect(
    render(@intervals.times(@time.utc, 5, r)),
    content=(
      #|2020-1-1 23:30:00.000 Minutex30 first
      #|2020-1-2 00:00:00.000 Minutex30 change=Day
      #|2020-1-2 00:30:00.000 Minutex30
      #|
    ),
  )
}

///|
test "times: hours" {
  let r : @intervals.Range = {
    min: ms(2021, Feb, 27, hour=13, minute=20),
    max: ms(2021, Mar, 1, hour=9),
  }
  inspect(
    render(@intervals.times(@time.utc, 10, r)),
    content=(
      #|2021-2-27 18:00:00.000 Hourx6 first
      #|2021-2-28 00:00:00.000 Hourx6 change=Day
      #|2021-2-28 06:00:00.000 Hourx6
      #|2021-2-28 12:00:00.000 Hourx6
      #|2021-2-28 18:00:00.000 Hourx6
      #|2021-3-1 00:00:00.000 Hourx6 change=Month
      #|2021-3-1 06:00:00.000 Hourx6
      #|
    ),
  )
}

///|
test "times: days and weeks" {
  let r : @intervals.Range = {
    min: ms(2024, Feb, 20, hour=5),
    max: ms(2024, Mar, 4),
  }
  inspect(
    render(@intervals.times(@time.utc, 10, r)),
    content=(
      #|2024-2-21 00:00:00.000 Dayx2 first
      #|2024-2-23 00:00:00.000 Dayx2
      #|2024-2-25 00:00:00.000 Dayx2
      #|2024-2-27 00:00:00.000 Dayx2
      #|2024-2-29 00:00:00.000 Dayx2
      #|2024-3-2 00:00:00.000 Dayx2 change=Month
      #|2024-3-4 00:00:00.000 Dayx2
      #|
    ),
  )
  let r : @intervals.Range = { min: ms(2024, Jan, 3), max: ms(2024, Mar, 20), }
  // Weekly ticks land on Mondays.
  inspect(
    render(@intervals.times(@time.utc, 12, r)),
    content=(
      #|2024-1-8 00:00:00.000 Dayx7 first
      #|2024-1-15 00:00:00.000 Dayx7
      #|2024-1-22 00:00:00.000 Dayx7
      #|2024-1-29 00:00:00.000 Dayx7
      #|2024-2-5 00:00:00.000 Dayx7 change=Month
      #|2024-2-12 00:00:00.000 Dayx7
      #|2024-2-19 00:00:00.000 Dayx7
      #|2024-2-26 00:00:00.000 Dayx7
      #|2024-3-4 00:00:00.000 Dayx7 change=Month
      #|2024-3-11 00:00:00.000 Dayx7
      #|2024-3-18 00:00:00.000 Dayx7
      #|
    ),
  )
}

///|
test "times: months" {
  let r : @intervals.Range = { min: ms(2023, Aug, 15), max: ms(2024, Jul, 2), }
  inspect(
    render(@intervals.times(@time.utc, 8, r)),
    content=(
      #|2023-9-1 00:00:00.000 Monthx2 first
      #|2023-11-1 00:00:00.000 Monthx2
      #|2024-1-1 00:00:00.000 Monthx2 change=Year
      #|2024-3-1 00:00:00.000 Monthx2
      #|2024-5-1 00:00:00.000 Monthx2
      #|2024-7-1 00:00:00.000 Monthx2
      #|
    ),
  )
}

///|
test "times: years" {
  let r : @intervals.Range = { min: ms(1987, Mar, 3), max: ms(2024, Jun, 1), }
  inspect(
    render(@intervals.times(@time.utc, 5, r)),
    content=(
      #|1990-1-1 00:00:00.000 Yearx10 first
      #|2000-1-1 00:00:00.000 Yearx10
      #|2010-1-1 00:00:00.000 Yearx10
      #|2020-1-1 00:00:00.000 Yearx10
      #|
    ),
  )
  let r : @intervals.Range = { min: ms(2001, Jan, 1), max: ms(2006, Jan, 1), }
  inspect(
    render(@intervals.times(@time.utc, 10, r)),
    content=(
      #|2001-1-1 00:00:00.000 Yearx1 first
      #|2002-1-1 00:00:00.000 Yearx1
      #|2003-1-1 00:00:00.000 Yearx1
      #|2004-1-1 00:00:00.000 Yearx1
      #|2005-1-1 00:00:00.000 Yearx1
      #|2006-1-1 00:00:00.000 Yearx1
      #|
    ),
  )
}

///|
test "times: in a fixed-offset zone" {
  let est = @time.custom_zone(-300)
  let r : @intervals.Range = {
    min: ms(2020, Jan, 1, hour=13, zone=est),
    max: ms(2020, Jan, 3, hour=4, zone=est),
  }
  let ticks = @intervals.times(est, 8, r)
  inspect(
    render(ticks),
    content=(
      #|2020-1-1 18:00:00.000 Hourx6 first
      #|2020-1-2 00:00:00.000 Hourx6 change=Day
      #|2020-1-2 06:00:00.000 Hourx6
      #|2020-1-2 12:00:00.000 Hourx6
      #|2020-1-2 18:00:00.000 Hourx6
      #|2020-1-3 00:00:00.000 Hourx6 change=Day
      #|
    ),
  )
  // Ticks are at local (UTC-05:00) midnight and 6-hour marks.
  assert_eq(ticks[1].timestamp.hour(), 5)
  assert_eq(ticks.all(t => t.zone == est), true)
}

///|
test "times: the doc example" {
  let ticks = @intervals.times(@time.utc, 6, {
    min: 1577836800000,
    max: 1609459200000,
  })
  assert_eq(ticks.length(), 5)
  assert_eq(ticks[0], {
    timestamp: @time.Posix::from_millis(1577836800000L),
    zone: @time.utc,
    is_first: true,
    unit: Month,
    multiple: 3,
    change: Some(Year),
  })
}

///|
test "times: degenerate inputs" {
  let r : @intervals.Range = { min: ms(2020, Jan, 1), max: ms(2021, Jan, 1), }
  assert_eq(@intervals.times(@time.utc, 0, r), [])
  assert_eq(@intervals.times(@time.utc, -1, r), [])
  let backwards : @intervals.Range = { min: r.max, max: r.min, }
  assert_eq(@intervals.times(@time.utc, 5, backwards), [])
  // A single instant gives a single millisecond tick.
  inspect(
    render(@intervals.times(@time.utc, 5, { min: r.min, max: r.min, })),
    content=(
      #|2020-1-1 00:00:00.000 Millisecondx1 change=Year first
      #|
    ),
  )
}
