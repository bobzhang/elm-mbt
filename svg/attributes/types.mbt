// Port of elm/svg `Svg.Attributes`.
//
// Every attribute takes its value as a `String`, exactly like the SVG markup.
// Elm's camelCase names become snake_case: `strokeWidth` is `stroke_width`,
// `viewBox` is `view_box`, `xlinkHref` is `xlink_href`.

///|
/// An SVG attribute (same type as `@svg.Attribute`).
pub type Attribute[Msg] = @virtual_dom.Attribute[Msg]
