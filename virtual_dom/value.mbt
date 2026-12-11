// An event object handed to event decoders.
//
// On the JS backend it wraps the live DOM event, so `field`/`at` read
// properties of the real event (`event.target.value`, `event.clientX`, ...).
// On other backends it wraps a `Json` value; build one with
// `Value::from_json` to test decoders.

///|
#cfg(target="js")
#external
type JsValue

///|
/// A dynamically typed value, usually a DOM event, read by event decoders
/// (a lightweight stand-in for Elm's `Json.Decode.Value`).
#cfg(target="js")
pub struct Value {
  priv raw : JsValue
}

///|
/// A dynamically typed value, usually a DOM event, read by event decoders
/// (a lightweight stand-in for Elm's `Json.Decode.Value`).
#cfg(not(target="js"))
pub struct Value {
  priv json : Json
}

// ---------------------------------------------------------------------------
// JS backend

///|
#cfg(target="js")
extern "js" fn js_get(obj : JsValue, key : String) -> JsValue =
  #|(o, k) => (o === null || o === undefined) ? undefined : o[k]

///|
#cfg(target="js")
extern "js" fn js_index(obj : JsValue, i : Int32) -> JsValue =
  #|(o, i) => Array.isArray(o) ? o[i] : undefined

///|
#cfg(target="js")
extern "js" fn js_length(obj : JsValue) -> Int32 =
  #|(o) => Array.isArray(o) ? o.length : -1

///|
#cfg(target="js")
extern "js" fn js_kind(v : JsValue) -> Int32 =
  #|(v) => v === undefined ? 0 : v === null ? 1 : typeof v === "boolean" ? 2 : typeof v === "number" ? 3 : typeof v === "string" ? 4 : 5

///|
#cfg(target="js")
extern "js" fn js_as_string(v : JsValue) -> String = "(v) => v"

///|
#cfg(target="js")
extern "js" fn js_as_double(v : JsValue) -> Double = "(v) => v"

///|
#cfg(target="js")
extern "js" fn js_as_bool_int(v : JsValue) -> Int32 = "(v) => v ? 1 : 0"

///|
#cfg(target="js")
extern "js" fn js_parse(s : String) -> JsValue = "(s) => JSON.parse(s)"

///|
#cfg(target="js")
fn[T] unsafe_to_js(x : T) -> JsValue = "%identity"

///|
#cfg(target="js")
fn Value::wrap(v : JsValue) -> Value? {
  if js_kind(v) == 0 {
    None
  } else {
    Some({ raw: v, })
  }
}

///|
/// Wrap a JSON value, e.g. to test an event decoder.
#cfg(target="js")
pub fn Value::from_json(json : Json) -> Value {
  { raw: js_parse(json.stringify()), }
}

///|
/// Wrap a raw host object (a DOM event on the JS backend).
#cfg(target="js")
pub fn[T] Value::from_host(x : T) -> Value {
  { raw: unsafe_to_js(x), }
}

///|
/// Read a field of an object; `None` if it is missing or `undefined`.
#cfg(target="js")
pub fn Value::field(self : Value, name : String) -> Value? {
  Value::wrap(js_get(self.raw, name))
}

///|
/// Read the `i`-th element of an array.
#cfg(target="js")
pub fn Value::index(self : Value, i : Int32) -> Value? {
  Value::wrap(js_index(self.raw, i))
}

///|
/// The elements of an array, or `None` if the value is not an array.
#cfg(target="js")
pub fn Value::as_array(self : Value) -> Array[Value]? {
  let n = js_length(self.raw)
  if n < 0 {
    return None
  }
  Some(Array::makei(n, i => { raw: js_index(self.raw, i), }))
}

///|
#cfg(target="js")
pub fn Value::as_string(self : Value) -> String? {
  if js_kind(self.raw) == 4 {
    Some(js_as_string(self.raw))
  } else {
    None
  }
}

///|
#cfg(target="js")
pub fn Value::as_double(self : Value) -> Double? {
  if js_kind(self.raw) == 3 {
    Some(js_as_double(self.raw))
  } else {
    None
  }
}

///|
#cfg(target="js")
pub fn Value::as_bool(self : Value) -> Bool? {
  if js_kind(self.raw) == 2 {
    Some(js_as_bool_int(self.raw) != 0)
  } else {
    None
  }
}

///|
#cfg(target="js")
pub fn Value::is_null(self : Value) -> Bool {
  js_kind(self.raw) == 1
}

// ---------------------------------------------------------------------------
// Other backends: backed by Json

///|
/// Wrap a JSON value, e.g. to test an event decoder.
#cfg(not(target="js"))
pub fn Value::from_json(json : Json) -> Value {
  { json, }
}

///|
/// Wrap a raw host object. Outside the JS backend there are no host
/// objects, so this yields `null`.
#cfg(not(target="js"))
pub fn[T] Value::from_host(x : T) -> Value {
  ignore(x)
  { json: Json::null(), }
}

///|
/// Read a field of an object; `None` if it is missing.
#cfg(not(target="js"))
pub fn Value::field(self : Value, name : String) -> Value? {
  match self.json {
    Object(map) => map.get(name).map(json => { json, })
    _ => None
  }
}

///|
/// Read the `i`-th element of an array.
#cfg(not(target="js"))
pub fn Value::index(self : Value, i : Int32) -> Value? {
  match self.json {
    Array(xs) if i >= 0 && i < xs.length() => Some({ json: xs[i], })
    _ => None
  }
}

///|
/// The elements of an array, or `None` if the value is not an array.
#cfg(not(target="js"))
pub fn Value::as_array(self : Value) -> Array[Value]? {
  match self.json {
    Array(xs) => Some(xs.map(json => { json, }))
    _ => None
  }
}

///|
#cfg(not(target="js"))
pub fn Value::as_string(self : Value) -> String? {
  match self.json {
    String(s) => Some(s)
    _ => None
  }
}

///|
#cfg(not(target="js"))
pub fn Value::as_double(self : Value) -> Double? {
  match self.json {
    Number(n, ..) => Some(n)
    _ => None
  }
}

///|
#cfg(not(target="js"))
pub fn Value::as_bool(self : Value) -> Bool? {
  match self.json {
    True => Some(true)
    False => Some(false)
    _ => None
  }
}

///|
#cfg(not(target="js"))
pub fn Value::is_null(self : Value) -> Bool {
  self.json is Null
}

// ---------------------------------------------------------------------------
// Shared

///|
/// Follow a path of fields: `event.at(["target", "value"])`.
pub fn Value::at(self : Value, path : Array[String]) -> Value? {
  let mut cur = self
  for name in path {
    match cur.field(name) {
      Some(v) => cur = v
      None => return None
    }
  }
  Some(cur)
}

///|
/// The value as an `Int`; `None` unless it is a whole number in range.
pub fn Value::as_int(self : Value) -> Int32? {
  match self.as_double() {
    Some(d) if d == d.floor() && d >= -2147483648.0 && d <= 2147483647.0 =>
      Some(d.to_int())
    _ => None
  }
}
