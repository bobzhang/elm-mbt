# bobzhang/html

A MoonBit port of [elm/html](https://package.elm-lang.org/packages/elm/html/latest/),
built on [`bobzhang/virtual_dom`](../virtual_dom).

| Elm               | MoonBit package            |
| ----------------- | -------------------------- |
| `Html`            | `bobzhang/html`             |
| `Html.Attributes` | `bobzhang/html/attributes`  |
| `Html.Events`     | `bobzhang/html/events`      |
| `Html.Keyed`      | `bobzhang/html/keyed`       |
| `Html.Lazy`       | `bobzhang/html/lazy`        |

Conventions, which are the same as in `bobzhang/svg`:

- Elements are written as `div(attrs=[class("box")], [text("hi")])`. Void
  elements (`br`, `hr`, `img`, `input`, ...) take only `attrs?`.
- Names are snake_case. Reserved words get a trailing underscore: `main_`,
  `var_`, `for_`, `loop_`, `readonly_`, `method_`.
- Event decoders are `(@virtual_dom.Value) -> Msg?`. The helpers
  `target_value`, `target_checked` and `key_code` cover the common cases.
- `lazy1`..`lazy8` are keyed by the `Hash` of their arguments.
