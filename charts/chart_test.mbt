///|
#derive(Eq, Debug)
struct Datum {
  x : Double
  y : Double
  z : Double
}

///|
let data : Array[Datum] = [
  { x: 1, y: 2, z: 3, },
  { x: 2, y: 3, z: 1, },
  { x: 3, y: 1, z: 4, },
  { x: 4, y: 4, z: 2, },
]

///|
/// One tag per line, to make snapshots reviewable.
fn pretty(node : @vd.Node[Unit]) -> String {
  node.to_string().replace_all(old="><", new=">\n<")
}

///|
test "line chart" {
  let chart = @charts.chart(attrs=[@ca.height(300), @ca.width(300)], [
    @charts.series(data, d => d.x, [@charts.interpolated(d => d.y)]),
  ])
  inspect(
    pretty(chart),
    content=(
      #|<div class="elm-charts__container" style="position: relative">
      #|<div class="elm-charts__container-inner" style="width: 100%; height: 100%">
      #|<svg viewBox="0 0 300 300" style="display: block; overflow: visible">
      #|<defs>
      #|<clipPath id="elm-charts__id_300_1_4_0_0_300_0_4_0_0">
      #|<rect x="0" y="0" width="300" height="300" fill="transparent"/>
      #|</clipPath>
      #|</defs>
      #|<g class="elm-charts__grid">
      #|<g class="elm-charts__x-grid"/>
      #|<g class="elm-charts__y-grid"/>
      #|</g>
      #|<g class="elm-charts__dot-series">
      #|<g class="elm-charts__series">
      #|<g class="elm-charts__interpolation-sections">
      #|<path fill="transparent" stroke="#7b4dff" stroke-dasharray="" stroke-width="1" d="M0 150 L0 150 L100 75 L200 225 L300 0" clip-path="url(#elm-charts__id_300_1_4_0_0_300_0_4_0_0)" class="elm-charts__interpolation-section"/>
      #|</g>
      #|<g class="elm-charts__dots">
      #|</g>
      #|</g>
      #|</g>
      #|<rect x="0" y="0" width="300" height="300" fill="transparent"/>
      #|</svg>
      #|</div>
      #|</div>
    ),
  )
}

