// A gallery of elm-charts examples ported to MoonBit and run by rabbita.
// Every chart keeps its own hover state in the model; all datasets are
// deterministic and defined below.

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

///|
/// Round to one decimal and print.
fn fmt1(x : Double) -> String {
  let r = @math.round(x * 10.0) / 10.0
  r.to_string()
}

///|
fn fmt0(x : Double) -> String {
  @math.round(x).to_int().to_string()
}

///|
/// A deterministic "noise" value in [0, 1).
fn noise(i : Int32, salt : Double) -> Double {
  let v = @math.sin(i.to_double() * 12.9898 + salt * 78.233) * 43758.5453
  v - @math.floor(v)
}

///|
let month_names : Array[String] = [
  "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec",
]

///|
fn month_name(m : Double) -> String {
  let i = @math.round(m).to_int() - 1
  if i >= 0 && i < 12 {
    month_names[i]
  } else {
    ""
  }
}

///|
fn format_day(ms : Double) -> String {
  @time.format(
    [
      @time.Token::DayOfWeekNameFull,
      @time.Token::Text(", "),
      @time.Token::MonthNameAbbreviated,
      @time.Token::Text(" "),
      @time.Token::DayOfMonthNumber,
    ],
    @time.Posix::from_millis(ms.to_int64()),
    zone=@time.utc,
  )
}

// ---------------------------------------------------------------------------
// Data
// ---------------------------------------------------------------------------

///|
/// 1. Monthly active users (thousands) for three products.
#derive(Eq)
struct Monthly {
  month : Double
  atlas : Double
  borealis : Double
  cirrus : Double
}

///|
let monthly : Array[Monthly] = Array::makei(12, i => {
  let m = (i + 1).to_double()
  {
    month: m,
    atlas: @math.round((22.0 + 2.1 * m + 3.0 * @math.sin(m / 1.6)) * 10.0) /
    10.0,
    borealis: @math.round((14.0 + 1.3 * m + 4.0 * @math.cos(m / 1.9)) * 10.0) /
    10.0,
    cirrus: @math.round((34.0 - 0.9 * m + 2.5 * @math.sin(m * 0.9)) * 10.0) /
    10.0,
  }
})

///|
/// 2. Electricity generation (TWh) by renewable source per year.
#derive(Eq)
struct Energy {
  year : Double
  hydro : Double
  wind : Double
  solar : Double
}

///|
let energy : Array[Energy] = [
  { year: 2014, hydro: 38, wind: 12, solar: 2, },
  { year: 2015, hydro: 37, wind: 15, solar: 3, },
  { year: 2016, hydro: 39, wind: 17, solar: 5, },
  { year: 2017, hydro: 36, wind: 21, solar: 7, },
  { year: 2018, hydro: 38, wind: 24, solar: 10, },
  { year: 2019, hydro: 37, wind: 28, solar: 13, },
  { year: 2020, hydro: 40, wind: 31, solar: 17, },
  { year: 2021, hydro: 36, wind: 33, solar: 22, },
  { year: 2022, hydro: 34, wind: 38, solar: 28, },
  { year: 2023, hydro: 37, wind: 42, solar: 35, },
  { year: 2024, hydro: 38, wind: 45, solar: 43, },
]

///|
/// 3. Quarterly revenue (M$) per region, for two years.
#derive(Eq)
struct Quarter {
  label : String
  north : Double
  south : Double
  west : Double
}

///|
let quarters_2024 : Array[Quarter] = [
  { label: "Q1", north: 4.2, south: 3.1, west: 2.4, },
  { label: "Q2", north: 5.0, south: 3.6, west: 2.9, },
  { label: "Q3", north: 4.6, south: 4.4, west: 3.3, },
  { label: "Q4", north: 6.1, south: 4.9, west: 3.8, },
]

///|
let quarters_2025 : Array[Quarter] = [
  { label: "Q1", north: 5.1, south: 3.4, west: 3.5, },
  { label: "Q2", north: 5.6, south: 4.2, west: 4.1, },
  { label: "Q3", north: 5.2, south: 5.0, west: 4.8, },
  { label: "Q4", north: 6.8, south: 5.5, west: 5.6, },
]

///|
/// 4. Hours per weekday spent on different kinds of work.
#derive(Eq)
struct Workday {
  day : String
  focus : Double
  meetings : Double
  admin : Double
}

