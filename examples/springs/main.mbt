// Three ways to animate, side by side:
//
// 1. A spring rope simulated in `update`, one step per browser frame via
//    rabbita's `@sub.on_animation_frame`. Drag and fling any node; the
//    subscription is switched off once the rope comes to rest.
// 2. SMIL: `animate`, `animate_transform` and `animate_motion` elements that
//    the browser runs on its own, with no messages at all.
// 3. CSS transitions: the view only sets new bar heights; the stylesheet's
//    `transition` tweens between them.

///|
using @svg {type Svg, svg, rect, circle, path, g, text_, text}

///|
const WIDTH : Int32 = 560

///|
const HEIGHT : Int32 = 380

///|
const NODES : Int32 = 11

///|
const REST : Double = 20.0

///|
const GRAVITY : Double = 400.0

///|
let anchor : (Double, Double) = (280.0, 40.0)

///|
#derive(Eq)
struct Rope {
  pos : Array[(Double, Double)]
  vel : Array[(Double, Double)]
  stiffness : Double
  damping : Double
  dragging : Int32?
  pointer : (Double, Double)
  last_frame : Double?
  awake : Bool
  fps : Double
}

///|
#derive(Eq)
struct Model {
  rope : Rope
  bars : Array[Double]
  seed : Int32
  frames : Int32
}

///|
enum Msg {
  Frame(Double)
  Grab(Int32)
  PointerAt(Double, Double)
  Release
  SetStiffness(Double)
  SetDamping(Double)
  Kick
  Shuffle
  Sort
}

///|
/// The rope starts out horizontal, so it swings down when the page loads.
fn initial_rope() -> Rope {
  {
    pos: Array::makei(NODES, i => (anchor.0 + i.to_double() * REST, anchor.1)),
    vel: Array::make(NODES, (0.0, 0.0)),
    stiffness: 300.0,
    damping: 2.5,
    dragging: None,
    pointer: anchor,
    last_frame: None,
    awake: true,
    fps: 0.0,
  }
}

///|
/// Advances the rope by `dt` seconds with semi-implicit Euler. Node 0 is
/// pinned to the anchor and a dragged node follows the pointer.
fn step(rope : Rope, dt : Double) -> Rope {
  let pos = rope.pos.copy()
  let vel = rope.vel.copy()
  let substeps = 8
  let h = dt / substeps.to_double()
  for _ in 0..<substeps {
    let acc = Array::make(NODES, (0.0, GRAVITY))
    for i in 0..<(NODES - 1) {
      let (ax, ay) = pos[i]
      let (bx, by) = pos[i + 1]
      let dx = bx - ax
      let dy = by - ay
      let len = (dx * dx + dy * dy).sqrt().max(0.0001)
      let f = rope.stiffness * (len - REST) / len
      acc[i] = (acc[i].0 + f * dx, acc[i].1 + f * dy)
      acc[i + 1] = (acc[i + 1].0 - f * dx, acc[i + 1].1 - f * dy)
    }
    for i in 1..<NODES {
      if rope.dragging == Some(i) {
        continue
      }
      let (vx, vy) = vel[i]
      let (fx, fy) = acc[i]
      let nvx = vx + (fx - rope.damping * vx) * h
      let nvy = vy + (fy - rope.damping * vy) * h
      vel[i] = (nvx, nvy)
      pos[i] = (pos[i].0 + nvx * h, pos[i].1 + nvy * h)
    }
  }
  pos[0] = anchor
  vel[0] = (0.0, 0.0)
  match rope.dragging {
    Some(i) => {
      // The dragged node carries the pointer's velocity, so releasing it
      // mid-motion flings the rope.
      let (px, py) = rope.pointer
      vel[i] = ((px - pos[i].0) / dt, (py - pos[i].1) / dt)
      pos[i] = rope.pointer
    }
    None => ()
  }
  { ..rope, pos, vel, }
}

///|
fn at_rest(rope : Rope) -> Bool {
  rope.dragging is None && rope.vel.iter().all(v => v.0 * v.0 + v.1 * v.1 < 4.0)
}

