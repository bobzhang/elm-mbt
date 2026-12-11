// Port of `elm/html`'s `Html.Attributes` module.
//
// Helper functions for HTML attributes, organized roughly by category. As in
// Elm, most helpers set a JavaScript *property* (e.g. `class` sets
// `className`), while some set an HTML *attribute*.

///|
/// Specify a style:
///
/// ```mbt nocheck
/// div(attrs=[style("background-color", "red"), style("height", "90px")], [
///   text("Hello!"),
/// ])
/// ```
///
/// Best practice is to keep most styling in CSS files, so use this lightly.
pub fn[Msg] style(name : String, value : String) -> Attribute[Msg] {
  @virtual_dom.style(name, value)
}

///|
/// Build a space-separated class attribute. Each class is included when the
/// boolean paired with it is `true`:
///
/// ```mbt nocheck
/// div(attrs=[class_list([("notice", true), ("notice-seen", seen)])], [...])
/// ```
pub fn[Msg] class_list(classes : Array[(String, Bool)]) -> Attribute[Msg] {
  class(classes.filter(c => c.1).map(c => c.0).join(" "))
}

///|
/// Create a *property*, like saying `domNode.className = 'greeting'` in
/// JavaScript: `property("className", Json::string("greeting"))`.
pub fn[Msg] property(name : String, value : Json) -> Attribute[Msg] {
  @virtual_dom.property(name, value)
}

///|
/// Create an *attribute*, like saying
/// `domNode.setAttribute('class', 'greeting')` in JavaScript:
/// `attribute("class", "greeting")`.
pub fn[Msg] attribute(name : String, value : String) -> Attribute[Msg] {
  @virtual_dom.attribute(name, value)
}

///|
/// Transform the messages produced by an `Attribute`.
pub fn[A, B] map(attr : Attribute[A], f : (A) -> B) -> Attribute[B] {
  attr.map(f)
}

///|
fn[Msg] string_property(key : String, value : String) -> Attribute[Msg] {
  @virtual_dom.property(key, Json::string(value))
}

///|
fn[Msg] bool_property(key : String, value : Bool) -> Attribute[Msg] {
  @virtual_dom.property(key, Json::boolean(value))
}

///|
/// Defines a keyboard shortcut to activate or add focus to the element.
pub fn[Msg] accesskey(c : Char) -> Attribute[Msg] {
  string_property("accessKey", c.to_string())
}

///|
/// Indicates whether a `form` or an `input` can have their values
/// automatically completed by the browser.
pub fn[Msg] autocomplete(b : Bool) -> Attribute[Msg] {
  string_property("autocomplete", if b { "on" } else { "off" })
}

///|
/// Often used with CSS to style elements with common properties.
pub fn[Msg] class(value : String) -> Attribute[Msg] {
  string_property("className", value)
}

///|
/// Indicates the relevance of an element.
pub fn[Msg] hidden(b : Bool) -> Attribute[Msg] {
  bool_property("hidden", b)
}

///|
/// Often used with CSS to style a specific element. The value of this attribute
/// must be unique.
pub fn[Msg] id(value : String) -> Attribute[Msg] {
  string_property("id", value)
}

///|
/// Text to be displayed in a tooltip when hovering over the element.
pub fn[Msg] title(value : String) -> Attribute[Msg] {
  string_property("title", value)
}

///|
/// Indicates whether the element's content is editable.
pub fn[Msg] contenteditable(b : Bool) -> Attribute[Msg] {
  bool_property("contentEditable", b)
}

///|
/// Defines the ID of a `menu` element which will serve as the element's context
/// menu.
pub fn[Msg] contextmenu(value : String) -> Attribute[Msg] {
  @virtual_dom.attribute("contextmenu", value)
}

///|
/// Defines the text direction. Allowed values are ltr (Left-To-Right) or rtl
/// (Right-To-Left).
pub fn[Msg] dir(value : String) -> Attribute[Msg] {
  string_property("dir", value)
}

///|
/// Defines whether the element can be dragged.
pub fn[Msg] draggable(value : String) -> Attribute[Msg] {
  @virtual_dom.attribute("draggable", value)
}

