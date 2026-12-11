# bobzhang/virtual_dom

A MoonBit port of [elm/virtual-dom](https://package.elm-lang.org/packages/elm/virtual-dom/latest/)'s
public API: a typed, message-generic node tree that `bobzhang/html` and
`bobzhang/svg` are built on.

- `Node[Msg]`: `node(tag, attrs, children, namespace_uri?)`, `keyed_node`,
  `text`, `lazy1`..`lazy8`, and `Node::map`.
- `Attribute[Msg]`: `attribute`, `attribute_ns`, `property` (a `Json` value),
  `style`, `on(event, Handler)`, and `Attribute::map`.
- `Handler[Msg]`: `Normal`, `MayStopPropagation`, `MayPreventDefault`, and
  `Custom`, the same four kinds as Elm. Each decoder is a function
  `(Value) -> ...?`, and returning `None` ignores the event.
- `Value`: the event object. On JS it wraps the live DOM event. On other
  backends it wraps `Json`, so `Value::from_json` makes decoders testable.
- `bobzhang/virtual_dom/decode`: Elm-style combinators over those decoder
  functions: `string`, `double`, `int`, `bool`, `field`, `at`, `index`,
  `array`, `nullable`, `maybe`, `one_of`, `map`/`map2`/`map3`, `and_then`,
  `filter`, `succeed` and `fail`. For example:
  `@decode.map2(@decode.field("offsetX", @decode.double), @decode.field("offsetY", @decode.double), (x, y) => Move(x, y))`.

Rendering:

- `Node::to_string()` works on every backend (SSR or static SVG). It drops
  listeners, reflects properties as attributes, and adds `xmlns` to an
  `<svg>` root.
- `Node::to_rabbita(emit)` produces `@rabbita/html.Html` for a rabbita app on
  JS. Rabbita does the DOM diffing and patching and runs the Elm
  architecture. Messages go through `emit : @cmd.Emit[Msg]`, lazy nodes
  become rabbita memo nodes, and keyed children become rabbita keyed
  children.

Elm's safety rules are kept:
- `<script>` becomes `<p>`.
- `on*` and `formAction` attribute names get a `data-` prefix, as do the
  `innerHTML` and `formAction` properties.
- `no_javascript_uri` and `no_javascript_or_html_uri` are available for URL
  attributes.