///|
test "monotone line chart with dots, axes, ticks and labels" {
  let chart = @charts.chart(
    attrs=[
      @ca.height(200),
      @ca.width(400),
      @ca.margin(top=10, bottom=20, left=30, right=10),
    ],
    [
      @charts.x_axis(),
      @charts.y_axis(attrs=[@ca.no_arrow]),
      @charts.x_ticks(attrs=[@ca.amount(4), @ca.ints]),
      @charts.y_labels(attrs=[@ca.with_grid, @ca.format(y => "\{y}%")]),
      @charts.series(data, d => d.x, [
        @charts.interpolated(d => d.y, attrs=[@ca.monotone], dots=[@ca.circle])
        |> @charts.named("Y"),
      ]),
    ],
  )
  inspect(
    pretty(chart),
    content=(
      #|<div class="elm-charts__container" style="position: relative">
      #|<div class="elm-charts__container-inner" style="width: 100%; height: 100%">
      #|<svg viewBox="0 0 400 200" style="display: block; overflow: visible">
      #|<defs>
      #|<clipPath id="elm-charts__id_400_1_4_30_10_200_0_4_10_20">
      #|<rect x="30" y="10" width="360" height="170" fill="transparent"/>
      #|</clipPath>
      #|</defs>
      #|<g class="elm-charts__grid">
      #|<g class="elm-charts__x-grid">
      #|<path fill="transparent" stroke="#EFF2FA" stroke-width="1" stroke-opacity="1" stroke-dasharray="" d="M150 180 L150 10" class="elm-charts__line"/>
      #|<path fill="transparent" stroke="#EFF2FA" stroke-width="1" stroke-opacity="1" stroke-dasharray="" d="M270 180 L270 10" class="elm-charts__line"/>
      #|<path fill="transparent" stroke="#EFF2FA" stroke-width="1" stroke-opacity="1" stroke-dasharray="" d="M390 180 L390 10" class="elm-charts__line"/>
      #|</g>
      #|<g class="elm-charts__y-grid">
      #|<path fill="transparent" stroke="#EFF2FA" stroke-width="1" stroke-opacity="1" stroke-dasharray="" d="M30 137.5 L390 137.5" class="elm-charts__line"/>
      #|<path fill="transparent" stroke="#EFF2FA" stroke-width="1" stroke-opacity="1" stroke-dasharray="" d="M30 95 L390 95" class="elm-charts__line"/>
      #|<path fill="transparent" stroke="#EFF2FA" stroke-width="1" stroke-opacity="1" stroke-dasharray="" d="M30 52.5 L390 52.5" class="elm-charts__line"/>
      #|<path fill="transparent" stroke="#EFF2FA" stroke-width="1" stroke-opacity="1" stroke-dasharray="" d="M30 10 L390 10" class="elm-charts__line"/>
      #|</g>
      #|</g>
      #|<g class="elm-charts__x-axis">
      #|<path fill="transparent" stroke="rgb(210, 210, 210)" stroke-width="1" stroke-opacity="1" stroke-dasharray="" d="M30 180 L390 180" class="elm-charts__line"/>
      #|<g transform="translate(390,180) rotate(0)" class="elm-charts__arrow">
      #|<polygon fill="rgb(210, 210, 210)" points="0,0 7,4 0, 8" transform="rotate(0) translate(0 -4) "/>
      #|</g>
      #|</g>
      #|<g class="elm-charts__y-axis">
      #|<path fill="transparent" stroke="rgb(210, 210, 210)" stroke-width="1" stroke-opacity="1" stroke-dasharray="" d="M30 180 L30 10" class="elm-charts__line"/>
      #|</g>
      #|<g class="elm-charts__x-ticks">
      #|<line stroke="rgb(210, 210, 210)" stroke-width="1" x1="30" x2="30" y1="180" y2="185" class="elm-charts__tick"/>
      #|<line stroke="rgb(210, 210, 210)" stroke-width="1" x1="150" x2="150" y1="180" y2="185" class="elm-charts__tick"/>
      #|<line stroke="rgb(210, 210, 210)" stroke-width="1" x1="270" x2="270" y1="180" y2="185" class="elm-charts__tick"/>
      #|<line stroke="rgb(210, 210, 210)" stroke-width="1" x1="390" x2="390" y1="180" y2="185" class="elm-charts__tick"/>
      #|</g>
      #|<g class="elm-charts__y-labels">
      #|<text stroke="white" stroke-width="0" fill="#808BAB" transform="translate(20,183) rotate(0)" class="elm-charts__label" style="pointer-events: none;  text-anchor: end; ">
      #|<tspan>0%</tspan>
      #|</text>
      #|<text stroke="white" stroke-width="0" fill="#808BAB" transform="translate(20,140.5) rotate(0)" class="elm-charts__label" style="pointer-events: none;  text-anchor: end; ">
      #|<tspan>1%</tspan>
      #|</text>
      #|<text stroke="white" stroke-width="0" fill="#808BAB" transform="translate(20,98) rotate(0)" class="elm-charts__label" style="pointer-events: none;  text-anchor: end; ">
      #|<tspan>2%</tspan>
      #|</text>
      #|<text stroke="white" stroke-width="0" fill="#808BAB" transform="translate(20,55.5) rotate(0)" class="elm-charts__label" style="pointer-events: none;  text-anchor: end; ">
      #|<tspan>3%</tspan>
      #|</text>
      #|<text stroke="white" stroke-width="0" fill="#808BAB" transform="translate(20,13) rotate(0)" class="elm-charts__label" style="pointer-events: none;  text-anchor: end; ">
      #|<tspan>4%</tspan>
      #|</text>
      #|</g>
      #|<g class="elm-charts__dot-series">
      #|<g class="elm-charts__series">
      #|<g class="elm-charts__interpolation-sections">
      #|<path fill="transparent" stroke="#7b4dff" stroke-dasharray="" stroke-width="1" d="M30 95 L30 95 C70 73.75,110.00000000000001 52.5,150 52.5 C190.00000000000003 52.5,230 137.5,270 137.5 C310 137.5,350 10,390 10 L390 10" clip-path="url(#elm-charts__id_400_1_4_30_10_200_0_4_10_20)" class="elm-charts__interpolation-section"/>
      #|</g>
      #|<g class="elm-charts__dots">
      #|<circle cx="30" cy="95" r="3.4641016151377544" stroke="#7b4dff" stroke-width="0" stroke-opacity="1" fill-opacity="1" fill="#7b4dff" class="elm-charts__dot"/>
      #|<circle cx="150" cy="52.5" r="3.4641016151377544" stroke="#7b4dff" stroke-width="0" stroke-opacity="1" fill-opacity="1" fill="#7b4dff" class="elm-charts__dot"/>
      #|<circle cx="270" cy="137.5" r="3.4641016151377544" stroke="#7b4dff" stroke-width="0" stroke-opacity="1" fill-opacity="1" fill="#7b4dff" class="elm-charts__dot"/>
      #|<circle cx="390" cy="10" r="3.4641016151377544" stroke="#7b4dff" stroke-width="0" stroke-opacity="1" fill-opacity="1" fill="#7b4dff" class="elm-charts__dot"/>
      #|</g>
      #|</g>
      #|</g>
      #|<rect x="30" y="10" width="360" height="170" fill="transparent"/>
      #|</svg>
      #|</div>
      #|</div>
    ),
  )
}