///|
let workdays : Array[Workday] = [
  { day: "Mon", focus: 3.5, meetings: 3.0, admin: 1.5, },
  { day: "Tue", focus: 5.0, meetings: 2.0, admin: 1.0, },
  { day: "Wed", focus: 2.5, meetings: 4.5, admin: 1.0, },
  { day: "Thu", focus: 4.5, meetings: 2.5, admin: 1.5, },
  { day: "Fri", focus: 3.0, meetings: 1.5, admin: 2.5, },
]

///|
/// 5. Fictional cities: density (k people / km²), share of trips by transit
/// (%), population (millions) and region.
#derive(Eq)
struct City {
  name : String
  region : Int32
  density : Double
  transit : Double
  population : Double
}

///|
let region_names : Array[String] = ["Coastal", "Inland", "Highland"]

///|
let region_colors : Array[String] = [@ca.blue, @ca.pink, @ca.green]

///|
let city_names : Array[String] = [
  "Aster", "Brook", "Calder", "Dunmore", "Elmstead", "Fairhaven", "Glenrock", "Harlow",
  "Ivydale", "Juniper", "Kestrel", "Larkspur", "Millbrook", "Northam", "Oakridge",
  "Pinecrest", "Quarry", "Ravenhill", "Stonebridge", "Thornbury", "Upton", "Valemont",
  "Westfield", "Yarrow",
]

///|
let cities : Array[City] = city_names.mapi((i, name) => {
  let density = 1.0 + 11.0 * noise(i, 1.0)
  let transit = 8.0 + 4.6 * density + 18.0 * (noise(i, 2.0) - 0.5)
  {
    name,
    region: i % 3,
    density: @math.round(density * 10.0) / 10.0,
    transit: @math.round(transit),
    population: @math.round((0.4 + 9.0 * noise(i, 3.0) * noise(i, 4.0)) * 10.0) /
    10.0,
  }
})

///|
/// 6. A central bank's policy rate and deposit rate (%), month by month.
#derive(Eq)
struct Rate {
  month : Double
  policy : Double
  deposit : Double
}

///|
let rates : Array[Rate] = [
  4.5, 4.5, 4.75, 4.75, 5.0, 5.0, 5.0, 5.25, 5.25, 5.25, 5.0, 5.0, 4.75, 4.75, 4.5,
  4.25, 4.25, 4.0, 4.0, 4.0, 3.75, 3.75, 3.5, 3.5,
].mapi((i, policy) => {
  month: (i + 1).to_double(),
  policy,
  deposit: policy - (if i < 12 { 0.75 } else { 0.5 }),
})

///|
/// 7. Daily visitors on a website over 90 days, with a 7-day average.
#derive(Eq)
struct Visit {
  time : Double
  visitors : Double
  average : Double
}

///|
let day_ms : Double = 86400000.0

///|
let start_ms : Double = @time.Parts::new(2024, @time.Month::Mar, 1)
  .to_posix(zone=@time.utc)
  .to_millis()
  .to_double()

///|
let launch_day : Int32 = 52

///|
let visits : Array[Visit] = {
  let raw = Array::makei(90, i => {
    let weekday = @time.Posix::from_millis(
      (start_ms + i.to_double() * day_ms).to_int64(),
    ).weekday(zone=@time.utc)
    let weekend = weekday == @time.Weekday::Sat || weekday == @time.Weekday::Sun
    let base = 1200.0 +
      7.0 * i.to_double() +
      110.0 * @math.sin(i.to_double() / 6.0) +
      120.0 * (noise(i, 5.0) - 0.5)
    let launch = if i >= launch_day {
      420.0 * @math.exp(-(i - launch_day).to_double() / 12.0) + 180.0
    } else {
      0.0
    }
    @math.round((base + launch) * (if weekend { 0.72 } else { 1.0 }))
  })
  raw.mapi((i, v) => {
    let from = if i >= 6 { i - 6 } else { 0 }
    let mut sum = 0.0
    for j in from..<=i {
      sum = sum + raw[j]
    }
    {
      time: start_ms + i.to_double() * day_ms,
      visitors: v,
      average: @math.round(sum / (i - from + 1).to_double()),
    }
  })
}

///|
/// 8. Response times (ms) of 400 requests, binned into a histogram.
#derive(Eq)
struct HistBin {
  start : Double
  end : Double
  count : Double
}

///|
let bin_width : Double = 20.0

