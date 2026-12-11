# elm-mbt/html

A MoonBit port of [elm/html](https://package.elm-lang.org/packages/elm/html/latest/),
built on [`elm-mbt/virtual_dom`](../virtual_dom).

| Elm               | MoonBit package            |
| ----------------- | -------------------------- |
| `Html`            | `elm-mbt/html`             |
| `Html.Attributes` | `elm-mbt/html/attributes`  |
| `Html.Events`     | `elm-mbt/html/events`      |
| `Html.Keyed`      | `elm-mbt/html/keyed`       |
| `Html.Lazy`       | `elm-mbt/html/lazy`        |

Conventions, which are the same as in `elm-mbt/svg`:

- Elements are written as `div(attrs=[class("box")], [text("hi")])`. Void
  elements (`br`, `hr`, `img`, `input`, ...) take only `attrs?`.
- Names are snake_case. Reserved words get a trailing underscore: `main_`,
  `var_`, `for_`, `loop_`, `readonly_`, `method_`.
- Event decoders are `(@virtual_dom.Value) -> Msg?`. The helpers
  `target_value`, `target_checked` and `key_code` cover the common cases.
- `lazy1`..`lazy8` are keyed by the `Hash` of their arguments.