///|
test "bar chart" {
  let chart = @charts.chart(attrs=[@ca.height(200), @ca.width(300)], [
    @charts.y_labels(attrs=[@ca.amount(3)]),
    @charts.bars(
      data,
      [
        @charts.bar(d => d.y),
        @charts.bar(d => d.z, attrs=[@ca.color(@ca.blue), @ca.striped([])]),
      ],
      attrs=[@ca.round_top(0.5), @ca.bin_margin(0.2)],
    ),
    @charts.bin_labels(d => "#\{d.x.to_int()}"),
    @charts.legends_at(@ca.min, @ca.max),
  ])
  inspect(
    pretty(chart),
    content=(
      #|<div class="elm-charts__container" style="position: relative">
      #|<div class="elm-charts__container-inner" style="width: 100%; height: 100%">
      #|<svg viewBox="0 0 300 200" style="display: block; overflow: visible">
      #|<defs>
      #|<clipPath id="elm-charts__id_300_0-5_4-5_0_0_200_0_4_0_0">
      #|<rect x="0" y="0" width="300" height="200" fill="transparent"/>
      #|</clipPath>
      #|</defs>
      #|<g class="elm-charts__grid">
      #|<g class="elm-charts__x-grid"/>
      #|<g class="elm-charts__y-grid"/>
      #|</g>
      #|<g class="elm-charts__y-labels">
      #|<text stroke="white" stroke-width="0" fill="#808BAB" transform="translate(-10,203) rotate(0)" class="elm-charts__label" style="pointer-events: none;  text-anchor: end; ">
      #|<tspan>0</tspan>
      #|</text>
      #|<text stroke="white" stroke-width="0" fill="#808BAB" transform="translate(-10,153) rotate(0)" class="elm-charts__label" style="pointer-events: none;  text-anchor: end; ">
      #|<tspan>1</tspan>
      #|</text>
      #|<text stroke="white" stroke-width="0" fill="#808BAB" transform="translate(-10,103) rotate(0)" class="elm-charts__label" style="pointer-events: none;  text-anchor: end; ">
      #|<tspan>2</tspan>
      #|</text>
      #|<text stroke="white" stroke-width="0" fill="#808BAB" transform="translate(-10,53) rotate(0)" class="elm-charts__label" style="pointer-events: none;  text-anchor: end; ">
      #|<tspan>3</tspan>
      #|</text>
      #|<text stroke="white" stroke-width="0" fill="#808BAB" transform="translate(-10,3) rotate(0)" class="elm-charts__label" style="pointer-events: none;  text-anchor: end; ">
      #|<tspan>4</tspan>
      #|</text>
      #|</g>
      #|<g class="elm-charts__bar-series">
      #|<g class="elm-charts__series">
      #|<path fill="#7b4dff" fill-opacity="1" stroke="#7b4dff" stroke-width="0" stroke-opacity="1" d="M14.999999999999996 200 L14.999999999999996 105.15625 A 5.156249999999998 5.156249999999998 -45 0 1 20.156249999999996 100 L30.468749999999993 100 A 5.156249999999998 5.156249999999998 -45 0 1 35.62499999999999 105.15625 L35.62499999999999 200 L14.999999999999996 200" clip-path="url(#elm-charts__id_300_0-5_4-5_0_0_200_0_4_0_0)" class="elm-charts__bar"/>
      #|<path fill="#7b4dff" fill-opacity="1" stroke="#7b4dff" stroke-width="0" stroke-opacity="1" d="M90 200 L90 55.15624999999999 A 5.156249999999998 5.156249999999998 -45 0 1 95.15624999999999 50 L105.46875 50 A 5.156249999999998 5.156249999999998 -45 0 1 110.62499999999999 55.15624999999999 L110.62499999999999 200 L90 200" clip-path="url(#elm-charts__id_300_0-5_4-5_0_0_200_0_4_0_0)" class="elm-charts__bar"/>
      #|<path fill="#7b4dff" fill-opacity="1" stroke="#7b4dff" stroke-width="0" stroke-opacity="1" d="M165 200 L165 155.15625 A 5.156249999999998 5.156249999999998 -45 0 1 170.15625000000003 150 L180.46875 150 A 5.156249999999998 5.156249999999998 -45 0 1 185.625 155.15625 L185.625 200 L165 200" clip-path="url(#elm-charts__id_300_0-5_4-5_0_0_200_0_4_0_0)" class="elm-charts__bar"/>
      #|<path fill="#7b4dff" fill-opacity="1" stroke="#7b4dff" stroke-width="0" stroke-opacity="1" d="M240 200 L240 5.156249999999996 A 5.156249999999998 5.156249999999998 -45 0 1 245.15625000000003 0 L255.46875 0 A 5.156249999999998 5.156249999999998 -45 0 1 260.625 5.156249999999996 L260.625 200 L240 200" clip-path="url(#elm-charts__id_300_0-5_4-5_0_0_200_0_4_0_0)" class="elm-charts__bar"/>
      #|</g>
      #|<g class="elm-charts__series">
      #|<g class="elm-charts__bar-with-pattern">
      #|<defs>
      #|<pattern id="elm-charts__pattern-striped-#12A5ED-3-4-45" patternUnits="userSpaceOnUse" width="4" height="4" patternTransform="rotate(45)">
      #|<line x1="0" y="0" x2="0" y2="4" stroke="#12A5ED" stroke-width="3"/>
      #|</pattern>
      #|</defs>
      #|<path fill="url(#elm-charts__pattern-striped-#12A5ED-3-4-45)" fill-opacity="1" stroke="#12A5ED" stroke-width="0" stroke-opacity="1" d="M39.37499999999999 200 L39.37499999999999 55.15624999999999 A 5.156249999999998 5.156249999999998 -45 0 1 44.53125 50 L54.84374999999998 50 A 5.156249999999998 5.156249999999998 -45 0 1 59.999999999999986 55.15624999999999 L59.999999999999986 200 L39.37499999999999 200" clip-path="url(#elm-charts__id_300_0-5_4-5_0_0_200_0_4_0_0)" class="elm-charts__bar"/>
      #|</g>
      #|<g class="elm-charts__bar-with-pattern">
      #|<defs>
      #|<pattern id="elm-charts__pattern-striped-#12A5ED-3-4-45" patternUnits="userSpaceOnUse" width="4" height="4" patternTransform="rotate(45)">
      #|<line x1="0" y="0" x2="0" y2="4" stroke="#12A5ED" stroke-width="3"/>
      #|</pattern>
      #|</defs>
      #|<path fill="url(#elm-charts__pattern-striped-#12A5ED-3-4-45)" fill-opacity="1" stroke="#12A5ED" stroke-width="0" stroke-opacity="1" d="M114.375 200 L114.375 155.15625 A 5.156249999999998 5.156249999999998 -45 0 1 119.53125 150 L129.84374999999997 150 A 5.156249999999998 5.156249999999998 -45 0 1 135 155.15625 L135 200 L114.375 200" clip-path="url(#elm-charts__id_300_0-5_4-5_0_0_200_0_4_0_0)" class="elm-charts__bar"/>
      #|</g>
      #|<g class="elm-charts__bar-with-pattern">
      #|<defs>
      #|<pattern id="elm-charts__pattern-striped-#12A5ED-3-4-45" patternUnits="userSpaceOnUse" width="4" height="4" patternTransform="rotate(45)">
      #|<line x1="0" y="0" x2="0" y2="4" stroke="#12A5ED" stroke-width="3"/>
      #|</pattern>
      #|</defs>
      #|<path fill="url(#elm-charts__pattern-striped-#12A5ED-3-4-45)" fill-opacity="1" stroke="#12A5ED" stroke-width="0" stroke-opacity="1" d="M189.37500000000003 200 L189.37500000000003 5.156249999999996 A 5.156249999999998 5.156249999999998 -45 0 1 194.53125000000003 0 L204.84375 0 A 5.156249999999998 5.156249999999998 -45 0 1 210.00000000000003 5.156249999999996 L210.00000000000003 200 L189.37500000000003 200" clip-path="url(#elm-charts__id_300_0-5_4-5_0_0_200_0_4_0_0)" class="elm-charts__bar"/>
      #|</g>
      #|<g class="elm-charts__bar-with-pattern">
      #|<defs>
      #|<pattern id="elm-charts__pattern-striped-#12A5ED-3-4-45" patternUnits="userSpaceOnUse" width="4" height="4" patternTransform="rotate(45)">
      #|<line x1="0" y="0" x2="0" y2="4" stroke="#12A5ED" stroke-width="3"/>
      #|</pattern>
      #|</defs>
      #|<path fill="url(#elm-charts__pattern-striped-#12A5ED-3-4-45)" fill-opacity="1" stroke="#12A5ED" stroke-width="0" stroke-opacity="1" d="M264.375 200 L264.375 105.15625000000001 A 5.156250000000007 5.156250000000007 -45 0 1 269.53125 100 L279.84375000000006 100 A 5.156250000000007 5.156250000000007 -45 0 1 285.00000000000006 105.15625000000001 L285.00000000000006 200 L264.375 200" clip-path="url(#elm-charts__id_300_0-5_4-5_0_0_200_0_4_0_0)" class="elm-charts__bar"/>
      #|</g>
      #|</g>
      #|</g>
      #|<text stroke="white" stroke-width="0" fill="#808BAB" transform="translate(37.49999999999999,200) rotate(0)" class="elm-charts__label" style="pointer-events: none;  text-anchor: middle; ">
      #|<tspan>#1</tspan>
      #|</text>
      #|<text stroke="white" stroke-width="0" fill="#808BAB" transform="translate(112.5,200) rotate(0)" class="elm-charts__label" style="pointer-events: none;  text-anchor: middle; ">
      #|<tspan>#2</tspan>
      #|</text>
      #|<text stroke="white" stroke-width="0" fill="#808BAB" transform="translate(187.5,200) rotate(0)" class="elm-charts__label" style="pointer-events: none;  text-anchor: middle; ">
      #|<tspan>#3</tspan>
      #|</text>
      #|<text stroke="white" stroke-width="0" fill="#808BAB" transform="translate(262.5,200) rotate(0)" class="elm-charts__label" style="pointer-events: none;  text-anchor: middle; ">
      #|<tspan>#4</tspan>
      #|</text>
      #|<rect x="0" y="0" width="300" height="200" fill="transparent"/>
      #|</svg>
      #|<div class="elm-charts__legends" style="left: 0%; top: 0%; margin-right: -400px; position: absolute; transform: translate(-0%, 0%); display: flex; align-items: center; background: ; border-color: ; border-width: 0px; border-style: solid">
      #|<style> .elm-charts__legends .elm-charts__legend {
      #|              margin-right:10px;
      #|            }
      #|
      #|            .elm-charts__legends .elm-charts__legend:last-child {
      #|              margin-right: 0px;
      #|            }
      #|        </style>
      #|<div class="elm-charts__legend" style="display: flex; align-items: center">
      #|<svg width="10" height="10">
      #|<path fill="#7b4dff" fill-opacity="1" stroke="#7b4dff" stroke-width="0" stroke-opacity="1" d="M2.5 10 A 2.5 2.5 -45 0 1 0 7.5 L0 2.5 A 2.5 2.5 -45 0 1 2.5 0 L7.5 0 A 2.5 2.5 -45 0 1 10 2.5 L10 7.5 A 2.5 2.5 -45 0 1 7.5 10 L2.5 10" clip-path="url(#elm-charts__id_10_0_10_0_0_10_0_10_0_0)" class="elm-charts__bar"/>
      #|</svg>
      #|<div class="elm-charts__legend__label" style="margin-left: 10px">Property #1</div>
      #|</div>
      #|<div class="elm-charts__legend" style="display: flex; align-items: center">
      #|<svg width="10" height="10">
      #|<g class="elm-charts__bar-with-pattern">
      #|<defs>
      #|<pattern id="elm-charts__pattern-striped-#12A5ED-3-4-45" patternUnits="userSpaceOnUse" width="4" height="4" patternTransform="rotate(45)">
      #|<line x1="0" y="0" x2="0" y2="4" stroke="#12A5ED" stroke-width="3"/>
      #|</pattern>
      #|</defs>
      #|<path fill="url(#elm-charts__pattern-striped-#12A5ED-3-4-45)" fill-opacity="1" stroke="#12A5ED" stroke-width="0" stroke-opacity="1" d="M2.5 10 A 2.5 2.5 -45 0 1 0 7.5 L0 2.5 A 2.5 2.5 -45 0 1 2.5 0 L7.5 0 A 2.5 2.5 -45 0 1 10 2.5 L10 7.5 A 2.5 2.5 -45 0 1 7.5 10 L2.5 10" clip-path="url(#elm-charts__id_10_0_10_0_0_10_0_10_0_0)" class="elm-charts__bar"/>
      #|</g>
      #|</svg>
      #|<div class="elm-charts__legend__label" style="margin-left: 10px">Property #2</div>
      #|</div>
      #|</div>
      #|</div>
      #|</div>
    ),
  )
}