///|
let response_times : Array[Double] = Array::makei(400, i => {
  // A sum of uniforms is roughly normal; add a long tail of slow requests.
  let bell = noise(i, 6.0) + noise(i, 7.0) + noise(i, 8.0) + noise(i, 9.0) - 2.0
  let tail = if noise(i, 10.0) > 0.88 { 260.0 * noise(i, 11.0) } else { 0.0 }
  @math.round(140.0 + 70.0 * bell + tail)
})

///|
let histogram : Array[HistBin] = @chart.binned(response_times, bin_width, t => t).map(b => {
    start: b.bin,
    end: b.bin + bin_width,
    count: b.data.length().to_double(),
  },
)

// ---------------------------------------------------------------------------
// Model
// ---------------------------------------------------------------------------

///|
struct Model {
  visible : Array[Bool]
  year : Int32
  line_hover : Array[@ci.One[Monthly, @ci.Dot]]
  area_hover : Array[@ci.Many[@ci.One[Energy, @ci.Any]]]
  bars_hover : Array[@ci.One[Quarter, @ci.Bar]]
  stack_hover : Array[@ci.Many[@ci.One[Workday, @ci.Any]]]
  scatter_hover : Array[@ci.One[City, @ci.Dot]]
  step_hover : Array[@ci.One[Rate, @ci.Dot]]
  time_hover : Array[@ci.One[Visit, @ci.Dot]]
  hist_hover : Array[@ci.One[HistBin, @ci.Bar]]
}

///|
fn[D, X] same_ones(a : Array[@ci.One[D, X]], b : Array[@ci.One[D, X]]) -> Bool {
  a.length() == b.length() &&
  a.iter().zip(b.iter()).all(pair => @ci.is_same(pair.0, pair.1))
}

///|
fn[D, X] same_manys(
  a : Array[@ci.Many[@ci.One[D, X]]],
  b : Array[@ci.Many[@ci.One[D, X]]],
) -> Bool {
  a.length() == b.length() &&
  a
  .iter()
  .zip(b.iter())
  .all(pair => same_ones(@ci.get_members(pair.0), @ci.get_members(pair.1)))
}

///|
/// Rabbita only re-renders when the model changes; hovered items are compared
/// by their identification.
impl Eq for Model with fn equal(self, other) {
  self.visible == other.visible &&
  self.year == other.year &&
  same_ones(self.line_hover, other.line_hover) &&
  same_manys(self.area_hover, other.area_hover) &&
  same_ones(self.bars_hover, other.bars_hover) &&
  same_manys(self.stack_hover, other.stack_hover) &&
  same_ones(self.scatter_hover, other.scatter_hover) &&
  same_ones(self.step_hover, other.step_hover) &&
  same_ones(self.time_hover, other.time_hover) &&
  same_ones(self.hist_hover, other.hist_hover)
}

///|
fn init_model() -> Model {
  {
    visible: [true, true, true],
    year: 2025,
    line_hover: [],
    area_hover: [],
    bars_hover: [],
    stack_hover: [],
    scatter_hover: [],
    step_hover: [],
    time_hover: [],
    hist_hover: [],
  }
}

///|
enum Msg {
  Toggle(Int32)
  SetYear(Int32)
  HoverLine(Array[@ci.One[Monthly, @ci.Dot]])
  HoverArea(Array[@ci.Many[@ci.One[Energy, @ci.Any]]])
  HoverBars(Array[@ci.One[Quarter, @ci.Bar]])
  HoverStack(Array[@ci.Many[@ci.One[Workday, @ci.Any]]])
  HoverScatter(Array[@ci.One[City, @ci.Dot]])
  HoverStep(Array[@ci.One[Rate, @ci.Dot]])
  HoverTime(Array[@ci.One[Visit, @ci.Dot]])
  HoverHist(Array[@ci.One[HistBin, @ci.Bar]])
}

///|
fn update(model : Model, msg : Msg) -> Model {
  match msg {
    Toggle(i) => {
      let visible = model.visible.copy()
      visible[i] = !visible[i]
      { ..model, visible, line_hover: [], }
    }
    SetYear(year) => { ..model, year, bars_hover: [], }
    HoverLine(items) => { ..model, line_hover: items, }
    HoverArea(items) => { ..model, area_hover: items, }
    HoverBars(items) => { ..model, bars_hover: items, }
    HoverStack(items) => { ..model, stack_hover: items, }
    HoverScatter(items) => { ..model, scatter_hover: items, }
    HoverStep(items) => { ..model, step_hover: items, }
    HoverTime(items) => { ..model, time_hover: items, }
    HoverHist(items) => { ..model, hist_hover: items, }
  }
}

