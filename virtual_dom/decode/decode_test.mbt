///|
fn v(j : Json) -> @virtual_dom.Value {
  @virtual_dom.Value::from_json(j)
}

///|
test "field, at and map2" {
  let event = v({
    "offsetX": 12.5,
    "offsetY": 4,
    "target": { "value": "hi", "checked": true },
  })
  let point = @decode.map2(
    @decode.field("offsetX", @decode.double),
    @decode.field("offsetY", @decode.double),
    (x, y) => (x, y),
  )
  debug_inspect(point(event), content="Some((12.5, 4))")
  debug_inspect(
    @decode.at(["target", "value"], @decode.string)(event),
    content="Some(\"hi\")",
  )
  debug_inspect(@decode.field("missing", @decode.double)(event), content="None")
  debug_inspect(@decode.field("offsetX", @decode.int)(event), content="None")
}

///|
test "one_of, and_then, filter" {
  let key = @decode.field("key", @decode.string)
  let enter = @decode.filter(key, k => k == "Enter")
  debug_inspect(enter(v({ "key": "Enter" })), content="Some(\"Enter\")")
  debug_inspect(enter(v({ "key": "a" })), content="None")
  let shape = @decode.and_then(@decode.field("kind", @decode.string), kind => {
    match kind {
      "circle" =>
        @decode.map(@decode.field("r", @decode.double), r => "circle \{r}")
      "square" =>
        @decode.map(@decode.field("side", @decode.double), s => "square \{s}")
      _ => @decode.fail()
    }
  })
  debug_inspect(
    shape(v({ "kind": "circle", "r": 2 })),
    content="Some(\"circle 2\")",
  )
  debug_inspect(shape(v({ "kind": "blob" })), content="None")
  let num_or_text = @decode.one_of([
    @decode.map(@decode.double, d => "number \{d}"),
    @decode.string,
  ])
  debug_inspect(num_or_text(v(3)), content="Some(\"number 3\")")
  debug_inspect(num_or_text(v("x")), content="Some(\"x\")")
}

///|
test "array, nullable, maybe, index, succeed" {
  debug_inspect(
    @decode.array(@decode.int)(v([1, 2, 3])),
    content="Some([1, 2, 3])",
  )
  debug_inspect(@decode.array(@decode.int)(v([1, "x"])), content="None")
  debug_inspect(
    @decode.nullable(@decode.int)(v(Json::null())),
    content="Some(None)",
  )
  debug_inspect(@decode.nullable(@decode.int)(v(5)), content="Some(Some(5))")
  debug_inspect(@decode.maybe(@decode.int)(v("x")), content="Some(None)")
  debug_inspect(
    @decode.index(1, @decode.string)(v(["a", "b"])),
    content="Some(\"b\")",
  )
  debug_inspect(@decode.succeed(7)(v(Json::null())), content="Some(7)")
}
