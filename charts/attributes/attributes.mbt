// Port of elm-charts `Chart.Attributes`: attributes for editing elements in
// `Chart` and `Chart.Svg`.
//
// Elm-charts attributes work on extensible records, so one attribute like
// `color` edits any configuration with a `color` field. Here each field is
// a trait (`HasColor`, ...) implemented by every configuration which has the
// field, and `color` works for all of them:
//
//   @chart.bars([@chart.bar(d => d.y, attrs=[@ca.color(@ca.red)])], data)
//   @chart.x_axis(attrs=[@ca.color(@ca.red), @ca.no_arrow])

///|
pub using @helpers {type Attribute, type Never}

///|
pub using @coord {type Axis, type Position, type Plane, type Point}

///|
pub using @isvg {type Anchor, type Design, type Pattern, type Ellipsis}

///|
pub using @config {type Box}

// AXIS EDITS

///|
/// Change the lower bound of an axis, with one of `or_lower`, `or_higher`,
/// `exactly`, `less` or `more`:
///
///   @ca.lowest(-5, @ca.or_lower)  // min = -5 or lower (if data is lower)
///   @ca.lowest(2, @ca.exactly)    // min = 2
///   @ca.lowest(2, @ca.less)       // min = data min - 2
pub fn lowest(
  v : Double,
  edit : (Double, Double, Double) -> Double,
) -> Attribute[Axis] {
  b => { ..b, min: edit(v, b.min, b.data_min), }
}

///|
/// Same as `lowest`, but changes the upper bound.
pub fn highest(
  v : Double,
  edit : (Double, Double, Double) -> Double,
) -> Attribute[Axis] {
  b => { ..b, max: edit(v, b.max, b.data_max), }
}

///|
/// Reset the axis to fit the data bounds.
pub fn like_data(b : Axis) -> Axis {
  { ..b, min: b.data_min, max: b.data_max, }
}

///|
/// Set an axis to an exact window.
pub fn window(min : Double, max : Double) -> Attribute[Axis] {
  b => { ..b, min, max, }
}

///|
/// See `lowest`.
pub fn exactly(exact : Double, _real : Double, _data : Double) -> Double {
  exact
}

///|
/// See `lowest`.
pub fn or_lower(least : Double, real : Double, _data : Double) -> Double {
  if real > least {
    least
  } else {
    real
  }
}

///|
/// See `lowest`.
pub fn or_higher(most : Double, real : Double, _data : Double) -> Double {
  if real < most {
    most
  } else {
    real
  }
}

///|
/// See `lowest`.
pub fn more(v : Double, o : Double, _data : Double) -> Double {
  o + v
}

///|
/// See `lowest`.
pub fn less(v : Double, o : Double, _data : Double) -> Double {
  o - v
}

///|
/// Zoom with a certain percentage: `@ca.range([@ca.zoom(150)])`.
pub fn zoom(per : Double) -> Attribute[Axis] {
  axis => {
    let full = axis.max - axis.min
    let zoomed_full = full / (@helpers.fmax(1, per) / 100)
    let off = (full - zoomed_full) / 2
    { ..axis, min: axis.min + off, max: axis.max - off, }
  }
}

///|
/// Offset the entire range (Elm's `move`).
pub fn move_(v : Double) -> Attribute[Axis] {
  axis => { ..axis, min: axis.min + v, max: axis.max + v, }
}

///|
/// Add padding (in SVG units) to the range or domain.
pub fn pad(min_pad : Double, max_pad : Double) -> Attribute[Axis] {
  axis => {
    ..axis,
    min: axis.min - @coord.scale_cartesian(axis, min_pad),
    max: axis.max + @coord.scale_cartesian(axis, max_pad),
  }
}

///|
/// Center the range or domain at a certain point.
pub fn center_at(v : Double) -> Attribute[Axis] {
  axis => {
    let full = axis.max - axis.min
    { ..axis, min: v - full / 2, max: v + full / 2, }
  }
}