// ---------------------------------------------------------------------------
// Charts
// ---------------------------------------------------------------------------

///|
let chart_width : Double = 500

///|
let chart_height : Double = 270

///|
/// Legends placed in the top margin, above the plot area.
fn[Data] top_legends() -> @chart.Element[Data, Msg] {
  @chart.legends_at(@ca.min, @ca.max, attrs=[@ca.move_up(28), @ca.spacing(14)])
}

///|
/// 1. Multi-series monotone line with dots, legend and nearest-point tooltip.
fn line_chart(model : Model) -> @vd.Node[Msg] {
  let defs : Array[(String, String, (Monthly) -> Double)] = [
    ("Atlas", @ca.purple, d => d.atlas),
    ("Borealis", @ca.pink, d => d.borealis),
    ("Cirrus", @ca.turquoise, d => d.cirrus),
  ]
  let props = []
  for i, def in defs {
    if model.visible[i] {
      let (name, color, to_y) = def
      props.push(
        @chart.interpolated(
          to_y,
          attrs=[@ca.monotone, @ca.width(2), @ca.color(color)],
          dots=[
            @ca.circle,
            @ca.size(5),
            @ca.border("white"),
            @ca.border_width(1),
          ],
        )
        |> @chart.named(name)
        |> @chart.format(v => fmt1(v) + "k")
        |> @chart.amongst(model.line_hover, _ => {
          [@ca.highlight(0.4), @ca.size(9)]
        }),
      )
    }
  }
  @chart.chart(
    attrs=[
      @ca.width(chart_width),
      @ca.height(chart_height),
      @ca.margin(top=36, bottom=28, left=40, right=16),
      @ca.padding(top=10),
      @ca.range([@ca.pad(10, 10)]),
      @ce.on_mouse_move(items => HoverLine(items), @ce.get_nearest(@ci.dots())),
      @ce.on_mouse_leave(HoverLine([])),
    ],
    [
      @chart.x_labels(attrs=[@ca.ints, @ca.amount(12), @ca.format(month_name)]),
      @chart.y_labels(attrs=[@ca.with_grid, @ca.format(v => fmt0(v) + "k")]),
      @chart.x_axis(attrs=[@ca.no_arrow]),
      @chart.series(monthly, d => d.month, props),
      top_legends(),
      @chart.each(model.line_hover, (_, item) => {
        [@chart.tooltip(item, attrs=[@ca.on_top])]
      }),
    ],
  )
}

///|
/// 2. Stacked areas with opacity.
fn area_chart(model : Model) -> @vd.Node[Msg] {
  let area = (name : String, color : String, to_y : (Energy) -> Double) => {
    @chart.interpolated(
      to_y,
      attrs=[@ca.monotone, @ca.opacity(0.35), @ca.width(1.5), @ca.color(color)],
      dots=[@ca.circle, @ca.size(4), @ca.color("white"), @ca.border_width(1)],
    )
    |> @chart.named(name)
    |> @chart.format(v => fmt0(v) + " TWh")
  }
  @chart.chart(
    attrs=[
      @ca.width(chart_width),
      @ca.height(chart_height),
      @ca.margin(top=36, bottom=28, left=40, right=16),
      @ce.on_mouse_move(
        items => HoverArea(items),
        @ce.get_nearest(@ci.stacks()),
      ),
      @ce.on_mouse_leave(HoverArea([])),
    ],
    [
      @chart.x_labels(attrs=[@ca.ints, @ca.amount(6)]),
      @chart.y_labels(attrs=[@ca.with_grid]),
      @chart.x_axis(attrs=[@ca.no_arrow]),
      @chart.series(energy, d => d.year, [
        @chart.stacked([
          area("Solar", @ca.dark_yellow, d => d.solar),
          area("Wind", @ca.turquoise, d => d.wind),
          area("Hydro", @ca.blue, d => d.hydro),
        ]),
      ]),
      top_legends(),
      @chart.each(model.area_hover, (_, item) => {
        [@chart.tooltip(item, attrs=[@ca.on_left_or_right])]
      }),
    ],
  )
}

