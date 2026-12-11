# bobzhang/svg

A MoonBit port of [elm/svg](https://package.elm-lang.org/packages/elm/svg/latest/):
SVG nodes, attributes and events, built on
[`bobzhang/virtual_dom`](../virtual_dom). Views are plain values of type
`Svg[Msg]`; render them to a string on any backend, or hand them to
[rabbita](https://github.com/moonbit-community/rabbita) on the JS backend.

| Elm                | MoonBit package           |
| ------------------ | ------------------------- |
| `Svg`              | `bobzhang/svg`             |
| `Svg.Attributes`   | `bobzhang/svg/attributes`  |
| `Svg.Events`       | `bobzhang/svg/events`      |
| `Svg.Keyed`        | `bobzhang/svg/keyed`       |
| `Svg.Lazy`         | `bobzhang/svg/lazy`        |

## Example

```mbt check
///|
test "rounded rectangle" {
  let scene : @svg.Svg[Unit] = @svg.svg(
    attrs=[
      @attributes.width("120"),
      @attributes.height("120"),
      @attributes.view_box("0 0 120 120"),
    ],
    [
      @svg.rect(attrs=[
        @attributes.x("10"),
        @attributes.y("10"),
        @attributes.width("100"),
        @attributes.height("100"),
        @attributes.rx("15"),
      ]),
      @svg.circle(attrs=[
        @attributes.cx("50"),
        @attributes.cy("50"),
        @attributes.r("50"),
      ]),
    ],
  )
  inspect(
    scene.to_string(),
    content=(
      #|<svg xmlns="http://www.w3.org/2000/svg" width="120" height="120" viewBox="0 0 120 120"><rect x="10" y="10" width="100" height="100" rx="15"/><circle cx="50" cy="50" r="50"/></svg>
    ),
  )
}
```

In a rabbita app, convert the view with `to_rabbita` (see
[`examples/svg_demo`](../examples/svg_demo/main.mbt)):

```mbt nocheck
@rabbita.elmish(model~, update~, view=(model, emit) => scene(model).to_rabbita(emit))
  .mount("app")
```

## Differences from Elm

- **Labels instead of two lists.** Every element takes `attrs? : Array[Attribute[Msg]] = []`.
  Containers (`svg`, `g`, `defs`, `text_`, ...) take their children
  positionally: `g(attrs=[...], [child, ...])`. Shapes, stops, filter
  primitives and animation elements rarely have children, so for them
  `children?` is optional too: `rect(attrs=[...])`. Because children come
  last, MoonBit's `<|` sugar reads naturally:
  `g(attrs=[transform("...")]) <| [rect(attrs=[...]), text_() <| [text("hi")]]`.
- **snake_case.** `strokeWidth` is `stroke_width`, `viewBox` is `view_box`,
  `feGaussianBlur` is `fe_gaussian_blur`, `xlinkHref` is `xlink_href`.
  Reserved words get a trailing underscore: `use_`, `local_`, `method_`
  (and, as in Elm, `text_`, `in_`, `type_`).
- **Event decoders are functions.** Instead of `Json.Decoder`, a listener takes
  `(@virtual_dom.Value) -> Msg?`; returning `None` ignores the event.
  `Value` reads the live DOM event on JS (`event.field("offsetX")`) and is
  backed by `Json` elsewhere, so decoders are unit-testable on any backend.
- **Lazy is keyed by `Hash`.** `lazy1`..`lazy8` (`lazy` is reserved) reuse a
  subtree when the arguments hash the same, like rabbita's `memo`, instead of
  Elm's reference equality.
- **`xlink:*` attributes** are rendered with their SVG 2 plain names
  (`xlink:href` becomes `href`), because rabbita cannot set namespaced
  attributes and the prefix would make standalone SVG output invalid.
- `map` is also available as the method `node.map(f)`.