///|
fn wake(rope : Rope) -> Rope {
  { ..rope, awake: true, }
}

///|
fn update_rope(rope : Rope, msg : Msg) -> Rope {
  match msg {
    Frame(now) =>
      match rope.last_frame {
        None => { ..rope, last_frame: Some(now), }
        Some(last) => {
          // Clamp the step so a hidden tab doesn't explode the simulation.
          let dt = ((now - last) / 1000.0).clamp(min=0.001, max=1.0 / 30.0)
          let fps = rope.fps * 0.9 + 0.1 * (1000.0 / (now - last).max(1.0))
          let next = step(rope, dt)
          if at_rest(next) {
            { ..next, awake: false, last_frame: None, fps, }
          } else {
            { ..next, last_frame: Some(now), fps, }
          }
        }
      }
    Grab(i) => wake({ ..rope, dragging: Some(i), pointer: rope.pos[i], })
    PointerAt(x, y) =>
      if rope.dragging is Some(_) {
        { ..rope, pointer: (x, y), }
      } else {
        rope
      }
    Release => wake({ ..rope, dragging: None, })
    SetStiffness(k) => wake({ ..rope, stiffness: k, })
    SetDamping(c) => wake({ ..rope, damping: c, })
    Kick => {
      let vel = Array::makei(NODES, i => {
        let s = i.to_double() / (NODES - 1).to_double()
        (900.0 * s, -300.0 * s)
      })
      wake({ ..rope, vel, })
    }
    _ => rope
  }
}

///|
/// A tiny linear congruential generator keeps the bar data deterministic.
fn next_seed(seed : Int32) -> Int32 {
  (seed * 1103515245 + 12345) & 0x7fffffff
}

///|
fn random_bars(seed : Int32) -> (Array[Double], Int32) {
  let mut s = seed
  let bars = Array::makei(8, _ => {
    s = next_seed(s)
    15.0 + (s % 850).to_double() / 10.0
  })
  (bars, s)
}

///|
fn update(model : Model, msg : Msg) -> Model {
  match msg {
    Shuffle => {
      let (bars, seed) = random_bars(model.seed)
      { ..model, bars, seed, }
    }
    Sort => {
      let bars = model.bars.copy()
      bars.sort()
      { ..model, bars, }
    }
    Frame(_) =>
      { ..model, rope: update_rope(model.rope, msg), frames: model.frames + 1, }
    _ => { ..model, rope: update_rope(model.rope, msg), }
  }
}

///|
fn num(d : Double) -> String {
  ((d * 10.0).round() / 10.0).to_string()
}

///|
fn pointer(event : @virtual_dom.Value) -> Msg? {
  guard event.field("offsetX").bind(v => v.as_double()) is Some(x) &&
    event.field("offsetY").bind(v => v.as_double()) is Some(y) else {
    None
  }
  Some(PointerAt(x, y))
}