///|
/// 3. Grouped bars with stripes, rounded corners, bar labels and hover.
fn grouped_bars(model : Model) -> @vd.Node[Msg] {
  let data = if model.year == 2024 { quarters_2024 } else { quarters_2025 }
  let highlight = (prop : @chart.Property[Quarter, Unit, @ci.Bar]) => {
    prop
    |> @chart.format(v => "$" + fmt1(v) + "M")
    |> @chart.amongst(model.bars_hover, _ => [@ca.highlight(0.35)])
  }
  @chart.chart(
    attrs=[
      @ca.width(chart_width),
      @ca.height(chart_height),
      @ca.margin(top=36, bottom=28, left=40, right=16),
      @ca.range([@ca.lowest(0, @ca.exactly)]),
      @ca.domain([@ca.lowest(0, @ca.exactly), @ca.highest(7.5, @ca.exactly)]),
      @ce.on_mouse_move(items => HoverBars(items), @ce.get_nearest(@ci.bars())),
      @ce.on_mouse_leave(HoverBars([])),
    ],
    [
      @chart.y_labels(attrs=[
        @ca.with_grid,
        @ca.format(v => "$" + fmt0(v) + "M"),
      ]),
      @chart.x_axis(attrs=[@ca.no_arrow]),
      @chart.bin_labels(d => d.label, attrs=[@ca.move_down(18)]),
      @chart.bars(
        data,
        [
          @chart.bar(d => d.north, attrs=[
            @ca.round_top(0.2),
            @ca.color(@ca.purple),
          ])
          |> @chart.named("North")
          |> highlight,
          @chart.bar(d => d.south, attrs=[
            @ca.round_top(0.2),
            @ca.color(@ca.pink),
            @ca.striped([@ca.width(3), @ca.spacing(5)]),
          ])
          |> @chart.named("South")
          |> highlight,
          @chart.bar(d => d.west, attrs=[
            @ca.round_top(0.2),
            @ca.color(@ca.turquoise),
            @ca.dotted([]),
          ])
          |> @chart.named("West")
          |> highlight,
        ],
        attrs=[@ca.bin_margin(0.18), @ca.spacing(0.06)],
      ),
      @chart.bar_labels(attrs=[
        @ca.move_up(4),
        @ca.font_size(10),
        @ca.color(@ca.label_gray),
        @ca.format_item(item => fmt1(@ci.get_y(item))),
      ]),
      top_legends(),
      @chart.each(model.bars_hover, (_, item) => {
        [@chart.tooltip(item, attrs=[@ca.on_top, @ca.offset(14)])]
      }),
    ],
  )
}

///|
/// 4. Stacked bars with a tooltip for the whole stack.
fn stacked_bars(model : Model) -> @vd.Node[Msg] {
  let hours = (prop : @chart.Property[Workday, Unit, @ci.Bar]) => {
    prop |> @chart.format(v => fmt1(v) + " h")
  }
  @chart.chart(
    attrs=[
      @ca.width(chart_width),
      @ca.height(chart_height),
      @ca.margin(top=36, bottom=28, left=40, right=16),
      @ce.on_mouse_move(
        items => HoverStack(items),
        @ce.get_nearest(@ci.stacks()),
      ),
      @ce.on_mouse_leave(HoverStack([])),
    ],
    [
      @chart.y_labels(attrs=[@ca.with_grid, @ca.format(v => fmt0(v) + "h")]),
      @chart.x_axis(attrs=[@ca.no_arrow]),
      @chart.bin_labels(d => d.day, attrs=[@ca.move_down(18)]),
      @chart.bars(
        workdays,
        [
          @chart.stacked([
            @chart.bar(d => d.admin, attrs=[
              @ca.color("#aab2c8"),
              @ca.round_top(0.25),
            ])
            |> @chart.named("Admin")
            |> hours,
            @chart.bar(d => d.meetings, attrs=[@ca.color(@ca.orange)])
            |> @chart.named("Meetings")
            |> hours,
            @chart.bar(d => d.focus, attrs=[@ca.color(@ca.purple)])
            |> @chart.named("Focus work")
            |> hours,
          ]),
        ],
        attrs=[@ca.bin_margin(0.25)],
      ),
      top_legends(),
      @chart.each(model.stack_hover, (_, item) => {
        [@chart.tooltip(item, attrs=[@ca.on_right])]
      }),
    ],
  )
}

