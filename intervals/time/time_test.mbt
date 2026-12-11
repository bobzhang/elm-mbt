///|
fn iso(t : @time.Posix, zone~ : @time.Zone = @time.utc) -> String {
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
    t,
    zone~,
  )
}

///|
test "epoch" {
  let t = @time.Posix::from_millis(0L)
  assert_eq(t.to_millis(), 0L)
  assert_eq(t.year(), 1970)
  assert_eq(t.month(), Jan)
  assert_eq(t.day(), 1)
  assert_eq(t.weekday(), Thu)
  assert_eq(t.hour(), 0)
  assert_eq(t.minute(), 0)
  assert_eq(t.second(), 0)
  assert_eq(t.millis(), 0)
}

///|
test "leap day 2024-02-29T12:34:56.789Z" {
  let t = @time.Posix::from_millis(1709210096789L)
  assert_eq(t.year(), 2024)
  assert_eq(t.month(), Feb)
  assert_eq(t.month().to_int(), 2)
  assert_eq(t.day(), 29)
  assert_eq(t.weekday(), Thu)
  assert_eq(t.hour(), 12)
  assert_eq(t.minute(), 34)
  assert_eq(t.second(), 56)
  assert_eq(t.millis(), 789)
  // +14:00 is already March 1st.
  let kiribati = @time.custom_zone(14 * 60)
  assert_eq(iso(t, zone=kiribati), "2024-3-1 02:34:56.789")
  assert_eq(t.weekday(zone=kiribati), Fri)
}

///|
test "last millisecond of 2000" {
  let t = @time.Posix::from_millis(978307199999L)
  assert_eq(iso(t), "2000-12-31 23:59:59.999")
  assert_eq(t.weekday(), Sun)
  let next = @time.Posix::from_millis(978307200000L)
  assert_eq(iso(next), "2001-1-1 00:00:00.000")
  assert_eq(next.weekday(), Mon)
}

///|
test "negative offsets" {
  let est = @time.custom_zone(-300)
  let t = @time.Posix::from_millis(0L)
  assert_eq(iso(t, zone=est), "1969-12-31 19:00:00.000")
  assert_eq(t.year(zone=est), 1969)
  assert_eq(t.month(zone=est), Dec)
  assert_eq(t.day(zone=est), 31)
  assert_eq(t.weekday(zone=est), Wed)
  assert_eq(t.hour(zone=est), 19)
  // Half-hour offsets: -03:30 (Newfoundland standard time).
  let nst = @time.custom_zone(-210)
  assert_eq(iso(t, zone=nst), "1969-12-31 20:30:00.000")
  // India +05:30
  let ist = @time.custom_zone(330)
  assert_eq(iso(t, zone=ist), "1970-1-1 05:30:00.000")
}

///|
test "negative timestamps" {
  let t = @time.Posix::from_millis(-1L)
  assert_eq(iso(t), "1969-12-31 23:59:59.999")
  assert_eq(t.weekday(), Wed)
  // 0001-01-01T00:00:00Z was a Monday.
  let t = @time.Posix::from_millis(-62135596800000L)
  assert_eq(iso(t), "1-1-1 00:00:00.000")
  assert_eq(t.weekday(), Mon)
  // 1900 is not a leap year: 1900-02-28 is followed by 1900-03-01.
  let feb28 = @time.Parts::new(1900, Feb, 28).to_posix()
  assert_eq(iso(feb28.add(Day, 1)), "1900-3-1 00:00:00.000")
}

///|
test "leap years" {
  assert_eq(@time.is_leap_year(2024), true)
  assert_eq(@time.is_leap_year(2023), false)
  assert_eq(@time.is_leap_year(1900), false)
  assert_eq(@time.is_leap_year(2000), true)
  assert_eq(@time.days_in_month(2024, Feb), 29)
  assert_eq(@time.days_in_month(2023, Feb), 28)
  assert_eq(@time.days_in_month(2000, Feb), 29)
  assert_eq(@time.days_in_month(1900, Feb), 28)
  assert_eq(@time.days_in_month(2023, Apr), 30)
  assert_eq(@time.days_in_month(2023, Dec), 31)
}

