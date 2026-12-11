// Port of `elm/html`'s `Html.Events` module.
//
// Elm decodes events with `Json.Decoder`s. Here a decoder is a function from
// the event object (a `@virtual_dom.Value`) to `Msg?`: returning `None` means
// "the decoder failed", and no message is produced.

///|
using @html {type Attribute}

///|
using @virtual_dom {type Value, type EventResult}

// MOUSE EVENTS

///|
/// Produce `msg` on `click`.
pub fn[Msg] on_click(msg : Msg) -> Attribute[Msg] {
  on("click", _ => Some(msg))
}

///|
/// Produce `msg` on `dblclick`.
pub fn[Msg] on_double_click(msg : Msg) -> Attribute[Msg] {
  on("dblclick", _ => Some(msg))
}

///|
/// Produce `msg` on `mousedown`.
pub fn[Msg] on_mouse_down(msg : Msg) -> Attribute[Msg] {
  on("mousedown", _ => Some(msg))
}

///|
/// Produce `msg` on `mouseup`.
pub fn[Msg] on_mouse_up(msg : Msg) -> Attribute[Msg] {
  on("mouseup", _ => Some(msg))
}

///|
/// Produce `msg` on `mouseenter`.
pub fn[Msg] on_mouse_enter(msg : Msg) -> Attribute[Msg] {
  on("mouseenter", _ => Some(msg))
}

///|
/// Produce `msg` on `mouseleave`.
pub fn[Msg] on_mouse_leave(msg : Msg) -> Attribute[Msg] {
  on("mouseleave", _ => Some(msg))
}

///|
/// Produce `msg` on `mouseover`.
pub fn[Msg] on_mouse_over(msg : Msg) -> Attribute[Msg] {
  on("mouseover", _ => Some(msg))
}

///|
/// Produce `msg` on `mouseout`.
pub fn[Msg] on_mouse_out(msg : Msg) -> Attribute[Msg] {
  on("mouseout", _ => Some(msg))
}

// FORM EVENTS

///|
/// Detect `input` events for things like text fields or text areas, passing
/// the string at `event.target.value` (see [target_value]) to `tagger`.
///
/// It always stops propagation of the event, as in Elm (see
/// https://github.com/elm/virtual-dom/issues/125).
pub fn[Msg] on_input(tagger : (String) -> Msg) -> Attribute[Msg] {
  stop_propagation_on("input", event => {
    target_value(event).map(v => (tagger(v), true))
  })
}

///|
/// Detect `change` events on checkboxes, passing the boolean at
/// `event.target.checked` (see [target_checked]) to `tagger`.
pub fn[Msg] on_check(tagger : (Bool) -> Msg) -> Attribute[Msg] {
  on("change", event => target_checked(event).map(tagger))
}

///|
/// Detect a `submit` event and always call `preventDefault`, so the form does
/// not change the page's location. For other behaviour, use [custom].
pub fn[Msg] on_submit(msg : Msg) -> Attribute[Msg] {
  prevent_default_on("submit", _ => Some((msg, true)))
}

// FOCUS EVENTS

///|
/// Produce `msg` on `blur`.
pub fn[Msg] on_blur(msg : Msg) -> Attribute[Msg] {
  on("blur", _ => Some(msg))
}

///|
/// Produce `msg` on `focus`.
pub fn[Msg] on_focus(msg : Msg) -> Attribute[Msg] {
  on("focus", _ => Some(msg))
}

// CUSTOM EVENTS

///|
/// Create a custom event listener. The event name is as in JavaScript's
/// `addEventListener`; the decoder turns the event object into a message, or
/// returns `None` to ignore the event. Here is how [on_click] is defined:
///
/// ```mbt nocheck
/// pub fn[Msg] on_click(msg : Msg) -> Attribute[Msg] {
///   on("click", _ => Some(msg))
/// }
/// ```
pub fn[Msg] on(event : String, decoder : (Value) -> Msg?) -> Attribute[Msg] {
  @virtual_dom.on(event, Normal(decoder))
}

///|
/// Create an event listener that may `stopPropagation`. The decoder produces
/// a message and a `Bool` that decides if `stopPropagation` should be called.
pub fn[Msg] stop_propagation_on(
  event : String,
  decoder : (Value) -> (Msg, Bool)?,
) -> Attribute[Msg] {
  @virtual_dom.on(event, MayStopPropagation(decoder))
}

///|
/// Create an event listener that may `preventDefault`. The decoder produces
/// a message and a `Bool` that decides if `preventDefault` should be called.
/// For example, [on_submit] always prevents the default behaviour:
///
/// ```mbt nocheck
/// pub fn[Msg] on_submit(msg : Msg) -> Attribute[Msg] {
///   prevent_default_on("submit", _ => Some((msg, true)))
/// }
/// ```
pub fn[Msg] prevent_default_on(
  event : String,
  decoder : (Value) -> (Msg, Bool)?,
) -> Attribute[Msg] {
  @virtual_dom.on(event, MayPreventDefault(decoder))
}

///|
/// Create an event listener that may `stopPropagation` or `preventDefault`,
/// as decided by the [@virtual_dom.EventResult] the decoder produces.
pub fn[Msg] custom(
  event : String,
  decoder : (Value) -> EventResult[Msg]?,
) -> Attribute[Msg] {
  @virtual_dom.on(event, Custom(decoder))
}

// COMMON DECODERS

///|
/// Decode `event.target.value` as a string. [on_input] is defined with it:
///
/// ```mbt nocheck
/// pub fn[Msg] on_input(tagger : (String) -> Msg) -> Attribute[Msg] {
///   stop_propagation_on("input", e => target_value(e).map(v => (tagger(v), true)))
/// }
/// ```
pub fn target_value(event : Value) -> String? {
  event.at(["target", "value"]).bind(v => v.as_string())
}

///|
/// Decode `event.target.checked` as a boolean. [on_check] is defined with it.
pub fn target_checked(event : Value) -> Bool? {
  event.at(["target", "checked"]).bind(v => v.as_bool())
}

///|
/// Decode `event.keyCode` as an integer, e.g. to build a key listener:
///
/// ```mbt nocheck
/// pub fn[Msg] on_key_up(tagger : (Int32) -> Msg) -> Attribute[Msg] {
///   on("keyup", e => key_code(e).map(tagger))
/// }
/// ```
pub fn key_code(event : Value) -> Int32? {
  event.field("keyCode").bind(v => v.as_int())
}
