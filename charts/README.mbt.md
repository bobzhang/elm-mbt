# bobzhang/charts

A MoonBit port of [terezka/elm-charts](https://github.com/terezka/elm-charts):
line, area, bar, scatter and stacked charts, with axes, ticks, labels,
legends and hover events. Charts are `@virtual_dom.Node[Msg]` values built
on [bobzhang/svg](https://mooncakes.io/docs/bobzhang/svg) and
[bobzhang/html](https://mooncakes.io/docs/bobzhang/html). Run them in a
browser with rabbita (`node.to_rabbita(emit)`) or render them to a string on
any backend.

Live demos: https://bobzhang.github.io/elm-mbt/charts_gallery.html

## Packages

| Elm module         | MoonBit package                       | Usual alias |
|--------------------|---------------------------------------|-------------|
| `Chart`            | `bobzhang/charts`                     | `@charts`   |
| `Chart.Attributes` | `bobzhang/charts/attributes`          | `@ca`       |
| `Chart.Events`     | `bobzhang/charts/events`              | `@ce`       |
| `Chart.Item`       | `bobzhang/charts/item`                | `@ci`       |
| `Chart.Svg`        | `bobzhang/charts/svg`                 | `@cs`       |

## Example

```mbt check
///|
struct Sale {
  month : Double
  revenue : Double
  costs : Double
}

///|
test "a line chart and a bar chart" {
  let sales : Array[Sale] = [
    { month: 1, revenue: 4.2, costs: 3.1, },
    { month: 2, revenue: 5.1, costs: 3.4, },
    { month: 3, revenue: 4.8, costs: 4.0, },
  ]
  let lines : @vd.Node[Unit] = @charts.chart(
    attrs=[@ca.width(300), @ca.height(200)],
    [
      @charts.x_labels(attrs=[@ca.ints]),
      @charts.y_labels(attrs=[@ca.with_grid]),
      @charts.series(sales, s => s.month, [
        @charts.interpolated(s => s.revenue, attrs=[@ca.monotone], dots=[
          @ca.circle,
        ])
        |> @charts.named("Revenue"),
        @charts.interpolated(s => s.costs, attrs=[@ca.dashed([4, 4])])
        |> @charts.named("Costs"),
      ]),
    ],
  )
  let bars : @vd.Node[Unit] = @charts.chart(
    attrs=[@ca.width(300), @ca.height(200)],
    [
      @charts.bin_labels((s : Sale) => s.month.to_string()),
      @charts.y_labels(),
      @charts.bars(sales, [
        @charts.bar(s => s.revenue, attrs=[@ca.round_top(0.2)]),
        @charts.bar(s => s.costs, attrs=[@ca.striped([])]),
      ]),
    ],
  )
  let svg = lines.to_string()
  assert_true(svg.contains("<svg viewBox=\"0 0 300 200\""))
  assert_true(bars.to_string().contains("elm-charts__bar"))
}
```

## Differences from Elm

- Elm's extensible-record attributes become traits (`HasColor`,
  `HasWidth`, ...) over `Attribute[C] = (C) -> C`, so `@ca.color` works on
  every configuration that has a color.
- Data comes first: `series(data, to_x, properties)` and
  `bars(data, properties, attrs?)`, which reads well with `|>`.
- Renamed where Elm names clash with MoonBit keywords or other functions:
  `x1_by`, `format_item`, `bin_margin`, `move_`, `break_`.
- `CA.area` is not ported: no chart configuration in elm-charts accepts it.
- HTML attributes on legends are `@virtual_dom.Attribute[Never]`, so they
  can't carry event handlers.
