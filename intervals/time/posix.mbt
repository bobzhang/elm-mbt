// A small port of the parts of `elm/time` used by `terezka/intervals` and
// `elm-charts`.
//
// Time zones are *fixed* offsets from UTC. Elm's `Time.Zone` can also carry
// a list of eras (offset changes such as daylight saving time); that is not
// supported here. Use `custom_zone` with the offset that applies to the
// period you are showing.

///|
/// A computer representation of time: the number of milliseconds since
/// 1970-01-01T00:00:00Z (the Unix epoch), as in Elm's `Time.Posix`.
#derive(Eq, Compare, Hash, Debug)
pub(all) struct Posix(Int64)

///|
/// Build a `Posix` from milliseconds since the epoch (`Time.millisToPosix`).
pub fn Posix::from_millis(ms : Int64) -> Posix {
  Posix(ms)
}

///|
/// Milliseconds since the epoch (`Time.posixToMillis`).
pub fn Posix::to_millis(self : Posix) -> Int64 {
  self.0
}

///|
/// A time zone, as a fixed offset from UTC in minutes (positive east of
/// Greenwich, e.g. `+60` for CET, `-300` for EST).
///
/// Unlike Elm's `Time.Zone`, a zone here has no eras, so daylight saving
/// time and historical offset changes are not supported.
#derive(Eq, Hash, Debug)
pub(all) struct Zone {
  offset_minutes : Int32
}

///|
/// The UTC time zone (`Time.utc`).
pub let utc : Zone = { offset_minutes: 0, }

///|
/// A zone with a fixed offset from UTC, in minutes (`Time.customZone` with no
/// eras).
pub fn custom_zone(offset_minutes : Int32) -> Zone {
  { offset_minutes, }
}

///|
/// Months of the year.
#derive(Eq, Compare, Hash, Debug)
pub(all) enum Month {
  Jan
  Feb
  Mar
  Apr
  May
  Jun
  Jul
  Aug
  Sep
  Oct
  Nov
  Dec
}

///|
/// Days of the week.
#derive(Eq, Compare, Hash, Debug)
pub(all) enum Weekday {
  Mon
  Tue
  Wed
  Thu
  Fri
  Sat
  Sun
}

///|
/// The month number, `Jan` = 1 through `Dec` = 12.
pub fn Month::to_int(self : Month) -> Int32 {
  match self {
    Jan => 1
    Feb => 2
    Mar => 3
    Apr => 4
    May => 5
    Jun => 6
    Jul => 7
    Aug => 8
    Sep => 9
    Oct => 10
    Nov => 11
    Dec => 12
  }
}

///|
/// The month for a month number. Numbers outside `1..12` give `Dec`, like
/// `intAsMonth` in `terezka/intervals`.
pub fn Month::from_int(n : Int32) -> Month {
  match n {
    1 => Jan
    2 => Feb
    3 => Mar
    4 => Apr
    5 => May
    6 => Jun
    7 => Jul
    8 => Aug
    9 => Sep
    10 => Oct
    11 => Nov
    _ => Dec
  }
}

///|
/// The ISO weekday number, `Mon` = 1 through `Sun` = 7.
pub fn Weekday::to_int(self : Weekday) -> Int32 {
  match self {
    Mon => 1
    Tue => 2
    Wed => 3
    Thu => 4
    Fri => 5
    Sat => 6
    Sun => 7
  }
}

// ---------------------------------------------------------------------------
// Integer helpers (Elm's `//` truncates, `modBy` and floored division floor).

///|
fn floor_div(a : Int64, b : Int64) -> Int64 {
  let q = a / b
  if a % b != 0L && (a < 0L) != (b < 0L) {
    q - 1L
  } else {
    q
  }
}

///|
fn mod_by(b : Int64, a : Int64) -> Int64 {
  let r = a % b
  if r != 0L && (r < 0L) != (b < 0L) {
    r + b
  } else {
    r
  }
}

///|
/// Minutes since the epoch, shifted into the zone (`toAdjustedMinutes`).
fn adjusted_minutes(zone : Zone, posix : Posix) -> Int64 {
  floor_div(posix.0, 60000L) + zone.offset_minutes.to_int64()
}

///|
priv struct Civil {
  year : Int32
  month : Int32
  day : Int32
}

///|
/// `toCivil` from elm/time (Howard Hinnant's `civil_from_days`).
fn to_civil(minutes : Int64) -> Civil {
  let raw_day = floor_div(minutes, 60L * 24L) + 719468L
  let era = (if raw_day >= 0L { raw_day } else { raw_day - 146096L }) / 146097L
  let day_of_era = raw_day - era * 146097L
  let year_of_era = (
      day_of_era -
      day_of_era / 1460L +
      day_of_era / 36524L -
      day_of_era / 146096L
    ) /
    365L
  let year = year_of_era + era * 400L
  let day_of_year = day_of_era -
    (365L * year_of_era + year_of_era / 4L - year_of_era / 100L)
  let mp = (5L * day_of_year + 2L) / 153L
  let month = mp + (if mp < 10L { 3L } else { -9L })
  {
    year: (year + (if month <= 2L { 1L } else { 0L })).to_int(),
    month: month.to_int(),
    day: (day_of_year - (153L * mp + 2L) / 5L + 1L).to_int(),
  }
}

///|
/// The year in the given zone (`Time.toYear`).
pub fn Posix::year(self : Posix, zone~ : Zone = utc) -> Int32 {
  to_civil(adjusted_minutes(zone, self)).year
}

///|
/// The month in the given zone (`Time.toMonth`).
pub fn Posix::month(self : Posix, zone~ : Zone = utc) -> Month {
  Month::from_int(to_civil(adjusted_minutes(zone, self)).month)
}

///|
/// The day of the month, `1..31`, in the given zone (`Time.toDay`).
pub fn Posix::day(self : Posix, zone~ : Zone = utc) -> Int32 {
  to_civil(adjusted_minutes(zone, self)).day
}

///|
/// The day of the week in the given zone (`Time.toWeekday`).
pub fn Posix::weekday(self : Posix, zone~ : Zone = utc) -> Weekday {
  match mod_by(7L, floor_div(adjusted_minutes(zone, self), 60L * 24L)) {
    0L => Thu
    1L => Fri
    2L => Sat
    3L => Sun
    4L => Mon
    5L => Tue
    _ => Wed
  }
}

///|
/// The hour, `0..23`, in the given zone (`Time.toHour`).
pub fn Posix::hour(self : Posix, zone~ : Zone = utc) -> Int32 {
  mod_by(24L, floor_div(adjusted_minutes(zone, self), 60L)).to_int()
}

///|
/// The minute, `0..59`, in the given zone (`Time.toMinute`).
pub fn Posix::minute(self : Posix, zone~ : Zone = utc) -> Int32 {
  mod_by(60L, adjusted_minutes(zone, self)).to_int()
}

///|
/// The second, `0..59` (`Time.toSecond`). Zones are whole minutes, so the
/// zone does not affect the result.
pub fn Posix::second(self : Posix, zone~ : Zone = utc) -> Int32 {
  ignore(zone)
  mod_by(60L, floor_div(self.0, 1000L)).to_int()
}

///|
/// The millisecond, `0..999` (`Time.toMillis`). Zones are whole minutes, so
/// the zone does not affect the result.
pub fn Posix::millis(self : Posix, zone~ : Zone = utc) -> Int32 {
  ignore(zone)
  mod_by(1000L, self.0).to_int()
}