///|
test "parts round trip" {
  let zones = [@time.utc, @time.custom_zone(-300), @time.custom_zone(545)]
  let stamps = [
    0L, -1L, 1709210096789L, 978307199999L, -62135596800000L, 253402300799999L,
  ]
  for zone in zones {
    for ms in stamps {
      let t = @time.Posix::from_millis(ms)
      assert_eq(t.to_parts(zone~).to_posix(zone~), t)
    }
  }
  let p = @time.Posix::from_millis(1709210096789L).to_parts()
  assert_eq(p, {
    year: 2024,
    month: Feb,
    day: 29,
    hour: 12,
    minute: 34,
    second: 56,
    millisecond: 789,
  })
}

///|
test "parts are clamped" {
  let t = @time.Parts::new(2023, Feb, 31, hour=25, minute=-3, second=99).to_posix()
  assert_eq(iso(t), "2023-2-28 23:00:59.000")
}

///|
test "add" {
  let t = @time.Parts::new(2024, Jan, 31, hour=10).to_posix()
  assert_eq(iso(t.add(Month, 1)), "2024-2-29 10:00:00.000")
  assert_eq(iso(t.add(Month, 13)), "2025-2-28 10:00:00.000")
  assert_eq(iso(t.add(Month, -2)), "2023-11-30 10:00:00.000")
  assert_eq(iso(t.add(Quarter, 1)), "2024-4-30 10:00:00.000")
  assert_eq(iso(t.add(Year, -1)), "2023-1-31 10:00:00.000")
  assert_eq(iso(t.add(Week, 1)), "2024-2-7 10:00:00.000")
  assert_eq(iso(t.add(Day, -31)), "2023-12-31 10:00:00.000")
  assert_eq(iso(t.add(Hour, 14)), "2024-2-1 00:00:00.000")
  assert_eq(iso(t.add(Minute, -1)), "2024-1-31 09:59:00.000")
  assert_eq(iso(t.add(Second, 61)), "2024-1-31 10:01:01.000")
  assert_eq(iso(t.add(Millisecond, 1500)), "2024-1-31 10:00:01.500")
  // Month arithmetic happens in the given zone.
  let est = @time.custom_zone(-300)
  let u = @time.Parts::new(2024, Mar, 1, hour=2).to_posix() // Feb 29 21:00 EST
  assert_eq(iso(u.add(Month, 1, zone=est), zone=est), "2024-3-29 21:00:00.000")
}

///|
test "floor and ceiling" {
  let t = @time.Parts::new(
    2024,
    Feb,
    29,
    hour=12,
    minute=34,
    second=56,
    millisecond=789,
  ).to_posix()
  assert_eq(iso(t.floor(Millisecond)), "2024-2-29 12:34:56.789")
  assert_eq(iso(t.floor(Second)), "2024-2-29 12:34:56.000")
  assert_eq(iso(t.floor(Minute)), "2024-2-29 12:34:00.000")
  assert_eq(iso(t.floor(Hour)), "2024-2-29 12:00:00.000")
  assert_eq(iso(t.floor(Day)), "2024-2-29 00:00:00.000")
  assert_eq(iso(t.floor(Week)), "2024-2-26 00:00:00.000") // Monday
  assert_eq(iso(t.floor(Month)), "2024-2-1 00:00:00.000")
  assert_eq(iso(t.floor(Quarter)), "2024-1-1 00:00:00.000")
  assert_eq(iso(t.floor(Year)), "2024-1-1 00:00:00.000")
  assert_eq(iso(t.ceiling(Second)), "2024-2-29 12:34:57.000")
  assert_eq(iso(t.ceiling(Hour)), "2024-2-29 13:00:00.000")
  assert_eq(iso(t.ceiling(Day)), "2024-3-1 00:00:00.000")
  assert_eq(iso(t.ceiling(Week)), "2024-3-4 00:00:00.000")
  assert_eq(iso(t.ceiling(Month)), "2024-3-1 00:00:00.000")
  assert_eq(iso(t.ceiling(Quarter)), "2024-4-1 00:00:00.000")
  assert_eq(iso(t.ceiling(Year)), "2025-1-1 00:00:00.000")
  let start = @time.Parts::new(2024, Jan, 1).to_posix()
  assert_eq(start.ceiling(Year), start)
  assert_eq(start.ceiling(Week), start) // 2024-01-01 is a Monday
  // In a zone, days start at local midnight.
  let est = @time.custom_zone(-300)
  assert_eq(iso(t.floor(Day, zone=est), zone=est), "2024-2-29 00:00:00.000")
  assert_eq(t.floor(Day, zone=est).to_millis(), 1709182800000L)
}
