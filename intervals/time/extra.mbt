// The subset of `justinmimbs/time-extra` (`Time.Extra`) used by
// `terezka/intervals`: `Parts`, `posixToParts`, `partsToPosix`, `add`,
// `floor` and `ceiling`, plus `daysInMonth`. Zones are fixed offsets, so the
// zone-offset search that `Time.Extra` does around offset changes is not
// needed here.

///|
/// A calendar date and clock time in some zone (`Time.Extra.Parts`).
#derive(Eq, Debug)
pub(all) struct Parts {
  year : Int32
  month : Month
  day : Int32
  hour : Int32
  minute : Int32
  second : Int32
  millisecond : Int32
}

///|
/// Build `Parts` without naming every field; missing clock fields are zero.
pub fn Parts::Parts(
  year : Int32,
  month : Month,
  day : Int32,
  hour~ : Int32 = 0,
  minute~ : Int32 = 0,
  second~ : Int32 = 0,
  millisecond~ : Int32 = 0,
) -> Parts {
  { year, month, day, hour, minute, second, millisecond, }
}

///|
/// Units for `Posix::add`, `Posix::floor` and `Posix::ceiling`
/// (`Time.Extra.Interval`, without the weekday-anchored weeks). `Week` weeks
/// start on Monday.
#derive(Eq, Compare, Hash, Debug)
pub(all) enum Interval {
  Year
  Quarter
  Month
  Week
  Day
  Hour
  Minute
  Second
  Millisecond
}

///|
/// Whether `year` is a leap year in the proleptic Gregorian calendar.
pub fn is_leap_year(year : Int32) -> Bool {
  (year % 4 == 0 && year % 100 != 0) || year % 400 == 0
}

///|
/// The number of days in a month of a year.
pub fn days_in_month(year : Int32, month : Month) -> Int32 {
  match month {
    Jan | Mar | May | Jul | Aug | Oct | Dec => 31
    Apr | Jun | Sep | Nov => 30
    Feb => if is_leap_year(year) { 29 } else { 28 }
  }
}

///|
let ms_per_day : Int64 = 86400000L

///|
/// Days since 1970-01-01 for a proleptic Gregorian date (`days_from_civil`).
fn days_from_civil(year : Int64, month : Int32, day : Int32) -> Int64 {
  let y = if month <= 2 { year - 1L } else { year }
  let era = floor_div(y, 400L)
  let year_of_era = y - era * 400L
  let mp = ((month + 9) % 12).to_int64()
  let day_of_year = (153L * mp + 2L) / 5L + day.to_int64() - 1L
  let day_of_era = year_of_era * 365L +
    year_of_era / 4L -
    year_of_era / 100L +
    day_of_year
  era * 146097L + day_of_era - 719468L
}

///|
/// The local day number (days since the epoch in `zone`).
fn local_days(zone : Zone, posix : Posix) -> Int64 {
  floor_div(adjusted_minutes(zone, posix), 60L * 24L)
}

///|
/// The local time of day in milliseconds.
fn local_time_of_day(zone : Zone, posix : Posix) -> Int64 {
  mod_by(ms_per_day, posix.0 + zone.offset_minutes.to_int64() * 60000L)
}

///|
/// `posixFromDateTime`: a local day number plus a local time of day.
fn from_local(zone : Zone, days : Int64, time_of_day : Int64) -> Posix {
  Posix(
    days * ms_per_day + time_of_day - zone.offset_minutes.to_int64() * 60000L,
  )
}

///|
/// Split a time into its calendar and clock parts in `zone`
/// (`Time.Extra.posixToParts`).
pub fn Posix::to_parts(self : Posix, zone~ : Zone = utc) -> Parts {
  let civil = to_civil(adjusted_minutes(zone, self))
  {
    year: civil.year,
    month: Month::from_int(civil.month),
    day: civil.day,
    hour: self.hour(zone~),
    minute: self.minute(zone~),
    second: self.second(zone~),
    millisecond: self.millis(zone~),
  }
}

///|
fn clamp(lo : Int32, hi : Int32, x : Int32) -> Int32 {
  if x < lo {
    lo
  } else if x > hi {
    hi
  } else {
    x
  }
}