///|
test "stacked bars" {
  let chart = @charts.chart(attrs=[@ca.height(100), @ca.width(100)], [
    @charts.bars(data[:2].to_owned(), [
      @charts.stacked([@charts.bar(d => d.y), @charts.bar(d => d.z)]),
    ]),
    @charts.bar_labels(),
  ])
  inspect(
    pretty(chart),
    content=(
      #|<div class="elm-charts__container" style="position: relative">
      #|<div class="elm-charts__container-inner" style="width: 100%; height: 100%">
      #|<svg viewBox="0 0 100 100" style="display: block; overflow: visible">
      #|<defs>
      #|<clipPath id="elm-charts__id_100_0-5_2-5_0_0_100_0_5_0_0">
      #|<rect x="0" y="0" width="100" height="100" fill="transparent"/>
      #|</clipPath>
      #|</defs>
      #|<g class="elm-charts__grid">
      #|<g class="elm-charts__x-grid"/>
      #|<g class="elm-charts__y-grid"/>
      #|</g>
      #|<g class="elm-charts__bar-series">
      #|<g class="elm-charts__series">
      #|<path fill="#7b4dff" fill-opacity="1" stroke="#7b4dff" stroke-width="0" stroke-opacity="1" d="M4.999999999999999 40 L4.999999999999999 0 L44.99999999999999 0 L44.99999999999999 40 L4.999999999999999 40" clip-path="url(#elm-charts__id_100_0-5_2-5_0_0_100_0_5_0_0)" class="elm-charts__bar"/>
      #|<path fill="#7b4dff" fill-opacity="1" stroke="#7b4dff" stroke-width="0" stroke-opacity="1" d="M55.00000000000001 80 L55.00000000000001 20 L95.00000000000001 20 L95.00000000000001 80 L55.00000000000001 80" clip-path="url(#elm-charts__id_100_0-5_2-5_0_0_100_0_5_0_0)" class="elm-charts__bar"/>
      #|</g>
      #|<g class="elm-charts__series">
      #|<path fill="#ea60df" fill-opacity="1" stroke="#ea60df" stroke-width="0" stroke-opacity="1" d="M4.999999999999999 100 L4.999999999999999 40 L44.99999999999999 40 L44.99999999999999 100 L4.999999999999999 100" clip-path="url(#elm-charts__id_100_0-5_2-5_0_0_100_0_5_0_0)" class="elm-charts__bar"/>
      #|<path fill="#ea60df" fill-opacity="1" stroke="#ea60df" stroke-width="0" stroke-opacity="1" d="M55.00000000000001 100 L55.00000000000001 80 L95.00000000000001 80 L95.00000000000001 100 L55.00000000000001 100" clip-path="url(#elm-charts__id_100_0-5_2-5_0_0_100_0_5_0_0)" class="elm-charts__bar"/>
      #|</g>
      #|</g>
      #|<text stroke="white" stroke-width="0" fill="#808BAB" transform="translate(25,0) rotate(0)" class="elm-charts__label" style="pointer-events: none;  text-anchor: middle; ">
      #|<tspan>2</tspan>
      #|</text>
      #|<text stroke="white" stroke-width="0" fill="#808BAB" transform="translate(75,20) rotate(0)" class="elm-charts__label" style="pointer-events: none;  text-anchor: middle; ">
      #|<tspan>3</tspan>
      #|</text>
      #|<text stroke="white" stroke-width="0" fill="#808BAB" transform="translate(25,40) rotate(0)" class="elm-charts__label" style="pointer-events: none;  text-anchor: middle; ">
      #|<tspan>3</tspan>
      #|</text>
      #|<text stroke="white" stroke-width="0" fill="#808BAB" transform="translate(75,80) rotate(0)" class="elm-charts__label" style="pointer-events: none;  text-anchor: middle; ">
      #|<tspan>1</tspan>
      #|</text>
      #|<rect x="0" y="0" width="100" height="100" fill="transparent"/>
      #|</svg>
      #|</div>
      #|</div>
    ),
  )
}