///|
fn view_rope(rope : Rope) -> Svg[Msg] {
  let d = StringBuilder()
  for i, p in rope.pos {
    d.write_string(if i == 0 { "M " } else { " L " })
    d.write_string("\{num(p.0)} \{num(p.1)}")
  }
  let node = (i : Int32) => {
    let (x, y) = rope.pos[i]
    let (vx, vy) = rope.vel[i]
    let speed = (vx * vx + vy * vy).sqrt()
    // Faster nodes glow from blue to gold.
    let hot = (speed / 900.0).clamp(min=0.0, max=1.0)
    let hue = 195.0 - hot * 150.0
    circle(attrs=[
      @sa.cx(num(x)),
      @sa.cy(num(y)),
      @sa.r(if rope.dragging == Some(i) { "13" } else { "10" }),
      @sa.fill("hsl(\{num(hue)}, 70%, 55%)"),
      @sa.stroke("white"),
      @sa.stroke_width("3"),
      @sa.class("handle"),
      @se.stop_propagation_on("mousedown", _ => Some((Grab(i), true))),
    ])
  }
  svg(
    attrs=[
      @sa.width(WIDTH.to_string()),
      @sa.height(HEIGHT.to_string()),
      @sa.view_box("0 0 \{WIDTH} \{HEIGHT}"),
      @sa.class("canvas"),
      @se.on("mousemove", pointer),
      @se.on_mouse_up(Release),
      @se.on("mouseleave", _ => Some(Release)),
    ],
    [
      rect(attrs=[@sa.width("100%"), @sa.height("100%"), @sa.fill("#fbfbfd")]),
      rect(attrs=[
        @sa.x(num(anchor.0 - 30.0)),
        @sa.y(num(anchor.1 - 14.0)),
        @sa.width("60"),
        @sa.height("8"),
        @sa.rx("4"),
        @sa.fill("#5A6378"),
      ]),
      path(attrs=[
        @sa.d(d.to_string()),
        @sa.fill("none"),
        @sa.stroke("#c3c8d4"),
        @sa.stroke_width("4"),
        @sa.stroke_linejoin("round"),
        @sa.pointer_events("none"),
      ]),
      g(Array::makei(NODES - 1, i => node(i + 1))),
      circle(attrs=[
        @sa.cx(num(anchor.0)),
        @sa.cy(num(anchor.1)),
        @sa.r("6"),
        @sa.fill("#5A6378"),
      ]),
      ..match rope.dragging {
        // Transparent overlay while dragging keeps offsetX/Y relative to
        // the SVG, whatever is under the pointer.
        Some(_) =>
          [
            rect(attrs=[
              @sa.width("100%"),
              @sa.height("100%"),
              @sa.fill("transparent"),
              @sa.cursor("grabbing"),
            ]),
          ]
        None => []
      },
    ],
  )
}

///|
fn slider(
  name : String,
  value : Double,
  lo : String,
  hi : String,
  step : String,
  to_msg : (Double) -> Msg,
) -> @html.Html[Msg] {
  @html.label(attrs=[@ha.class("slider")], [
    @html.span([text(name)]),
    @html.input(attrs=[
      @ha.type_("range"),
      @ha.min(lo),
      @ha.max(hi),
      @ha.step(step),
      @ha.value(value.to_string()),
      @he.on_input(s => {
        let v = @string.parse_double(s) catch { _ => value }
        to_msg(v)
      }),
    ]),
    @html.code([text(num(value))]),
  ])
}

///|
fn view_smil() -> Svg[Msg] {
  let orbit = "M 40 150 C 90 60, 170 60, 220 150 S 350 240, 400 150"
  svg(
    attrs=[@sa.width("440"), @sa.height("200"), @sa.view_box("0 0 440 200")],
    [
      // A spinner: rotate around (60, 60) forever.
      g([
        circle(attrs=[
          @sa.cx("60"),
          @sa.cy("60"),
          @sa.r("26"),
          @sa.fill("none"),
          @sa.stroke("#eef1f6"),
          @sa.stroke_width("8"),
        ]),
        path(
          attrs=[
            @sa.d("M 60 34 A 26 26 0 0 1 86 60"),
            @sa.fill("none"),
            @sa.stroke("#60B5CC"),
            @sa.stroke_width("8"),
            @sa.stroke_linecap("round"),
          ],
          children=[
            @svg.animate_transform(attrs=[
              @sa.attribute_name("transform"),
              @sa.type_("rotate"),
              @sa.from("0 60 60"),
              @sa.to("360 60 60"),
              @sa.dur("1.1s"),
              @sa.repeat_count("indefinite"),
            ]),
          ],
        ),
      ]),
      // A pulse: radius and opacity follow eased keyframes.
      circle(
        attrs=[@sa.cx("200"), @sa.cy("60"), @sa.r("14"), @sa.fill("#F0AD00")],
        children=[
          @svg.animate(attrs=[
            @sa.attribute_name("r"),
            @sa.values("14;30;14"),
            @sa.key_times("0;0.5;1"),
            @sa.calc_mode("spline"),
            @sa.key_splines("0.4 0 0.2 1; 0.4 0 0.2 1"),
            @sa.dur("1.6s"),
            @sa.repeat_count("indefinite"),
          ]),
          @svg.animate(attrs=[
            @sa.attribute_name("fill-opacity"),
            @sa.values("1;0.35;1"),
            @sa.dur("1.6s"),
            @sa.repeat_count("indefinite"),
          ]),
        ],
      ),
      // Motion along a path, turning with it.
      path(attrs=[
        @sa.d(orbit),
        @sa.fill("none"),
        @sa.stroke("#c3c8d4"),
        @sa.stroke_dasharray("4 6"),
      ]),
      path(attrs=[@sa.d("M -10 -7 L 12 0 L -10 7 Z"), @sa.fill("#5A6378")], children=[
        @svg.animate_motion(attrs=[
          @sa.path(orbit),
          @sa.dur("3.2s"),
          @sa.rotate("auto"),
          @sa.repeat_count("indefinite"),
        ]),
      ]),
      text_(
        attrs=[
          @sa.x("250"),
          @sa.y("64"),
          @sa.font_size("13"),
          @sa.fill("#6b7088"),
        ],
        [text("0 messages, 0 re-renders")],
      ),
    ],
  )
}

