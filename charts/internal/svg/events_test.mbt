///|
let plane : @svg.Plane = {
  x: {
    length: 200,
    margin_min: 0,
    margin_max: 0,
    data_min: 0,
    data_max: 10,
    min: 0,
    max: 10,
    flip: false,
  },
  y: {
    length: 100,
    margin_min: 0,
    margin_max: 0,
    data_min: 0,
    data_max: 10,
    min: 0,
    max: 10,
    flip: false,
  },
}

///|
/// A mouse event whose target is an SVG element (no offset properties)
/// inside a container div, which is rendered at half its size and lives
/// inside a scrolled body.
let event : Json = {
  "pageX": 70,
  "pageY": 45,
  "target": {
    "tagName": "rect",
    "parentElement": {
      "offsetWidth": 100,
      "offsetHeight": 50,
      "offsetLeft": 30,
      "offsetTop": 25,
      "scrollLeft": 0,
      "scrollTop": 0,
      "offsetParent": {
        "offsetLeft": 0,
        "offsetTop": 0,
        "scrollLeft": 10,
        "scrollTop": 5,
        "offsetParent": null,
      },
    },
  },
}

///|
test "decode position walks up to an HTML element" {
  let target = @vd.Value::from_json(event).field("target").unwrap()
  debug_inspect(
    @svg.decode_position(target),
    content="Some({ top: 20, left: 20, width: 100, height: 50 })",
  )
}

///|
test "decoder converts to cartesian coordinates of the scaled chart" {
  let decode = @svg.decoder(plane, (_, new_plane, point) => {
    (new_plane.x.length, new_plane.y.length, point)
  })
  // Mouse at (50, 25) within the 100x50 box: the middle of the chart.
  debug_inspect(
    decode(@vd.Value::from_json(event)),
    content="Some((100, 50, { x: 5, y: 5 }))",
  )
}

///|
test "decoder fails without a positioned element" {
  let decode = @svg.decoder(plane, (_, _, point) => point)
  debug_inspect(
    decode(@vd.Value::from_json({ "pageX": 1, "pageY": 2, "target": null })),
    content="None",
  )
}