///|
test "scatter chart" {
  let chart = @charts.chart(
    attrs=[@ca.height(100), @ca.width(100), @ca.padding(top=5, right=5)],
    [
      @charts.series(data, d => d.x, [
        @charts.scatter(d => d.y, attrs=[@ca.square, @ca.size(4)]),
        @charts.scatter(d => d.z, attrs=[@ca.triangle, @ca.highlight(0.5)])
        |> @charts.variation((i, _) => {
          if i == 0 {
            [@ca.color(@ca.red)]
          } else {
            []
          }
        }),
      ]),
    ],
  )
  inspect(
    pretty(chart),
    content=(
      #|<div class="elm-charts__container" style="position: relative">
      #|<div class="elm-charts__container-inner" style="width: 100%; height: 100%">
      #|<svg viewBox="0 0 100 100" style="display: block; overflow: visible">
      #|<defs>
      #|<clipPath id="elm-charts__id_100_1_4-157894736842105_0_0_100_0_4-2105263157894735_0_0">
      #|<rect x="0" y="0" width="100" height="100" fill="transparent"/>
      #|</clipPath>
      #|</defs>
      #|<g class="elm-charts__grid">
      #|<g class="elm-charts__x-grid"/>
      #|<g class="elm-charts__y-grid"/>
      #|</g>
      #|<g class="elm-charts__dot-series">
      #|<g class="elm-charts__series">
      #|<g class="elm-charts__dots">
      #|<rect x="-2.5066282746310002" y="49.993371725369" width="5.0132565492620005" height="5.0132565492620005" stroke="#7b4dff" stroke-width="0" stroke-opacity="1" fill-opacity="1" fill="#7b4dff" class="elm-charts__dot"/>
      #|<rect x="29.160038392035666" y="26.243371725368995" width="5.0132565492620005" height="5.0132565492620005" stroke="#7b4dff" stroke-width="0" stroke-opacity="1" fill-opacity="1" fill="#7b4dff" class="elm-charts__dot"/>
      #|<rect x="60.82670505870234" y="73.743371725369" width="5.0132565492620005" height="5.0132565492620005" stroke="#7b4dff" stroke-width="0" stroke-opacity="1" fill-opacity="1" fill="#7b4dff" class="elm-charts__dot"/>
      #|<rect x="92.493371725369" y="2.4933717253689944" width="5.0132565492620005" height="5.0132565492620005" stroke="#7b4dff" stroke-width="0" stroke-opacity="1" fill-opacity="1" fill="#7b4dff" class="elm-charts__dot"/>
      #|</g>
      #|</g>
      #|<g class="elm-charts__series">
      #|<g class="elm-charts__dots">
      #|<g class="elm-charts__dot-container">
      #|<path d="M0 18.3629052516456 l-8.995487923590836 15.580642122531591 h17.990975847181673 z" stroke="#F5325B" stroke-width="5" stroke-opacity="0.5" fill="transparent" class="elm-charts__dot-highlight"/>
      #|<path d="M0 23.3629052516456 l-4.665360904668643 8.080642122531591 h9.330721809337286 z" stroke="#ea60df" stroke-width="0" stroke-opacity="1" fill-opacity="1" fill="#F5325B" class="elm-charts__dot"/>
      #|</g>
      #|<g class="elm-charts__dot-container">
      #|<path d="M31.666666666666668 65.8629052516456 l-8.995487923590836 15.580642122531591 h17.990975847181673 z" stroke="#ea60df" stroke-width="5" stroke-opacity="0.5" fill="transparent" class="elm-charts__dot-highlight"/>
      #|<path d="M31.666666666666668 70.8629052516456 l-4.665360904668643 8.080642122531591 h9.330721809337286 z" stroke="#ea60df" stroke-width="0" stroke-opacity="1" fill-opacity="1" fill="#ea60df" class="elm-charts__dot"/>
      #|</g>
      #|<g class="elm-charts__dot-container">
      #|<path d="M63.333333333333336 -5.3870947483544 l-8.995487923590836 15.580642122531591 h17.990975847181673 z" stroke="#ea60df" stroke-width="5" stroke-opacity="0.5" fill="transparent" class="elm-charts__dot-highlight"/>
      #|<path d="M63.333333333333336 -0.38709474835440005 l-4.665360904668643 8.080642122531591 h9.330721809337286 z" stroke="#ea60df" stroke-width="0" stroke-opacity="1" fill-opacity="1" fill="#ea60df" class="elm-charts__dot"/>
      #|</g>
      #|<g class="elm-charts__dot-container">
      #|<path d="M95 42.11290525164561 l-8.995487923590836 15.580642122531591 h17.990975847181673 z" stroke="#ea60df" stroke-width="5" stroke-opacity="0.5" fill="transparent" class="elm-charts__dot-highlight"/>
      #|<path d="M95 47.11290525164561 l-4.665360904668643 8.080642122531591 h9.330721809337286 z" stroke="#ea60df" stroke-width="0" stroke-opacity="1" fill-opacity="1" fill="#ea60df" class="elm-charts__dot"/>
      #|</g>
      #|</g>
      #|</g>
      #|</g>
      #|<rect x="0" y="0" width="100" height="100" fill="transparent"/>
      #|</svg>
      #|</div>
      #|</div>
    ),
  )
}