///|
/// 5. Bubble scatter: size by population, one series per region.
fn scatter_chart(model : Model) -> @vd.Node[Msg] {
  let region_series = region_names.mapi((r, name) => {
    @chart.series(cities.filter(c => c.region == r), c => c.density, [
      @chart.scatter(c => c.transit, attrs=[
        @ca.circle,
        @ca.color(region_colors[r]),
        @ca.opacity(0.55),
        @ca.border(region_colors[r]),
        @ca.border_width(1),
      ])
      |> @chart.named(name)
      |> @chart.variation((_, c) => [@ca.size(6.0 + c.population * 9.0)])
      |> @chart.amongst(model.scatter_hover, _ => {
        [@ca.highlight(0.3), @ca.highlight_width(5), @ca.opacity(0.9)]
      }),
    ])
  })
  @chart.chart(
    attrs=[
      @ca.width(chart_width),
      @ca.height(chart_height),
      @ca.margin(top=36, bottom=36, left=44, right=16),
      @ca.padding(top=12, bottom=8, left=12, right=12),
      @ce.on_mouse_move(
        items => HoverScatter(items),
        @ce.get_nearest_within(30, @ci.dots()),
      ),
      @ce.on_mouse_leave(HoverScatter([])),
    ],
    [
      @chart.x_labels(attrs=[@ca.with_grid]),
      @chart.y_labels(attrs=[@ca.with_grid, @ca.format(v => fmt0(v) + "%")]),
      @chart.x_label(attrs=[@ca.move_down(22), @ca.font_size(11)], inner=[
        @h.text("density (k / km²)"),
      ]),
      @chart.list(region_series),
      top_legends(),
      @chart.each(model.scatter_hover, (_, item) => {
        let c = @ci.get_data(item)
        [
          @chart.tooltip(item, attrs=[@ca.on_top_or_bottom], content=[
            @h.strong([@h.text(c.name)]),
            @h.text(" (" + region_names[c.region] + ")"),
            @h.br(),
            @h.text("Population: " + fmt1(c.population) + "M"),
            @h.br(),
            @h.text("Density: " + fmt1(c.density) + "k / km²"),
            @h.br(),
            @h.text("Transit share: " + fmt0(c.transit) + "%"),
          ]),
        ]
      }),
    ],
  )
}

///|
/// A tooltip listing all hovered items that share an x value.
fn[Data, Msg] x_tooltip(
  hovered : Array[@ci.One[Data, @ci.Dot]],
  title : (Data) -> String,
) -> @chart.Element[Data, Msg] {
  match hovered {
    [] => @chart.none()
    [first, ..] => {
      let rows = [@h.strong([@h.text(title(@ci.get_data(first)))])]
      for item in hovered {
        rows.push(
          @h.div([
            @h.span(attrs=[@ha.style("color", @ci.get_color(item))], [
              @h.text("● "),
            ]),
            @h.text(@ci.get_name(item) + ": " + @ci.get_tooltip_value(item)),
          ]),
        )
      }
      @chart.tooltip(first, attrs=[@ca.on_left_or_right], content=rows)
    }
  }
}

///|
/// 6. Stepped line and step area.
fn stepped_chart(model : Model) -> @vd.Node[Msg] {
  let on_hover = (prop : @chart.Property[Rate, _, @ci.Dot]) => {
    prop
    |> @chart.format(v => v.to_string() + "%")
    |> @chart.amongst(model.step_hover, _ => {
      [@ca.circle, @ca.size(7), @ca.border("white"), @ca.border_width(1.5)]
    })
  }
  @chart.chart(
    attrs=[
      @ca.width(chart_width),
      @ca.height(chart_height),
      @ca.margin(top=36, bottom=28, left=40, right=16),
      @ca.range([@ca.pad(6, 6)]),
      @ca.domain([@ca.lowest(2.5, @ca.exactly), @ca.highest(6, @ca.exactly)]),
      @ce.on_mouse_move(
        items => HoverStep(items),
        @ce.get_nearest_x(@ci.dots()),
      ),
      @ce.on_mouse_leave(HoverStep([])),
    ],
    [
      @chart.x_labels(attrs=[
        @ca.ints,
        @ca.amount(5),
        @ca.format(m => {
          let i = @math.round(m).to_int() - 1
          month_names[i % 12] + " '" + (24 + i / 12).to_string()
        }),
      ]),
      @chart.y_labels(attrs=[@ca.with_grid, @ca.format(v => fmt1(v) + "%")]),
      @chart.x_axis(attrs=[@ca.no_arrow]),
      @chart.series(rates, d => d.month, [
        @chart.interpolated(d => d.policy, attrs=[
          @ca.stepped,
          @ca.width(2),
          @ca.opacity(0.18),
          @ca.color(@ca.purple),
        ])
        |> @chart.named("Policy rate")
        |> on_hover,
        @chart.interpolated(d => d.deposit, attrs=[
          @ca.stepped,
          @ca.width(1.5),
          @ca.dashed([5, 4]),
          @ca.color(@ca.red),
        ])
        |> @chart.named("Deposit rate")
        |> on_hover,
      ]),
      top_legends(),
      x_tooltip(model.step_hover, d => {
        let i = d.month.to_int() - 1
        month_names[i % 12] + " 20" + (24 + i / 12).to_string()
      }),
    ],
  )
}