///|
/// Indicates that the element accept the dropping of content on it.
pub fn[Msg] dropzone(value : String) -> Attribute[Msg] {
  string_property("dropzone", value)
}

///|
pub fn[Msg] itemprop(value : String) -> Attribute[Msg] {
  @virtual_dom.attribute("itemprop", value)
}

///|
/// Defines the language used in the element.
pub fn[Msg] lang(value : String) -> Attribute[Msg] {
  string_property("lang", value)
}

///|
/// Indicates whether spell checking is allowed for the element.
pub fn[Msg] spellcheck(b : Bool) -> Attribute[Msg] {
  bool_property("spellcheck", b)
}

///|
/// Overrides the browser's default tab order and follows the one specified
/// instead.
pub fn[Msg] tabindex(n : Int32) -> Attribute[Msg] {
  @virtual_dom.attribute("tabIndex", n.to_string())
}

///|
/// The URL of the embeddable content. For `audio`, `embed`, `iframe`, `img`,
/// `input`, `script`, `source`, `track`, and `video`.
pub fn[Msg] src(value : String) -> Attribute[Msg] {
  string_property("src", @virtual_dom.no_javascript_or_html_uri(value))
}

///|
/// Declare the height of a `canvas`, `embed`, `iframe`, `img`, `input`,
/// `object`, or `video`.
pub fn[Msg] height(n : Int32) -> Attribute[Msg] {
  @virtual_dom.attribute("height", n.to_string())
}

///|
/// Declare the width of a `canvas`, `embed`, `iframe`, `img`, `input`,
/// `object`, or `video`.
pub fn[Msg] width(n : Int32) -> Attribute[Msg] {
  @virtual_dom.attribute("width", n.to_string())
}

///|
/// Alternative text in case an image can't be displayed. Works with `img`,
/// `area`, and `input`.
pub fn[Msg] alt(value : String) -> Attribute[Msg] {
  string_property("alt", value)
}

///|
/// The `audio` or `video` should play as soon as possible.
pub fn[Msg] autoplay(b : Bool) -> Attribute[Msg] {
  bool_property("autoplay", b)
}

///|
/// Indicates whether the browser should show playback controls for the `audio`
/// or `video`.
pub fn[Msg] controls(b : Bool) -> Attribute[Msg] {
  bool_property("controls", b)
}

///|
/// Indicates whether the `audio` or `video` should start playing from the start
/// when it's finished.
pub fn[Msg] loop_(b : Bool) -> Attribute[Msg] {
  bool_property("loop", b)
}

///|
/// Control how much of an `audio` or `video` resource should be preloaded.
pub fn[Msg] preload(value : String) -> Attribute[Msg] {
  string_property("preload", value)
}

///|
/// A URL indicating a poster frame to show until the user plays or seeks the
/// `video`.
pub fn[Msg] poster(value : String) -> Attribute[Msg] {
  string_property("poster", value)
}

///|
/// Indicates that the `track` should be enabled unless the user's preferences
/// indicate something different.
pub fn[Msg] default(b : Bool) -> Attribute[Msg] {
  bool_property("default", b)
}

///|
/// Specifies the kind of text `track`.
pub fn[Msg] kind(value : String) -> Attribute[Msg] {
  string_property("kind", value)
}

///|
/// A two letter language code indicating the language of the `track` text data.
pub fn[Msg] srclang(value : String) -> Attribute[Msg] {
  string_property("srclang", value)
}

///|
/// A space separated list of security restrictions you'd like to lift for an
/// `iframe`.
pub fn[Msg] sandbox(value : String) -> Attribute[Msg] {
  string_property("sandbox", value)
}

///|
pub fn[Msg] srcdoc(value : String) -> Attribute[Msg] {
  string_property("srcdoc", value)
}

///|
/// Defines the type of a `button`, `checkbox`, `input`, `embed`, `menu`,
/// `object`, `script`, `source`, or `style`.
pub fn[Msg] type_(value : String) -> Attribute[Msg] {
  string_property("type", value)
}