///|
test "stepped and area" {
  let chart = @charts.chart(attrs=[@ca.height(100), @ca.width(100)], [
    @charts.series(data[:3].to_owned(), d => d.x, [
      @charts.interpolated(d => d.y, attrs=[@ca.stepped, @ca.opacity(0.3)]),
    ]),
  ])
  inspect(
    pretty(chart),
    content=(
      #|<div class="elm-charts__container" style="position: relative">
      #|<div class="elm-charts__container-inner" style="width: 100%; height: 100%">
      #|<svg viewBox="0 0 100 100" style="display: block; overflow: visible">
      #|<defs>
      #|<clipPath id="elm-charts__id_100_1_3_0_0_100_0_3_0_0">
      #|<rect x="0" y="0" width="100" height="100" fill="transparent"/>
      #|</clipPath>
      #|</defs>
      #|<g class="elm-charts__grid">
      #|<g class="elm-charts__x-grid"/>
      #|<g class="elm-charts__y-grid"/>
      #|</g>
      #|<g class="elm-charts__dot-series">
      #|<g class="elm-charts__series">
      #|<g class="elm-charts__area-sections">
      #|<path fill="#7b4dff" fill-opacity="0.3" stroke-width="0" fill-rule="evenodd" d="M0 100 L0 33.333333333333336 L0 33.333333333333336 L50 33.333333333333336 L50 0 L50 0 L100 0 L100 66.66666666666667 M0 100 L0 100 L50 100 L50 100 L50 100 L100 100 L100 100 L100 66.66666666666667" clip-path="url(#elm-charts__id_100_1_3_0_0_100_0_3_0_0)" class="elm-charts__area-section"/>
      #|</g>
      #|<g class="elm-charts__interpolation-sections">
      #|<path fill="transparent" stroke="#7b4dff" stroke-dasharray="" stroke-width="1" d="M0 33.333333333333336 L0 33.333333333333336 L50 33.333333333333336 L50 0 L50 0 L100 0 L100 66.66666666666667" clip-path="url(#elm-charts__id_100_1_3_0_0_100_0_3_0_0)" class="elm-charts__interpolation-section"/>
      #|</g>
      #|<g class="elm-charts__dots">
      #|</g>
      #|</g>
      #|</g>
      #|<rect x="0" y="0" width="100" height="100" fill="transparent"/>
      #|</svg>
      #|</div>
      #|</div>
    ),
  )
}