///|
/// 7. Time series: 90 days of visitors with time ticks and an annotation.
fn time_chart(model : Model) -> @vd.Node[Msg] {
  let launch_ms = start_ms + launch_day.to_double() * day_ms
  let on_hover = (prop : @chart.Property[Visit, _, @ci.Dot]) => {
    prop
    |> @chart.format(fmt0)
    |> @chart.amongst(model.time_hover, _ => {
      [@ca.circle, @ca.size(6), @ca.border("white"), @ca.border_width(1.5)]
    })
  }
  @chart.chart(
    attrs=[
      @ca.width(chart_width),
      @ca.height(chart_height),
      @ca.margin(top=36, bottom=28, left=44, right=16),
      @ca.range([@ca.pad(4, 4)]),
      @ca.domain([@ca.lowest(0, @ca.exactly)]),
      @ce.on_mouse_move(
        items => HoverTime(items),
        @ce.get_nearest_x(@ci.dots()),
      ),
      @ce.on_mouse_leave(HoverTime([])),
    ],
    [
      @chart.x_ticks(attrs=[@ca.times(@time.utc), @ca.amount(12)]),
      @chart.x_labels(attrs=[@ca.times(@time.utc), @ca.amount(12)]),
      @chart.y_labels(attrs=[@ca.with_grid]),
      @chart.x_axis(attrs=[@ca.no_arrow]),
      @chart.line(attrs=[
        @ca.x1(launch_ms),
        @ca.dashed([3, 3]),
        @ca.color(@ca.label_gray),
      ]),
      @chart.label_at(
        _ => launch_ms,
        @ca.max,
        attrs=[
          @ca.move_down(4),
          @ca.move_right(6),
          @ca.align_left,
          @ca.font_size(11),
        ],
        [@h.text("v2 launch")],
      ),
      @chart.series(visits, d => d.time, [
        @chart.interpolated(d => d.visitors, attrs=[
          @ca.linear,
          @ca.opacity(0.15),
          @ca.width(1),
          @ca.color(@ca.blue),
        ])
        |> @chart.named("Visitors")
        |> on_hover,
        @chart.interpolated(d => d.average, attrs=[
          @ca.monotone,
          @ca.width(2.5),
          @ca.color(@ca.magenta),
        ])
        |> @chart.named("7-day average")
        |> on_hover,
      ]),
      top_legends(),
      x_tooltip(model.time_hover, d => format_day(d.time)),
    ],
  )
}