///|
/// Defines a default value which will be displayed in a `button`, `option`,
/// `input`, `li`, `meter`, `progress`, or `param`.
pub fn[Msg] value(value : String) -> Attribute[Msg] {
  string_property("value", value)
}

///|
/// Indicates whether an `input` of type checkbox is checked.
pub fn[Msg] checked(b : Bool) -> Attribute[Msg] {
  bool_property("checked", b)
}

///|
/// Provides a hint to the user of what can be entered into an `input` or
/// `textarea`.
pub fn[Msg] placeholder(value : String) -> Attribute[Msg] {
  string_property("placeholder", value)
}

///|
/// Defines which `option` will be selected on page load.
pub fn[Msg] selected(b : Bool) -> Attribute[Msg] {
  bool_property("selected", b)
}

///|
/// List of types the server accepts, typically a file type. For `form` and
/// `input`.
pub fn[Msg] accept(value : String) -> Attribute[Msg] {
  string_property("accept", value)
}

///|
/// List of supported charsets in a `form`.
pub fn[Msg] accept_charset(value : String) -> Attribute[Msg] {
  string_property("acceptCharset", value)
}

///|
/// The URI of a program that processes the information submitted via a `form`.
pub fn[Msg] action(value : String) -> Attribute[Msg] {
  string_property("action", @virtual_dom.no_javascript_uri(value))
}

///|
/// The element should be automatically focused after the page loaded. For
/// `button`, `input`, `select`, and `textarea`.
pub fn[Msg] autofocus(b : Bool) -> Attribute[Msg] {
  bool_property("autofocus", b)
}

///|
/// Indicates whether the user can interact with a `button`, `fieldset`,
/// `input`, `optgroup`, `option`, `select` or `textarea`.
pub fn[Msg] disabled(b : Bool) -> Attribute[Msg] {
  bool_property("disabled", b)
}

///|
/// How `form` data should be encoded when submitted with the POST method.
/// Options include: application/x-www-form-urlencoded, multipart/form-data, and
/// text/plain.
pub fn[Msg] enctype(value : String) -> Attribute[Msg] {
  string_property("enctype", value)
}

///|
/// Associates an `input` with a `datalist` tag. The datalist gives some pre-
/// defined options to suggest to the user as they interact with an input. The
/// value of the list attribute must match the id of a `datalist` node. For
/// `input`.
pub fn[Msg] list(value : String) -> Attribute[Msg] {
  @virtual_dom.attribute("list", value)
}

///|
/// Defines the minimum number of characters allowed in an `input` or
/// `textarea`.
pub fn[Msg] minlength(n : Int32) -> Attribute[Msg] {
  @virtual_dom.attribute("minLength", n.to_string())
}

///|
/// Defines the maximum number of characters allowed in an `input` or
/// `textarea`.
pub fn[Msg] maxlength(n : Int32) -> Attribute[Msg] {
  @virtual_dom.attribute("maxlength", n.to_string())
}

///|
/// Defines which HTTP method to use when submitting a `form`. Can be GET
/// (default) or POST.
pub fn[Msg] method_(value : String) -> Attribute[Msg] {
  string_property("method", value)
}

///|
/// Indicates whether multiple values can be entered in an `input` of type email
/// or file. Can also indicate that you can `select` many options.
pub fn[Msg] multiple(b : Bool) -> Attribute[Msg] {
  bool_property("multiple", b)
}

///|
/// Name of the element. For example used by the server to identify the fields
/// in form submits. For `button`, `form`, `fieldset`, `iframe`, `input`,
/// `object`, `output`, `select`, `textarea`, `map`, `meta`, and `param`.
pub fn[Msg] name(value : String) -> Attribute[Msg] {
  string_property("name", value)
}

///|
/// This attribute indicates that a `form` shouldn't be validated when
/// submitted.
pub fn[Msg] novalidate(b : Bool) -> Attribute[Msg] {
  bool_property("noValidate", b)
}

///|
/// Defines a regular expression which an `input`'s value will be validated
/// against.
pub fn[Msg] pattern(value : String) -> Attribute[Msg] {
  string_property("pattern", value)
}