///|
test "missing values break lines" {
  let chart : @vd.Node[Unit] = @charts.chart(
    attrs=[@ca.height(100), @ca.width(100)],
    [
      @charts.series(data, d => d.x, [
        @charts.interpolated_maybe(d => if d.x == 3 { None } else { Some(d.y) }),
      ]),
    ],
  )
  let paths = []
  for part in chart.to_string().split(" d=\"").drop(1) {
    paths.push(part.split("\"").next().unwrap().to_owned())
  }
  debug_inspect(
    paths,
    content=(
      #|["M0 50 L0 50 L33.333333333333336 25", "M100 0 L100 0"]
    ),
  )
}

///|
test "time labels" {
  // 2024-01-01 .. 2024-01-05 (UTC), in milliseconds
  let day = 86400000.0
  let start = 1704067200000.0
  let times = [start, start + day, start + 2 * day, start + 4 * day]
  let chart : @vd.Node[Unit] = @charts.chart(
    attrs=[@ca.height(100), @ca.width(400)],
    [
      @charts.x_labels(attrs=[@ca.times(@time.utc), @ca.amount(4)]),
      @charts.series(times, t => t, [@charts.scatter(_ => 1)]),
    ],
  )
  let labels = []
  let s = chart.to_string()
  for part in s.split("<tspan>") {
    match part.split("</tspan>").to_array() {
      [label, _, ..] => labels.push(label.to_owned())
      _ => ()
    }
  }
  debug_inspect(
    labels,
    content=(
      #|["2024", "1/3", "1/5"]
    ),
  )
}

///|
test "tooltip, label and line elements" {
  let chart = @charts.chart(attrs=[@ca.height(100), @ca.width(100)], [
    @charts.series(data, d => d.x, [@charts.scatter(d => d.y)]),
    @charts.each_dot((_, item) => {
      if @ci.get_data(item).x == 2 {
        [@charts.tooltip(item, attrs=[@ca.on_top])]
      } else {
        []
      }
    }),
    @charts.label_at(@ca.middle, @ca.max, attrs=[@ca.move_up(5)], [
      @s.text("Title"),
    ]),
    @charts.line(attrs=[@ca.x1(2), @ca.dashed([4, 2])]),
    @charts.rect(attrs=[@ca.x1(3), @ca.x2(4)]),
  ])
  inspect(
    pretty(chart),
    content=(
      #|<div class="elm-charts__container" style="position: relative">
      #|<div class="elm-charts__container-inner" style="width: 100%; height: 100%">
      #|<div class="elm-charts__tooltip-top" style="left: 33.333333333333336%; top: 9.53589838486225%; margin-right: -400px; position: absolute; transform: translate(-50%, -100%); padding: 5px 8px; background: white; border: 1px solid #D8D8D8; border-radius: 3px; pointer-events: none">
      #|<style>
      #|  .elm-charts__tooltip-top:before, .elm-charts__tooltip-top:after {
      #|    content: "";
      #|    position: absolute;
      #|    border-left: 5px solid transparent;
      #|    border-right: 5px solid transparent;
      #|    top: 100%;
      #|    left: 50%;
      #|    margin-left: -5px;
      #|  }
      #|
      #|  .elm-charts__tooltip-top:after {
      #|    border-top: 5px solid white;
      #|    margin-top: -1px;
      #|    z-index: 1;
      #|    height: 0px;
      #|  }
      #|
      #|  .elm-charts__tooltip-top:before {
      #|    border-top: 5px solid #D8D8D8;
      #|    height: 0px;
      #|  }
      #|  </style>
      #|<tr>
      #|<td style="color: #7b4dff; padding: 0; padding-right: 3px">Property #1:</td>
      #|<td style="text-align: right; padding: 0">3</td>
      #|</tr>
      #|</div>
      #|<svg viewBox="0 0 100 100" style="display: block; overflow: visible">
      #|<defs>
      #|<clipPath id="elm-charts__id_100_1_4_0_0_100_0_4_0_0">
      #|<rect x="0" y="0" width="100" height="100" fill="transparent"/>
      #|</clipPath>
      #|</defs>
      #|<g class="elm-charts__grid">
      #|<g class="elm-charts__x-grid"/>
      #|<g class="elm-charts__y-grid"/>
      #|</g>
      #|<g class="elm-charts__dot-series">
      #|<g class="elm-charts__series">
      #|<g class="elm-charts__dots">
      #|<circle cx="0" cy="50" r="3.4641016151377544" stroke="#7b4dff" stroke-width="0" stroke-opacity="1" fill-opacity="1" fill="#7b4dff" class="elm-charts__dot"/>
      #|<circle cx="33.333333333333336" cy="25" r="3.4641016151377544" stroke="#7b4dff" stroke-width="0" stroke-opacity="1" fill-opacity="1" fill="#7b4dff" class="elm-charts__dot"/>
      #|<circle cx="66.66666666666667" cy="75" r="3.4641016151377544" stroke="#7b4dff" stroke-width="0" stroke-opacity="1" fill-opacity="1" fill="#7b4dff" class="elm-charts__dot"/>
      #|<circle cx="100" cy="0" r="3.4641016151377544" stroke="#7b4dff" stroke-width="0" stroke-opacity="1" fill-opacity="1" fill="#7b4dff" class="elm-charts__dot"/>
      #|</g>
      #|</g>
      #|</g>
      #|<text stroke="white" stroke-width="0" fill="#808BAB" transform="translate(50,-5) rotate(0)" class="elm-charts__label" style="pointer-events: none;  text-anchor: middle; ">
      #|<tspan>Title</tspan>
      #|</text>
      #|<path fill="transparent" stroke="rgb(210, 210, 210)" stroke-width="1" stroke-opacity="1" stroke-dasharray="4 2" d="M33.333333333333336 100 L33.333333333333336 0" class="elm-charts__line"/>
      #|<path fill="rgba(210, 210, 210, 0.5)" fill-opacity="1" stroke="rgba(210, 210, 210, 1)" stroke-width="1" d="M66.66666666666667 100 L66.66666666666667 100 L100 100 L100 0 L66.66666666666667 0 L66.66666666666667 100" class="elm-charts__rect"/>
      #|<rect x="0" y="0" width="100" height="100" fill="transparent"/>
      #|</svg>
      #|</div>
      #|</div>
    ),
  )
}