///|
/// The time described by `parts` in `zone` (`Time.Extra.partsToPosix`).
/// Out-of-range day and clock values are clamped into range.
pub fn Parts::to_posix(self : Parts, zone~ : Zone = utc) -> Posix {
  let day = clamp(1, days_in_month(self.year, self.month), self.day)
  let time_of_day = clamp(0, 23, self.hour).to_int64() * 3600000L +
    clamp(0, 59, self.minute).to_int64() * 60000L +
    clamp(0, 59, self.second).to_int64() * 1000L +
    clamp(0, 999, self.millisecond).to_int64()
  from_local(
    zone,
    days_from_civil(self.year.to_int64(), self.month.to_int(), day),
    time_of_day,
  )
}

///|
/// Add `n` months to a local date, clamping the day to the target month.
fn add_months(zone : Zone, posix : Posix, n : Int64) -> Posix {
  let civil = to_civil(adjusted_minutes(zone, posix))
  let whole_months = 12L * (civil.year.to_int64() - 1L) +
    (civil.month - 1).to_int64() +
    n
  let y = floor_div(whole_months, 12L) + 1L
  let m = mod_by(12L, whole_months).to_int() + 1
  let day = min_int(civil.day, days_in_month(y.to_int(), Month::from_int(m)))
  from_local(zone, days_from_civil(y, m, day), local_time_of_day(zone, posix))
}

///|
/// Shift a time by `n` intervals in `zone` (`Time.Extra.add`). Adding months,
/// quarters or years keeps the local clock time and clamps the day of month
/// (e.g. Jan 31 + 1 month = Feb 28/29).
pub fn Posix::add(
  self : Posix,
  interval : Interval,
  n : Int32,
  zone~ : Zone = utc,
) -> Posix {
  let n64 = n.to_int64()
  match interval {
    Millisecond => Posix(self.0 + n64)
    Second => Posix(self.0 + n64 * 1000L)
    Minute => Posix(self.0 + n64 * 60000L)
    Hour => Posix(self.0 + n64 * 3600000L)
    Day =>
      from_local(
        zone,
        local_days(zone, self) + n64,
        local_time_of_day(zone, self),
      )
    Week =>
      from_local(
        zone,
        local_days(zone, self) + n64 * 7L,
        local_time_of_day(zone, self),
      )
    Month => add_months(zone, self, n64)
    Quarter => add_months(zone, self, n64 * 3L)
    Year => add_months(zone, self, n64 * 12L)
  }
}

///|
/// Round a time down to the start of its interval in `zone`
/// (`Time.Extra.floor`). Weeks start on Monday.
pub fn Posix::floor(
  self : Posix,
  interval : Interval,
  zone~ : Zone = utc,
) -> Posix {
  let days = local_days(zone, self)
  let tod = local_time_of_day(zone, self)
  match interval {
    Millisecond => self
    Second => from_local(zone, days, tod - mod_by(1000L, tod))
    Minute => from_local(zone, days, tod - mod_by(60000L, tod))
    Hour => from_local(zone, days, tod - mod_by(3600000L, tod))
    Day => from_local(zone, days, 0L)
    Week =>
      from_local(zone, days - (self.weekday(zone~).to_int() - 1).to_int64(), 0L)
    Month => {
      let civil = to_civil(adjusted_minutes(zone, self))
      from_local(
        zone,
        days_from_civil(civil.year.to_int64(), civil.month, 1),
        0L,
      )
    }
    Quarter => {
      let civil = to_civil(adjusted_minutes(zone, self))
      let month = (civil.month - 1) / 3 * 3 + 1
      from_local(zone, days_from_civil(civil.year.to_int64(), month, 1), 0L)
    }
    Year => {
      let civil = to_civil(adjusted_minutes(zone, self))
      from_local(zone, days_from_civil(civil.year.to_int64(), 1, 1), 0L)
    }
  }
}

///|
/// Round a time up to the start of the next interval in `zone`, unless it is
/// already at the start of one (`Time.Extra.ceiling`).
pub fn Posix::ceiling(
  self : Posix,
  interval : Interval,
  zone~ : Zone = utc,
) -> Posix {
  let floored = self.floor(interval, zone~)
  if floored == self {
    self
  } else {
    floored.add(interval, 1, zone~)
  }
}

///|
fn min_int(a : Int32, b : Int32) -> Int32 {
  if a < b {
    a
  } else {
    b
  }
}
