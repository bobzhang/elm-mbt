// The subset of `ryan-haskell/date-format` (`DateFormat`) used by
// `elm-charts`, with English names only.

///|
/// A piece of a date format (`DateFormat.Token`).
#derive(Eq, Debug)
pub(all) enum Token {
  /// Month number without padding: `"1"` .. `"12"`.
  MonthNumber
  /// Three-letter English month: `"Jan"` .. `"Dec"`.
  MonthNameAbbreviated
  /// Day of month without padding: `"1"` .. `"31"`.
  DayOfMonthNumber
  /// Full English weekday: `"Monday"` .. `"Sunday"`.
  DayOfWeekNameFull
  /// The full year: `"2024"`.
  YearNumber
  /// The last two characters of the year: `"24"`.
  YearNumberLastTwo
  /// Zero-padded 24-hour clock hour: `"00"` .. `"23"`.
  HourMilitaryFixed
  /// Zero-padded minute: `"00"` .. `"59"`.
  MinuteFixed
  /// Zero-padded second: `"00"` .. `"59"`.
  SecondFixed
  /// Zero-padded millisecond: `"000"` .. `"999"`.
  MillisecondFixed
  /// Literal text.
  Text(String)
}

///|
/// The English name of a month: `"January"` .. `"December"`.
pub fn Month::name(self : Month) -> String {
  match self {
    Jan => "January"
    Feb => "February"
    Mar => "March"
    Apr => "April"
    May => "May"
    Jun => "June"
    Jul => "July"
    Aug => "August"
    Sep => "September"
    Oct => "October"
    Nov => "November"
    Dec => "December"
  }
}

///|
/// The English name of a weekday: `"Monday"` .. `"Sunday"`.
pub fn Weekday::name(self : Weekday) -> String {
  match self {
    Mon => "Monday"
    Tue => "Tuesday"
    Wed => "Wednesday"
    Thu => "Thursday"
    Fri => "Friday"
    Sat => "Saturday"
    Sun => "Sunday"
  }
}

///|
/// `String.left n`.
fn string_left(n : Int32, s : String) -> String {
  if s.length() <= n {
    s
  } else {
    s.clamped_view(end=n).to_owned()
  }
}

///|
/// `String.right n`.
fn string_right(n : Int32, s : String) -> String {
  if s.length() <= n {
    s
  } else {
    s.clamped_view(start=s.length() - n).to_owned()
  }
}

///|
/// `toFixedLength`: left-pad with zeros to `total` characters (a minus sign
/// counts as a character, as in date-format).
fn to_fixed_length(total : Int32, n : Int32) -> String {
  let s = n.to_string()
  let buf = StringBuilder()
  for _ in 0..<(total - s.length()) {
    buf.write_char('0')
  }
  buf.write_string(s)
  buf.to_string()
}

///|
fn piece(zone : Zone, posix : Posix, token : Token) -> String {
  match token {
    MonthNumber => posix.month(zone~).to_int().to_string()
    MonthNameAbbreviated => string_left(3, posix.month(zone~).name())
    DayOfMonthNumber => posix.day(zone~).to_string()
    DayOfWeekNameFull => posix.weekday(zone~).name()
    YearNumber => posix.year(zone~).to_string()
    YearNumberLastTwo => string_right(2, posix.year(zone~).to_string())
    HourMilitaryFixed => to_fixed_length(2, posix.hour(zone~))
    MinuteFixed => to_fixed_length(2, posix.minute(zone~))
    SecondFixed => to_fixed_length(2, posix.second(zone~))
    MillisecondFixed => to_fixed_length(3, posix.millis(zone~))
    Text(s) => s
  }
}

///|
/// Format a time in `zone` by concatenating the rendering of each token
/// (`DateFormat.format`, English).
///
/// ```mbt check
/// test {
///   let t = @time.Posix::from_millis(1709210096789L) // 2024-02-29T12:34:56.789Z
///   inspect(
///     @time.format(
///       [MonthNumber, Text("/"), DayOfMonthNumber, Text("/"), YearNumberLastTwo],
///       t,
///     ),
///     content="2/29/24",
///   )
/// }
/// ```
pub fn format(
  tokens : Array[Token],
  posix : Posix,
  zone~ : Zone = utc,
) -> String {
  let buf = StringBuilder()
  for token in tokens {
    buf.write_string(piece(zone, posix, token))
  }
  buf.to_string()
}
