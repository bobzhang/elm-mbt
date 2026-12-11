// elm-charts on MoonBit: a line chart with a hover tooltip and a bar chart
// with hoverable bins, run by rabbita.

///|
#derive(Eq)
struct Datum {
  month : Double
  revenue : Double
  costs : Double
}

///|
let data : Array[Datum] = [
  { month: 1, revenue: 4.2, costs: 3.1, },
  { month: 2, revenue: 5.1, costs: 3.4, },
  { month: 3, revenue: 4.8, costs: 4.0, },
  { month: 4, revenue: 6.3, costs: 4.2, },
  { month: 5, revenue: 7.1, costs: 4.1, },
  { month: 6, revenue: 6.6, costs: 4.8, },
  { month: 7, revenue: 8.4, costs: 5.0, },
]

///|
struct Model {
  hovering_dots : Array[@ci.One[Datum, @ci.Dot]]
  hovering_bins : Array[@ci.Many[@ci.One[Datum, @ci.Any]]]
}

///|
fn[X] same_items(
  a : Array[@ci.One[Datum, X]],
  b : Array[@ci.One[Datum, X]],
) -> Bool {
  a.length() == b.length() &&
  a.iter().zip(b.iter()).all(pair => @ci.is_same(pair.0, pair.1))
}

///|
/// Rabbita re-renders when the model changes; items are compared by their
/// identification.
impl Eq for Model with fn equal(self, other) {
  same_items(self.hovering_dots, other.hovering_dots) &&
  self.hovering_bins.length() == other.hovering_bins.length() &&
  self.hovering_bins
  .iter()
  .zip(other.hovering_bins.iter())
  .all(pair => same_items(@ci.get_members(pair.0), @ci.get_members(pair.1)))
}

///|
enum Msg {
  OnHoverDots(Array[@ci.One[Datum, @ci.Dot]])
  OnHoverBins(Array[@ci.Many[@ci.One[Datum, @ci.Any]]])
}

///|
fn update(model : Model, msg : Msg) -> Model {
  match msg {
    OnHoverDots(items) => { ..model, hovering_dots: items, }
    OnHoverBins(items) => { ..model, hovering_bins: items, }
  }
}

///|
fn line_chart(model : Model) -> @vd.Node[Msg] {
  @chart.chart(
    attrs=[
      @ca.height(300),
      @ca.width(500),
      @ca.margin(top=20, bottom=30, left=40, right=20),
      @ce.on_mouse_move(
        items => OnHoverDots(items),
        @ce.get_nearest(@ci.dots()),
      ),
      @ce.on_mouse_leave(OnHoverDots([])),
    ],
    [
      @chart.x_labels(attrs=[@ca.ints, @ca.with_grid]),
      @chart.y_labels(attrs=[@ca.with_grid]),
      @chart.x_axis(),
      @chart.y_axis(attrs=[@ca.no_arrow]),
      @chart.series(data, d => d.month, [
        @chart.interpolated(
          d => d.revenue,
          attrs=[@ca.monotone, @ca.width(2)],
          dots=[@ca.circle, @ca.size(8)],
        )
        |> @chart.named("Revenue")
        |> @chart.amongst(model.hovering_dots, _ => [@ca.highlight(0.5)]),
        @chart.interpolated(
          d => d.costs,
          attrs=[@ca.monotone, @ca.dashed([4, 4])],
          dots=[@ca.diamond],
        )
        |> @chart.named("Costs")
        |> @chart.amongst(model.hovering_dots, _ => [@ca.highlight(0.5)]),
      ]),
      @chart.legends_at(@ca.min, @ca.max, attrs=[
        @ca.move_down(5),
        @ca.move_right(10),
      ]),
      @chart.each(model.hovering_dots, (_, item) => {
        [@chart.tooltip(item, attrs=[@ca.on_top])]
      }),
    ],
  )
}

///|
fn bar_chart(model : Model) -> @vd.Node[Msg] {
  @chart.chart(
    attrs=[
      @ca.height(300),
      @ca.width(500),
      @ca.margin(top=20, bottom=30, left=40, right=20),
      @ce.on_mouse_move(
        items => OnHoverBins(items),
        @ce.get_nearest(@ci.bins()),
      ),
      @ce.on_mouse_leave(OnHoverBins([])),
    ],
    [
      @chart.y_labels(attrs=[@ca.with_grid]),
      @chart.bin_labels(d => "M\{d.month.to_int()}", attrs=[@ca.move_down(18)]),
      @chart.bars(
        data,
        [
          @chart.bar(d => d.revenue, attrs=[@ca.round_top(0.2)])
          |> @chart.named("Revenue"),
          @chart.bar(d => d.costs, attrs=[
            @ca.color(@ca.turquoise),
            @ca.striped([]),
          ])
          |> @chart.named("Costs"),
        ],
        attrs=[@ca.bin_margin(0.15)],
      ),
      @chart.bar_labels(attrs=[
        @ca.move_down(12),
        @ca.color("white"),
        @ca.font_size(10),
      ]),
      @chart.legends_at(@ca.min, @ca.max, attrs=[
        @ca.move_down(5),
        @ca.move_right(10),
      ]),
      @chart.each(model.hovering_bins, (_, item) => [@chart.tooltip(item)]),
    ],
  )
}

///|
fn view(model : Model) -> @vd.Node[Msg] {
  let section = (title : String, chart : @vd.Node[Msg]) => {
    @h.div(
      attrs=[@ha.style("width", "500px"), @ha.style("margin", "20px 40px 60px")],
      [@h.h2([@h.text(title)]), chart],
    )
  }
  @h.div([
    @h.h1([@h.text("elm-charts on MoonBit + rabbita")]),
    section("Line chart (hover the dots)", line_chart(model)),
    section("Bar chart (hover the bins)", bar_chart(model)),
  ])
}

///|
fn main {
  let model = { hovering_dots: [], hovering_bins: [], }
  @rabbita.elmish(
    model~,
    update=(model, msg, _emit) => (update(model, msg), @cmd.none),
    view=(model, emit) => view(model).to_rabbita(emit),
  ).mount("app")
}