///|
/// The value within the axis closest to zero.
pub fn zero(b : Axis) -> Double {
  @helpers.clamp(b.min, b.max, 0)
}

///|
/// The middle value of the axis.
pub fn middle(b : Axis) -> Double {
  b.min + (b.max - b.min) / 2
}

///|
/// The value at a certain percentage of the length of the axis.
pub fn percent(per : Double) -> (Axis) -> Double {
  b => b.min + (b.max - b.min) * (per / 100)
}

///|
/// The lower bound of the axis (Elm's `.min`).
pub fn min(b : Axis) -> Double {
  b.min
}

///|
/// The upper bound of the axis (Elm's `.max`).
pub fn max(b : Axis) -> Double {
  b.max
}

// CONTAINER

///|
/// Add space around the chart (in SVG units), e.g. for labels outside the
/// chart area.
pub fn[Data, Msg] margin(
  top~ : Double = 0,
  bottom~ : Double = 0,
  left~ : Double = 0,
  right~ : Double = 0,
) -> Attribute[@config.Container[Data, Msg]] {
  c => { ..c, margin: { top, bottom, left, right, }, }
}

///|
/// Expand the range and domain by an amount of SVG units.
pub fn[Data, Msg] padding(
  top~ : Double = 0,
  bottom~ : Double = 0,
  left~ : Double = 0,
  right~ : Double = 0,
) -> Attribute[@config.Container[Data, Msg]] {
  c => { ..c, padding: { top, bottom, left, right, }, }
}

///|
/// Let the chart scale to the provided viewport.
pub fn[Data, Msg] viewport(
  width~ : Int32,
  height~ : Int32,
) -> Attribute[@config.Container[Data, Msg]] {
  c => { ..c, viewport: Some({ width, height, }), }
}

///|
/// Set the events of the chart (see `Chart.Events` to add them one by one).
pub fn[Data, Msg] events(
  v : Array[@ie.Event[Data, Msg]],
) -> Attribute[@config.Container[Data, Msg]] {
  c => { ..c, events: v, }
}

///|
/// Control the range (x-axis) with axis edits like `lowest` and `highest`.
pub fn[C : HasRange] range(v : Array[Attribute[Axis]]) -> Attribute[C] {
  c => c.set_range(v)
}

///|
/// Control the domain (y-axis) with axis edits like `lowest` and `highest`.
pub fn[C : HasDomain] domain(v : Array[Attribute[Axis]]) -> Attribute[C] {
  c => c.set_domain(v)
}

///|
pub fn[C : HasWidth] width(v : Double) -> Attribute[C] {
  c => c.set_width(v)
}

///|
pub fn[C : HasHeight] height(v : Double) -> Attribute[C] {
  c => c.set_height(v)
}

///|
/// Add SVG attributes (they can't produce messages).
pub fn[C : HasAttrs] attrs(v : Array[@vd.Attribute[Never]]) -> Attribute[C] {
  c => c.set_attrs(v)
}

///|
/// Add HTML attributes (they can't produce messages).
pub fn[C : HasHtmlAttrs] html_attrs(
  v : Array[@vd.Attribute[Never]],
) -> Attribute[C] {
  c => c.set_html_attrs(v)
}

// LIMITS / AXIS

///|
/// Change the limits of an axis line, ticks or labels.
pub fn[C : HasLimits] limits(v : Array[Attribute[Axis]]) -> Attribute[C] {
  c => c.set_limits(v)
}

///|
/// Change what position of the other axis an element is pinned to, e.g.
/// `@ca.pinned(@ca.max)`, `@ca.pinned(@ca.zero)` or `@ca.pinned(_ => 3)`.
pub fn[C : HasPinned] pinned(v : (Axis) -> Double) -> Attribute[C] {
  c => c.set_pinned(v)
}

///|
/// About how many ticks or labels to generate.
pub fn[C : HasAmount] amount(v : Int32) -> Attribute[C] {
  c => c.set_amount(v)
}