///|
/// Indicates whether an `input` or `textarea` can be edited.
pub fn[Msg] readonly_(b : Bool) -> Attribute[Msg] {
  bool_property("readOnly", b)
}

///|
/// Indicates whether this element is required to fill out or not. For `input`,
/// `select`, and `textarea`.
pub fn[Msg] required(b : Bool) -> Attribute[Msg] {
  bool_property("required", b)
}

///|
/// For `input` specifies the width of an input in characters.
///
/// For `select` specifies the number of visible options in a drop-down list.
pub fn[Msg] size(n : Int32) -> Attribute[Msg] {
  @virtual_dom.attribute("size", n.to_string())
}

///|
/// The element ID described by this `label` or the element IDs that are used
/// for an `output`.
pub fn[Msg] for_(value : String) -> Attribute[Msg] {
  string_property("htmlFor", value)
}

///|
/// Indicates the element ID of the `form` that owns this particular `button`,
/// `fieldset`, `input`, `label`, `meter`, `object`, `output`, `progress`,
/// `select`, or `textarea`.
pub fn[Msg] form(value : String) -> Attribute[Msg] {
  @virtual_dom.attribute("form", value)
}

///|
/// Indicates the maximum value allowed. When using an input of type number or
/// date, the max value must be a number or date. For `input`, `meter`, and
/// `progress`.
pub fn[Msg] max(value : String) -> Attribute[Msg] {
  string_property("max", value)
}

///|
/// Indicates the minimum value allowed. When using an input of type number or
/// date, the min value must be a number or date. For `input` and `meter`.
pub fn[Msg] min(value : String) -> Attribute[Msg] {
  string_property("min", value)
}

///|
/// Add a step size to an `input`. Use `step("any")` to allow any floating-point
/// number to be used in the input.
pub fn[Msg] step(value : String) -> Attribute[Msg] {
  string_property("step", value)
}

///|
/// Defines the number of columns in a `textarea`.
pub fn[Msg] cols(n : Int32) -> Attribute[Msg] {
  @virtual_dom.attribute("cols", n.to_string())
}

///|
/// Defines the number of rows in a `textarea`.
pub fn[Msg] rows(n : Int32) -> Attribute[Msg] {
  @virtual_dom.attribute("rows", n.to_string())
}

///|
/// Indicates whether the text should be wrapped in a `textarea`. Possible
/// values are "hard" and "soft".
pub fn[Msg] wrap(value : String) -> Attribute[Msg] {
  string_property("wrap", value)
}

///|
/// When an `img` is a descendant of an `a` tag, the `ismap` attribute indicates
/// that the click location should be added to the parent `a`'s href as a query
/// string.
pub fn[Msg] ismap(b : Bool) -> Attribute[Msg] {
  bool_property("isMap", b)
}

///|
/// Specify the hash name reference of a `map` that should be used for an `img`
/// or `object`. A hash name reference is a hash symbol followed by the
/// element's name or id. E.g. `"#planet-map"`.
pub fn[Msg] usemap(value : String) -> Attribute[Msg] {
  string_property("useMap", value)
}

///|
/// Declare the shape of the clickable area in an `a` or `area`. Valid values
/// include: default, rect, circle, poly. This attribute can be paired with
/// `coords` to create more particular shapes.
pub fn[Msg] shape(value : String) -> Attribute[Msg] {
  string_property("shape", value)
}

///|
/// A set of values specifying the coordinates of the hot-spot region in an
/// `area`. Needs to be paired with a `shape` attribute to be meaningful.
pub fn[Msg] coords(value : String) -> Attribute[Msg] {
  string_property("coords", value)
}

///|
/// Specifies the horizontal alignment of a `caption`, `col`, `colgroup`, `hr`,
/// `iframe`, `img`, `table`, `tbody`, `td`, `tfoot`, `th`, `thead`, or `tr`.
pub fn[Msg] align(value : String) -> Attribute[Msg] {
  string_property("align", value)
}

///|
/// Contains a URI which points to the source of the quote or change in a
/// `blockquote`, `del`, `ins`, or `q`.
pub fn[Msg] cite(value : String) -> Attribute[Msg] {
  string_property("cite", value)
}