///|
test "binned" {
  let bins = @charts.binned([1.0, 2.5, 2.9, 7.1], 2, x => x).map(b => {
    (b.bin, b.data)
  })
  debug_inspect(
    bins,
    content=(
      #|[(0, [1]), (2, [2.5, 2.9]), (4, []), (6, [7.1])]
    ),
  )
}

///|
test "chart_and_plane" {
  let (_, plane) : (@vd.Node[Unit], _) = @charts.chart_and_plane(
    attrs=[@ca.width(200), @ca.height(100), @ca.padding(left=10, right=10)],
    [@charts.series(data, d => d.x, [@charts.scatter(d => d.y)])],
  )
  debug_inspect(
    plane,
    content=(
      #|{
      #|  x: {
      #|    length: 200,
      #|    margin_min: 0,
      #|    margin_max: 0,
      #|    data_min: 1,
      #|    data_max: 4,
      #|    min: 0.8333333333333334,
      #|    max: 4.166666666666667,
      #|    flip: false,
      #|  },
      #|  y: {
      #|    length: 100,
      #|    margin_min: 0,
      #|    margin_max: 0,
      #|    data_min: 1,
      #|    data_max: 4,
      #|    min: 0,
      #|    max: 4,
      #|    flip: false,
      #|  },
      #|}
    ),
  )
}

///|
fn[Msg] find_handler(
  node : @vd.Node[Msg],
  name : String,
) -> ((@vd.Value) -> Msg?)? {
  match node {
    Element(attrs~, children~, ..) => {
      for attr in attrs {
        if attr is On(n, Normal(handler)) && n == name {
          return Some(handler)
        }
      }
      for child in children {
        if find_handler(child, name) is Some(h) {
          return Some(h)
        }
      }
      None
    }
    _ => None
  }
}

///|
enum Msg {
  Hover(Array[@ci.One[Datum, @ci.Dot]])
  Leave
  Coords(@ci.Point)
}

///|
test "events find the nearest dot" {
  let chart = @charts.chart(
    attrs=[
      @ca.height(100),
      @ca.width(300),
      @ce.on_mouse_move(items => Hover(items), @ce.get_nearest(@ci.dots())),
      @ce.on_mouse_leave(Leave),
      @ce.on_click(p => Coords(p), @ce.get_coords()),
    ],
    [@charts.series(data, d => d.x, [@charts.scatter(d => d.y)])],
  )
  // The container is rendered at its natural size at (10, 20) on the page.
  let event = (x : Double, y : Double) => {
    @vd.Value::from_json({
      "pageX": Json::number(10.0 + x),
      "pageY": Json::number(20.0 + y),
      "target": {
        "tagName": "circle",
        "parentElement": {
          "offsetWidth": 300,
          "offsetHeight": 100,
          "offsetLeft": 10,
          "offsetTop": 20,
          "scrollLeft": 0,
          "scrollTop": 0,
          "offsetParent": null,
        },
      },
    })
  }
  let mousemove = find_handler(chart, "mousemove").unwrap()
  // Close to the second datum: x = 2 is at 100px, y = 3 at 25px.
  guard mousemove(event(110, 30)) is Some(Hover(items)) else {
    fail("expected hover")
  }
  debug_inspect(
    items.map(@ci.get_data),
    content=(
      #|[{ x: 2, y: 3, z: 1 }]
    ),
  )
  guard find_handler(chart, "click").unwrap()(event(150, 50))
    is Some(Coords(point)) else {
    fail("expected coords")
  }
  debug_inspect(
    point,
    content=(
      #|{ x: 2.5, y: 2 }
    ),
  )
  guard find_handler(chart, "mouseleave").unwrap()(event(0, 0)) is Some(Leave) else {
    fail("expected leave")
  }
}

///|
test "binned groups data and bins compare structurally" {
  let bins = @charts.binned([1.0, 2.5, 7.0, 8.0], 5.0, x => x)
  debug_inspect(
    bins,
    content=(
      #|[{ bin: 0, data: [1, 2.5] }, { bin: 5, data: [7, 8] }]
    ),
  )
  assert_eq(bins, @charts.binned([1.0, 2.5, 7.0, 8.0], 5.0, x => x))
}