///|
fn view_bars(model : Model) -> @html.Html[Msg] {
  let colors = [
    "#60B5CC", "#5A6378", "#F0AD00", "#7FD13B", "#e07a5f", "#8e7cc3", "#3d9970",
    "#f4a261",
  ]
  @html.div([
    @html.div(
      attrs=[@ha.class("bars")],
      model.bars.mapi((i, v) => {
        @html.div(
          attrs=[
            @ha.class("bar"),
            @ha.style("height", "\{num(v)}%"),
            @ha.style("background-color", colors[i % colors.length()]),
          ],
          [@html.span([text(v.round().to_int().to_string())])],
        )
      }),
    ),
    @html.div(attrs=[@ha.class("controls")], [
      @html.button(attrs=[@he.on_click(Shuffle)], [text("Shuffle")]),
      @html.button(attrs=[@he.on_click(Sort)], [text("Sort")]),
    ]),
  ])
}

///|
fn view(model : Model) -> @html.Html[Msg] {
  let rope = model.rope
  let status = if rope.awake {
    "animating · \{rope.fps.round().to_int()} fps · \{model.frames} frames so far"
  } else {
    "at rest · subscription off · \{model.frames} frames so far"
  }
  @html.div(attrs=[@ha.class("demo anim")], [
    @html.section([
      @html.h2([text("1 · Physics on animation frames")]),
      @html.p(attrs=[@ha.class("readout")], [
        text(
          "Drag a node and let go to fling it. update steps the simulation on every @sub.on_animation_frame message; the subscription is dropped when the rope settles.",
        ),
      ]),
      view_rope(rope),
      @html.div(attrs=[@ha.class("controls")], [
        slider("stiffness", rope.stiffness, "150", "800", "10", k => {
          SetStiffness(k)
        }),
        slider("damping", rope.damping, "0", "12", "0.5", c => SetDamping(c)),
        @html.button(attrs=[@he.on_click(Kick)], [text("Kick")]),
      ]),
      @html.p(attrs=[@ha.class("readout status")], [text(status)]),
    ]),
    @html.section([
      @html.h2([text("2 · SMIL, run by the browser")]),
      @html.p(attrs=[@ha.class("readout")], [
        text(
          "animate, animate_transform and animate_motion are plain elements in the view. They never send a message.",
        ),
      ]),
      view_smil(),
    ]),
    @html.section([
      @html.h2([text("3 · CSS transitions")]),
      @html.p(attrs=[@ha.class("readout")], [
        text(
          "The view only sets each bar's new height; the stylesheet's transition tweens it.",
        ),
      ]),
      view_bars(model),
    ]),
  ])
}

///|
fn main {
  let (bars, seed) = random_bars(42)
  @rabbita.elmish(
    model={ rope: initial_rope(), bars, seed, frames: 0, },
    update=(model, msg, _) => (update(model, msg), @cmd.none),
    view=(model, emit) => view(model).to_rabbita(emit),
    subscriptions=(model, emit) => {
      if model.rope.awake {
        @sub.on_animation_frame(emit.map(t => Frame(t)))
      } else {
        @sub.batch([])
      }
    },
  ).mount("app")
}