///|
/// Generate ints instead of floats.
pub fn[C : HasGenerate] ints(c : C) -> C {
  c.set_generate(Ints)
}

///|
/// Generate times in the given zone.
pub fn[C : HasGenerate] times(zone : @time.Zone) -> Attribute[C] {
  c => c.set_generate(Times(zone))
}

///|
pub fn[C : HasFlip] flip(c : C) -> C {
  c.set_flip(true)
}

///|
/// Don't add lines to the grid.
pub fn[C : HasGrid] no_grid(c : C) -> C {
  c.set_grid(false)
}

///|
/// Add lines to the grid.
pub fn[C : HasGrid] with_grid(c : C) -> C {
  c.set_grid(true)
}

///|
/// Use dots instead of lines for the grid.
pub fn dot_grid(c : @config.Grid) -> @config.Grid {
  { ..c, dot_grid: true, }
}

///|
/// Remove the arrow (of an axis line or tooltip).
pub fn[C : HasArrow] no_arrow(c : C) -> C {
  c.set_arrow(false)
}

// LABELS

///|
pub fn[C : HasFontSize] font_size(v : Int32) -> Attribute[C] {
  c => c.set_font_size(Some(v))
}

///|
pub fn[C : HasUppercase] uppercase(c : C) -> C {
  c.set_uppercase(true)
}

///|
/// Format the generated values of axis labels.
pub fn format(v : (Double) -> String) -> Attribute[@config.Labels] {
  c => { ..c, format: Some(v), }
}

///|
/// Format the label of an item (for `bar_labels`, `dot_labels`, ...).
pub fn[A] format_item(v : (A) -> String) -> Attribute[@config.ItemLabel[A]] {
  c => { ..c, format: Some(v), }
}

///|
/// Change where the label of an item is placed, e.g.
/// `@ca.position(@ci.get_center)`.
pub fn[A] position(v : (Plane, A) -> Point) -> Attribute[@config.ItemLabel[A]] {
  c => { ..c, position: v, }
}

///|
/// Cut off labels with an ellipsis. There is no SVG feature for ellipsis,
/// so this turns labels into HTML.
pub fn[C : HasEllipsis] ellipsis(w : Double, h : Double) -> Attribute[C] {
  c => c.set_ellipsis(Some({ width: w, height: h, }))
}

///|
pub fn[C : HasAnchor] align_left(c : C) -> C {
  c.set_anchor(Some(Start))
}

///|
pub fn[C : HasAnchor] align_right(c : C) -> C {
  c.set_anchor(Some(End))
}

///|
pub fn[C : HasAnchor] align_middle(c : C) -> C {
  c.set_anchor(Some(Middle))
}

// COORDINATES

///|
pub fn[C : HasX] x(v : Double) -> Attribute[C] {
  c => c.set_x(v)
}

///|
pub fn[C : HasY] y(v : Double) -> Attribute[C] {
  c => c.set_y(v)
}

///|
pub fn[C : HasX1] x1(v : Double) -> Attribute[C] {
  c => c.set_x1(Some(v))
}

///|
pub fn[C : HasX2] x2(v : Double) -> Attribute[C] {
  c => c.set_x2(Some(v))
}

///|
pub fn[C : HasY1] y1(v : Double) -> Attribute[C] {
  c => c.set_y1(Some(v))
}

///|
pub fn[C : HasY2] y2(v : Double) -> Attribute[C] {
  c => c.set_y2(Some(v))
}

///|
/// Draw a line from (x1, y1) and this many SVG units horizontally.
pub fn x2_svg(v : Double) -> Attribute[@isvg.Line] {
  c => { ..c, x2_svg: Some(v), }
}

///|
/// Draw a line from (x1, y1) and this many SVG units vertically.
pub fn y2_svg(v : Double) -> Attribute[@isvg.Line] {
  c => { ..c, y2_svg: Some(v), }
}

