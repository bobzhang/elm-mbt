///|
test "format: every token" {
  // 2024-02-29T08:04:05.007Z, a Thursday
  let t = @time.Posix::from_millis(1709193845007L)
  let one = (token : @time.Token) => @time.format([token], t)
  assert_eq(one(MonthNumber), "2")
  assert_eq(one(MonthNameAbbreviated), "Feb")
  assert_eq(one(DayOfMonthNumber), "29")
  assert_eq(one(DayOfWeekNameFull), "Thursday")
  assert_eq(one(YearNumber), "2024")
  assert_eq(one(YearNumberLastTwo), "24")
  assert_eq(one(HourMilitaryFixed), "08")
  assert_eq(one(MinuteFixed), "04")
  assert_eq(one(SecondFixed), "05")
  assert_eq(one(MillisecondFixed), "007")
  assert_eq(one(Text("at")), "at")
  assert_eq(@time.format([], t), "")
}

///|
test "format: elm-charts formats" {
  let t = @time.Posix::from_millis(1709193845007L)
  assert_eq(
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
      t,
    ),
    "2/29/24 08:04",
  )
  assert_eq(
    @time.format(
      [
        HourMilitaryFixed,
        Text(":"),
        MinuteFixed,
        Text(":"),
        SecondFixed,
        Text(":"),
        MillisecondFixed,
      ],
      t,
    ),
    "08:04:05:007",
  )
  // Same instant in UTC-05:00.
  assert_eq(
    @time.format(
      [
        DayOfWeekNameFull,
        Text(" "),
        MonthNameAbbreviated,
        Text(" "),
        DayOfMonthNumber,
      ],
      t,
      zone=@time.custom_zone(-300),
    ),
    "Thursday Feb 29",
  )
  assert_eq(
    @time.format([HourMilitaryFixed], t, zone=@time.custom_zone(-300)),
    "03",
  )
}

///|
test "format: names and padding edge cases" {
  let names = []
  for m in 1..<=12 {
    let t = @time.Parts::new(2023, @time.Month::from_int(m), 1).to_posix()
    names.push(@time.format([MonthNameAbbreviated], t))
  }
  debug_inspect(
    names,
    content=(
      #|[
      #|  "Jan",
      #|  "Feb",
      #|  "Mar",
      #|  "Apr",
      #|  "May",
      #|  "Jun",
      #|  "Jul",
      #|  "Aug",
      #|  "Sep",
      #|  "Oct",
      #|  "Nov",
      #|  "Dec",
      #|]
    ),
  )
  let days = []
  for d in 1..<=7 {
    // 2024-01-01 is a Monday
    let t = @time.Parts::new(2024, Jan, d).to_posix()
    days.push(@time.format([DayOfWeekNameFull], t))
  }
  debug_inspect(
    days,
    content=(
      #|[
      #|  "Monday",
      #|  "Tuesday",
      #|  "Wednesday",
      #|  "Thursday",
      #|  "Friday",
      #|  "Saturday",
      #|  "Sunday",
      #|]
    ),
  )
  let t = @time.Parts::new(2005, Dec, 31, hour=23, minute=59, second=59).to_posix()
  assert_eq(
    @time.format(
      [
        YearNumberLastTwo,
        Text(" "),
        MonthNumber,
        Text(" "),
        HourMilitaryFixed,
        MinuteFixed,
        SecondFixed,
        MillisecondFixed,
      ],
      t,
    ),
    "05 12 235959000",
  )
  // Year 5: `String.right 2 "5"` is "5".
  let y5 = @time.Parts::new(5, Mar, 1).to_posix()
  assert_eq(@time.format([YearNumber, Text("|"), YearNumberLastTwo], y5), "5|5")
}