///|
/// The URL of a linked resource, such as `a`, `area`, `base`, or `link`.
pub fn[Msg] href(value : String) -> Attribute[Msg] {
  string_property("href", @virtual_dom.no_javascript_uri(value))
}

///|
/// Specify where the results of clicking an `a`, `area`, `base`, or `form`
/// should appear. Possible special values include `"_blank"` (a new window
/// or tab), `"_self"` (the same frame, the default), `"_parent"` (the parent
/// frame) and `"_top"` (the full body of the window).
///
/// You can also give the name of any `frame` you have created.
pub fn[Msg] target(value : String) -> Attribute[Msg] {
  string_property("target", value)
}

///|
/// Indicates that clicking an `a` and `area` will download the resource
/// directly. The `String` argument determins the name of the downloaded file.
/// Say the file you are serving is named `hats.json`: `download("")` keeps
/// `hats.json`, while `download("my-hats.json")` saves `my-hats.json`.
///
/// The empty `String` says to just name it whatever it was called on the
/// server.
pub fn[Msg] download(value : String) -> Attribute[Msg] {
  string_property("download", value)
}

///|
/// Two-letter language code of the linked resource of an `a`, `area`, or
/// `link`.
pub fn[Msg] hreflang(value : String) -> Attribute[Msg] {
  string_property("hreflang", value)
}

///|
/// Specifies a hint of the target media of a `a`, `area`, `link`, `source`, or
/// `style`.
pub fn[Msg] media(value : String) -> Attribute[Msg] {
  @virtual_dom.attribute("media", value)
}

///|
/// Specify a URL to send a short POST request to when the user clicks on an `a`
/// or `area`. Useful for monitoring and tracking.
pub fn[Msg] ping(value : String) -> Attribute[Msg] {
  string_property("ping", value)
}

///|
/// Specifies the relationship of the target object to the link object. For `a`,
/// `area`, `link`.
pub fn[Msg] rel(value : String) -> Attribute[Msg] {
  @virtual_dom.attribute("rel", value)
}

///|
/// Indicates the date and time associated with the element. For `del`, `ins`,
/// `time`.
pub fn[Msg] datetime(value : String) -> Attribute[Msg] {
  @virtual_dom.attribute("datetime", value)
}

///|
/// Indicates whether this date and time is the date of the nearest `article`
/// ancestor element. For `time`.
pub fn[Msg] pubdate(value : String) -> Attribute[Msg] {
  @virtual_dom.attribute("pubdate", value)
}

///|
/// Indicates whether an ordered list `ol` should be displayed in a descending
/// order instead of a ascending.
pub fn[Msg] reversed(b : Bool) -> Attribute[Msg] {
  bool_property("reversed", b)
}

///|
/// Defines the first number of an ordered list if you want it to be something
/// besides 1.
pub fn[Msg] start(n : Int32) -> Attribute[Msg] {
  string_property("start", n.to_string())
}

///|
/// The colspan attribute defines the number of columns a cell should span. For
/// `td` and `th`.
pub fn[Msg] colspan(n : Int32) -> Attribute[Msg] {
  @virtual_dom.attribute("colspan", n.to_string())
}

///|
/// A space separated list of element IDs indicating which `th` elements are
/// headers for this cell. For `td` and `th`.
pub fn[Msg] headers(value : String) -> Attribute[Msg] {
  string_property("headers", value)
}

///|
/// Defines the number of rows a table cell should span over. For `td` and `th`.
pub fn[Msg] rowspan(n : Int32) -> Attribute[Msg] {
  @virtual_dom.attribute("rowspan", n.to_string())
}

///|
/// Specifies the scope of a header cell `th`. Possible values are: col, row,
/// colgroup, rowgroup.
pub fn[Msg] scope(value : String) -> Attribute[Msg] {
  string_property("scope", value)
}

///|
/// Specifies the URL of the cache manifest for an `html` tag.
pub fn[Msg] manifest(value : String) -> Attribute[Msg] {
  @virtual_dom.attribute("manifest", value)
}