///|
/// 8. Histogram built with `binned`, bars spanning [start, end).
fn histogram_chart(model : Model) -> @vd.Node[Msg] {
  @chart.chart(
    attrs=[
      @ca.width(chart_width),
      @ca.height(chart_height),
      @ca.margin(top=36, bottom=36, left=40, right=16),
      @ce.on_mouse_move(items => HoverHist(items), @ce.get_nearest(@ci.bars())),
      @ce.on_mouse_leave(HoverHist([])),
    ],
    [
      @chart.x_labels(attrs=[@ca.amount(10), @ca.ints]),
      @chart.y_labels(attrs=[@ca.with_grid]),
      @chart.x_axis(attrs=[@ca.no_arrow]),
      @chart.x_label(attrs=[@ca.move_down(22), @ca.font_size(11)], inner=[
        @h.text("response time (ms)"),
      ]),
      @chart.bars(
        histogram,
        [
          @chart.bar(b => b.count, attrs=[
            @ca.color(@ca.purple),
            @ca.gradient([@ca.purple, @ca.pink]),
          ])
          |> @chart.named("Requests")
          |> @chart.variation((_, b) => {
            if b.start >= 300.0 {
              [@ca.color(@ca.red), @ca.gradient([@ca.red, @ca.orange])]
            } else {
              []
            }
          })
          |> @chart.amongst(model.hist_hover, _ => [@ca.highlight(0.35)]),
        ],
        attrs=[
          @ca.x1_by(b => b.start),
          @ca.x2_by(b => b.end),
          @ca.bin_margin(0.06),
        ],
      ),
      @chart.each(model.hist_hover, (_, item) => {
        let b = @ci.get_data(item)
        [
          @chart.tooltip(item, attrs=[@ca.on_top], content=[
            @h.strong([@h.text(fmt0(b.start) + "–" + fmt0(b.end) + " ms")]),
            @h.br(),
            @h.text(fmt0(b.count) + " requests"),
          ]),
        ]
      }),
    ],
  )
}

// ---------------------------------------------------------------------------
// View
// ---------------------------------------------------------------------------

///|
fn card(
  title : String,
  caption : String,
  chart : @vd.Node[Msg],
  controls~ : Array[@vd.Node[Msg]] = [],
) -> @vd.Node[Msg] {
  let head = [
    @h.div(attrs=[@ha.class("card-title")], [
      @h.h2([@h.text(title)]),
      @h.p(attrs=[@ha.class("caption")], [@h.text(caption)]),
    ]),
  ]
  if !controls.is_empty() {
    head.push(@h.div(attrs=[@ha.class("controls")], controls))
  }
  @h.section(attrs=[@ha.class("card")], [
    @h.header(attrs=[@ha.class("card-head")], head),
    @h.div(attrs=[@ha.class("chart")], [chart]),
  ])
}

///|
fn toggle_button(
  label : String,
  color : String,
  active : Bool,
  msg : Msg,
) -> @vd.Node[Msg] {
  @h.button(
    attrs=[
      @ha.class_list([("chip", true), ("active", active)]),
      @ha.style("--chip-color", color),
      @he.on_click(msg),
    ],
    [@h.span(attrs=[@ha.class("swatch")], []), @h.text(label)],
  )
}

///|
fn view(model : Model) -> @vd.Node[Msg] {
  let series_buttons = [
    ("Atlas", @ca.purple),
    ("Borealis", @ca.pink),
    ("Cirrus", @ca.turquoise),
  ].mapi((i, def) => toggle_button(def.0, def.1, model.visible[i], Toggle(i)))
  let year_buttons = [2024, 2025].map(y => {
    toggle_button(y.to_string(), @ca.label_gray, model.year == y, SetYear(y))
  })
  @h.div(attrs=[@ha.class("gallery")], [
    card(
      "Monotone lines",
      "Monthly active users per product; hover for the nearest point, click a chip to toggle a series.",
      line_chart(model),
      controls=series_buttons,
    ),
    card(
      "Stacked areas",
      "Renewable generation by source, stacked; the tooltip shows the whole stack.",
      area_chart(model),
    ),
    card(
      "Grouped bars",
      "Quarterly revenue by region with stripes, dots, bar labels and a highlight on hover.",
      grouped_bars(model),
      controls=year_buttons,
    ),
    card(
      "Stacked bars",
      "Hours per weekday by kind of work; hover a column for its stack.",
      stacked_bars(model),
    ),
    card(
      "Bubble scatter",
      "Fictional cities: bubble size by population, colour by region (data-dependent variation).",
      scatter_chart(model),
    ),
    card(
      "Stepped lines",
      "Policy rate as a step area and deposit rate as a dashed step line.",
      stepped_chart(model),
    ),
    card(
      "Time series",
      "90 days of visitors with time ticks, a 7-day average and an annotated launch date.",
      time_chart(model),
    ),
    card(
      "Histogram",
      "400 response times binned into 20 ms buckets with binned; slow buckets in red.",
      histogram_chart(model),
    ),
  ])
}

///|
fn main {
  @rabbita.elmish(
    model=init_model(),
    update=(model, msg, _emit) => (update(model, msg), @cmd.none),
    view=(model, emit) => view(model).to_rabbita(emit),
  ).mount("app")
}