///|
/// Where bars begin: makes bars of variable width (Elm's `CA.x1` on bars).
pub fn[Data] x1_by(v : (Data) -> Double) -> Attribute[@config.Bars[Data]] {
  c => { ..c, x1: Some(v), }
}

///|
/// Where bars end (Elm's `CA.x2` on bars).
pub fn[Data] x2_by(v : (Data) -> Double) -> Attribute[@config.Bars[Data]] {
  c => { ..c, x2: Some(v), }
}

///|
pub fn[C : HasLength] length(v : Double) -> Attribute[C] {
  c => c.set_length(v)
}

///|
pub fn[C : HasXOff] move_left(v : Double) -> Attribute[C] {
  c => c.set_x_off(c.x_off() - v)
}

///|
pub fn[C : HasXOff] move_right(v : Double) -> Attribute[C] {
  c => c.set_x_off(c.x_off() + v)
}

///|
pub fn[C : HasYOff] move_up(v : Double) -> Attribute[C] {
  c => c.set_y_off(c.y_off() - v)
}

///|
pub fn[C : HasYOff] move_down(v : Double) -> Attribute[C] {
  c => c.set_y_off(c.y_off() + v)
}

///|
/// Clip the element to the chart area.
pub fn[C : HasHideOverflow] hide_overflow(c : C) -> C {
  c.set_hide_overflow(true)
}

// DECORATION

///|
pub fn[C : HasBorder] border(v : String) -> Attribute[C] {
  c => c.set_border(v)
}

///|
pub fn[C : HasBorderWidth] border_width(v : Double) -> Attribute[C] {
  c => c.set_border_width(v)
}

///|
pub fn border_opacity(v : Double) -> Attribute[@isvg.Dot] {
  c => { ..c, border_opacity: v, }
}

///|
/// Change the color. An empty string changes nothing.
pub fn[C : HasColor] color(v : String) -> Attribute[C] {
  c => if v == "" { c } else { c.set_color(v) }
}

///|
pub fn[C : HasOpacity] opacity(v : Double) -> Attribute[C] {
  c => c.set_opacity(v)
}

///|
pub fn[C : HasHighlight] highlight(v : Double) -> Attribute[C] {
  c => c.set_highlight(v)
}

///|
pub fn[C : HasHighlightWidth] highlight_width(v : Double) -> Attribute[C] {
  c => c.set_highlight_width(v)
}

///|
pub fn[C : HasHighlightColor] highlight_color(v : String) -> Attribute[C] {
  c => c.set_highlight_color(v)
}

///|
pub fn[C : HasBackground] background(v : String) -> Attribute[C] {
  c => c.set_background(v)
}

///|
/// Rotate by some degrees (adds to the current rotation).
pub fn[C : HasRotate] rotate(v : Double) -> Attribute[C] {
  c => c.set_rotate(c.rotate() + v)
}

///|
fn[C : HasDesign + HasOpacity] with_design(c : C, design : Design) -> C {
  let c = HasDesign::set_design(c, Some(design))
  if HasOpacity::opacity(c) == 0 {
    HasOpacity::set_opacity(c, 1)
  } else {
    c
  }
}

///|
/// Fill with stripes.
pub fn[C : HasDesign + HasOpacity] striped(
  v : Array[Attribute[Pattern]],
) -> Attribute[C] {
  c => with_design(c, Striped(v))
}

///|
/// Fill with dots.
pub fn[C : HasDesign + HasOpacity] dotted(
  v : Array[Attribute[Pattern]],
) -> Attribute[C] {
  c => with_design(c, Dotted(v))
}

///|
/// Fill with a vertical gradient of the colors.
pub fn[C : HasDesign + HasOpacity] gradient(v : Array[String]) -> Attribute[C] {
  c => with_design(c, Gradient(v))
}

// BAR

///|
/// Don't group bars of different properties side by side.
pub fn[Data] ungroup(c : @config.Bars[Data]) -> @config.Bars[Data] {
  { ..c, grouped: false, }
}

