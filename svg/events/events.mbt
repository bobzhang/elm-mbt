// Port of elm/svg `Svg.Events`.

///|
using @virtual_dom {type Value, type EventResult}

///|
/// An SVG attribute (same type as `@svg.Attribute`).
pub type Attribute[Msg] = @virtual_dom.Attribute[Msg]

///|
fn[Msg] always(event : String, msg : Msg) -> Attribute[Msg] {
  @virtual_dom.on(event, Normal(_ => Some(msg)))
}

///|
pub fn[Msg] on_click(msg : Msg) -> Attribute[Msg] {
  always("click", msg)
}

///|
pub fn[Msg] on_mouse_down(msg : Msg) -> Attribute[Msg] {
  always("mousedown", msg)
}

///|
pub fn[Msg] on_mouse_up(msg : Msg) -> Attribute[Msg] {
  always("mouseup", msg)
}

///|
pub fn[Msg] on_mouse_over(msg : Msg) -> Attribute[Msg] {
  always("mouseover", msg)
}

///|
pub fn[Msg] on_mouse_out(msg : Msg) -> Attribute[Msg] {
  always("mouseout", msg)
}

///|
/// Create a custom event listener. The first argument is the event name as
/// for JavaScript's `addEventListener`; the decoder turns the event object
/// into a message, or returns `None` to ignore the event:
///
/// ```mbt nocheck
/// on("mousemove", event => {
///   guard event.field("offsetX").bind(v => v.as_double()) is Some(x) &&
///     event.field("offsetY").bind(v => v.as_double()) is Some(y) else {
///     None
///   }
///   Some(MouseMoved(x, y))
/// })
/// ```
pub fn[Msg] on(event : String, decoder : (Value) -> Msg?) -> Attribute[Msg] {
  @virtual_dom.on(event, Normal(decoder))
}

///|
/// Create an event listener that may call `stopPropagation`: the decoder
/// returns the message and whether to stop propagation.
pub fn[Msg] stop_propagation_on(
  event : String,
  decoder : (Value) -> (Msg, Bool)?,
) -> Attribute[Msg] {
  @virtual_dom.on(event, MayStopPropagation(decoder))
}

///|
/// Create an event listener that may call `preventDefault`: the decoder
/// returns the message and whether to prevent the default action.
pub fn[Msg] prevent_default_on(
  event : String,
  decoder : (Value) -> (Msg, Bool)?,
) -> Attribute[Msg] {
  @virtual_dom.on(event, MayPreventDefault(decoder))
}

///|
/// Create an event listener that may call `stopPropagation` and/or
/// `preventDefault`.
pub fn[Msg] custom(
  event : String,
  decoder : (Value) -> EventResult[Msg]?,
) -> Attribute[Msg] {
  @virtual_dom.on(event, Custom(decoder))
}
