# elm-mbt: Elm's virtual-dom, html, svg and elm-charts in MoonBit

Ports of Elm packages to idiomatic MoonBit, as separate modules in one
`moon.work` workspace, mirroring Elm's package split:

| Elm package           | Module                  | Directory       |
| --------------------- | ----------------------- | --------------- |
| `elm/virtual-dom`     | `bobzhang/virtual_dom`   | `virtual_dom/`  |
| `elm/html`            | `bobzhang/html`          | `html/`         |
| `elm/svg`             | `bobzhang/svg`           | `svg/`          |
| `terezka/intervals` (+ the `elm/time` / date-format bits it needs) | `bobzhang/intervals` | `intervals/` |
| `terezka/elm-charts`  | `bobzhang/charts`        | `charts/`       |
| examples              | `bobzhang/examples`      | `examples/`     |

The Elm architecture runtime is [rabbita](https://github.com/moonbit-community/rabbita),
vendored as a git submodule in `.repos/rabbita` and used as a workspace member.
Views are `@virtual_dom.Node[Msg]` values. `node.to_rabbita(emit)` turns one
into rabbita `Html`, and rabbita diffs and patches the DOM.
`node.to_string()` renders HTML/SVG on every backend.

Live demos: https://bobzhang.github.io/elm-mbt/

## Local rabbita patch (to upstream)

Rabbita's virtual DOM lives in an `internal` package, so other modules can't
build SVG elements that carry arbitrary attributes and events. The patch in
`.repos/rabbita` (also saved as `patches/rabbita-0001-namespaced-node-and-generic-events.patch`)
only adds API:

- `@html.node(tag, attrs, children, namespace_uri?)`: an optional
  namespace, so `createElementNS` is used (needed for SVG and MathML).
- `@html.Attrs::on(event, (Event) -> Cmd)`: listen to any DOM event by name.
- `@html.Attrs::property` is now public.

Upstream PR: https://github.com/moonbit-community/rabbita/pull/291. Until it
lands, the patched fork is published as `bobzhang/rabbita`
(branch `html-namespace-and-generic-events` of github.com/bobzhang/rabbita),
and these modules depend on it instead of `moonbit-community/rabbita`.

## Backends

JS is the primary target, and the interactive demos run there. Every module
also builds for `native` and `wasm`, because rabbita supports
`js+native+wasm` but not `wasm-gc`. On those backends you get string
rendering, and the event decoders can be tested with `Value::from_json`.

```bash
moon test --target native
```

```bash
moon build --target js
```

```bash
python3 -m http.server 8000
```

Then open http://localhost:8000/examples/index.html.