///|
/// The margin within each bin, as a fraction of its width (Elm's
/// `CA.margin` on bars).
pub fn[Data] bin_margin(v : Double) -> Attribute[@config.Bars[Data]] {
  c => { ..c, margin: v, }
}

///|
pub fn[C : HasRoundTop] round_top(v : Double) -> Attribute[C] {
  c => c.set_round_top(v)
}

///|
pub fn[C : HasRoundBottom] round_bottom(v : Double) -> Attribute[C] {
  c => c.set_round_bottom(v)
}

///|
pub fn[C : HasSpacing] spacing(v : Double) -> Attribute[C] {
  c => c.set_spacing(v)
}

// LINES

///|
/// The size of a dot.
pub fn size(v : Double) -> Attribute[@isvg.Dot] {
  c => { ..c, size: v, }
}

///|
pub fn[C : HasDashed] dashed(v : Array[Double]) -> Attribute[C] {
  c => c.set_dashed(v)
}

///|
/// Break the line into a horizontal and a vertical part (Elm's `break`).
pub fn break_(c : @isvg.Line) -> @isvg.Line {
  { ..c, break_: true, }
}

///|
pub fn tick_length(v : Double) -> Attribute[@isvg.Line] {
  c => { ..c, tick_length: v, }
}

///|
pub fn tick_direction(v : Double) -> Attribute[@isvg.Line] {
  c => { ..c, tick_direction: v, }
}

///|
pub fn linear(c : @isvg.Interpolation) -> @isvg.Interpolation {
  { ..c, method_: Some(Linear), }
}

///|
pub fn monotone(c : @isvg.Interpolation) -> @isvg.Interpolation {
  { ..c, method_: Some(Monotone), }
}

///|
pub fn stepped(c : @isvg.Interpolation) -> @isvg.Interpolation {
  { ..c, method_: Some(Stepped), }
}

///|
pub fn circle(c : @isvg.Dot) -> @isvg.Dot {
  { ..c, shape: Some(Circle), }
}

///|
pub fn triangle(c : @isvg.Dot) -> @isvg.Dot {
  { ..c, shape: Some(Triangle), }
}

///|
pub fn square(c : @isvg.Dot) -> @isvg.Dot {
  { ..c, shape: Some(Square), }
}

///|
pub fn diamond(c : @isvg.Dot) -> @isvg.Dot {
  { ..c, shape: Some(Diamond), }
}

///|
pub fn plus(c : @isvg.Dot) -> @isvg.Dot {
  { ..c, shape: Some(Plus), }
}

///|
pub fn cross(c : @isvg.Dot) -> @isvg.Dot {
  { ..c, shape: Some(Cross), }
}

// TOOLTIP

///|
fn with_direction(d : @isvg.Direction) -> Attribute[@isvg.Tooltip] {
  c => { ..c, direction: Some(d), }
}

///|
/// Always place the tooltip on top of the item.
pub fn on_top(c : @isvg.Tooltip) -> @isvg.Tooltip {
  with_direction(Top)(c)
}

///|
pub fn on_bottom(c : @isvg.Tooltip) -> @isvg.Tooltip {
  with_direction(Bottom)(c)
}

///|
pub fn on_right(c : @isvg.Tooltip) -> @isvg.Tooltip {
  with_direction(Right)(c)
}

///|
pub fn on_left(c : @isvg.Tooltip) -> @isvg.Tooltip {
  with_direction(Left)(c)
}

///|
/// Place the tooltip on the side with more space.
pub fn on_left_or_right(c : @isvg.Tooltip) -> @isvg.Tooltip {
  with_direction(LeftOrRight)(c)
}

///|
/// Place the tooltip above or below, where there is more space.
pub fn on_top_or_bottom(c : @isvg.Tooltip) -> @isvg.Tooltip {
  with_direction(TopOrBottom)(c)
}

///|
/// The offset between the focal point and the tooltip.
pub fn offset(v : Double) -> Attribute[@isvg.Tooltip] {
  c => { ..c, offset: v, }
}

///|
/// Where on the item the tooltip is anchored.
pub fn focal(given : (Position) -> Position) -> Attribute[@isvg.Tooltip] {
  c => { ..c, focal: Some(given), }
}

///|
pub fn top(c : @isvg.Tooltip) -> @isvg.Tooltip {
  focal(pos => { ..pos, y1: pos.y2, })(c)
}

///|
pub fn bottom(c : @isvg.Tooltip) -> @isvg.Tooltip {
  focal(pos => { ..pos, y2: pos.y1, })(c)
}

///|
pub fn left(c : @isvg.Tooltip) -> @isvg.Tooltip {
  focal(pos => { ..pos, x2: pos.x1, })(c)
}

///|
pub fn right(c : @isvg.Tooltip) -> @isvg.Tooltip {
  focal(pos => { ..pos, x1: pos.x2, })(c)
}

///|
pub fn top_center(c : @isvg.Tooltip) -> @isvg.Tooltip {
  focal(pos => @coord.point_to_position(@coord.top(pos)))(c)
}

///|
pub fn bottom_center(c : @isvg.Tooltip) -> @isvg.Tooltip {
  focal(pos => @coord.point_to_position(@coord.bottom(pos)))(c)
}

///|
pub fn left_center(c : @isvg.Tooltip) -> @isvg.Tooltip {
  focal(pos => @coord.point_to_position(@coord.left(pos)))(c)
}

///|
pub fn right_center(c : @isvg.Tooltip) -> @isvg.Tooltip {
  focal(pos => @coord.point_to_position(@coord.right(pos)))(c)
}

///|
pub fn top_left(c : @isvg.Tooltip) -> @isvg.Tooltip {
  focal(pos => @coord.point_to_position(@coord.top_left(pos)))(c)
}

///|
pub fn top_right(c : @isvg.Tooltip) -> @isvg.Tooltip {
  focal(pos => @coord.point_to_position(@coord.top_right(pos)))(c)
}

///|
pub fn bottom_left(c : @isvg.Tooltip) -> @isvg.Tooltip {
  focal(pos => @coord.point_to_position(@coord.bottom_left(pos)))(c)
}

///|
pub fn bottom_right(c : @isvg.Tooltip) -> @isvg.Tooltip {
  focal(pos => @coord.point_to_position(@coord.bottom_right(pos)))(c)
}

///|
pub fn center(c : @isvg.Tooltip) -> @isvg.Tooltip {
  focal(pos => @coord.point_to_position(@coord.center(pos)))(c)
}

// LEGENDS

///|
pub fn title(v : String) -> Attribute[@isvg.Legend] {
  c => { ..c, title: v, }
}

///|
pub fn row(c : @isvg.Legends) -> @isvg.Legends {
  { ..c, alignment: Row, }
}

///|
pub fn column(c : @isvg.Legends) -> @isvg.Legends {
  { ..c, alignment: Column, }
}

// CONDITIONAL HELPERS

///|
/// The attribute that changes nothing, e.g. for conditionals.
pub fn[C] no_change(c : C) -> C {
  c
}

// COLORS

///|
pub let pink : String = @helpers.pink

///|
pub let purple : String = @helpers.purple

///|
pub let blue : String = @helpers.blue

///|
pub let green : String = @helpers.green

///|
pub let orange : String = @helpers.orange

///|
pub let turquoise : String = @helpers.turquoise

///|
pub let red : String = @helpers.red

///|
pub let dark_yellow : String = @helpers.dark_yellow

///|
pub let dark_blue : String = @helpers.dark_blue

///|
pub let magenta : String = @helpers.magenta

///|
pub let brown : String = @helpers.brown

///|
pub let mint : String = @helpers.mint

///|
pub let yellow : String = @helpers.yellow

///|
pub let gray : String = @helpers.gray

///|
pub let dark_gray : String = @helpers.dark_gray

///|
pub let label_gray : String = @helpers.label_gray
