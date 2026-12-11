///|
/// Defines a section in a document.
pub fn[Msg] section(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("section", attrs, children)
}

///|
/// Defines a section that contains only navigation links.
pub fn[Msg] nav(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("nav", attrs, children)
}

///|
/// Defines self-contained content that could exist independently of the rest of
/// the content.
pub fn[Msg] article(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("article", attrs, children)
}

///|
/// Defines some content loosely related to the page content. If it is removed,
/// the remaining content still makes sense.
pub fn[Msg] aside(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("aside", attrs, children)
}

///|
pub fn[Msg] h1(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("h1", attrs, children)
}

///|
pub fn[Msg] h2(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("h2", attrs, children)
}

///|
pub fn[Msg] h3(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("h3", attrs, children)
}

///|
pub fn[Msg] h4(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("h4", attrs, children)
}

///|
pub fn[Msg] h5(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("h5", attrs, children)
}

///|
pub fn[Msg] h6(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("h6", attrs, children)
}

///|
/// Defines the header of a page or section. It often contains a logo, the title
/// of the web site, and a navigational table of content.
pub fn[Msg] header(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("header", attrs, children)
}

///|
/// Defines the footer for a page or section. It often contains a copyright
/// notice, some links to legal information, or addresses to give feedback.
pub fn[Msg] footer(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("footer", attrs, children)
}

///|
/// Defines a section containing contact information.
pub fn[Msg] address(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("address", attrs, children)
}

///|
/// Defines the main or important content in the document. There is only one
/// `main` element in the document.
pub fn[Msg] main_(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("main", attrs, children)
}

///|
/// Defines a portion that should be displayed as a paragraph.
pub fn[Msg] p(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("p", attrs, children)
}

///|
/// Represents a thematic break between paragraphs of a section or article or
/// any longer content.
///
/// A void element: it takes attributes but no children.
pub fn[Msg] hr(attrs~ : Array[Attribute[Msg]] = []) -> Html[Msg] {
  @virtual_dom.node("hr", attrs, [])
}

///|
/// Indicates that its content is preformatted and that this format must be
/// preserved.
pub fn[Msg] pre(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("pre", attrs, children)
}

///|
/// Represents a content that is quoted from another source.
pub fn[Msg] blockquote(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("blockquote", attrs, children)
}

///|
/// Defines an ordered list of items.
pub fn[Msg] ol(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("ol", attrs, children)
}

///|
/// Defines an unordered list of items.
pub fn[Msg] ul(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("ul", attrs, children)
}

///|
/// Defines a item of an enumeration list.
pub fn[Msg] li(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("li", attrs, children)
}

///|
/// Defines a definition list, that is, a list of terms and their associated
/// definitions.
pub fn[Msg] dl(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("dl", attrs, children)
}

///|
/// Represents a term defined by the next `dd`.
pub fn[Msg] dt(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("dt", attrs, children)
}

///|
/// Represents the definition of the terms immediately listed before it.
pub fn[Msg] dd(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("dd", attrs, children)
}

///|
/// Represents a figure illustrated as part of the document.
pub fn[Msg] figure(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("figure", attrs, children)
}

///|
/// Represents the legend of a figure.
pub fn[Msg] figcaption(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("figcaption", attrs, children)
}

///|
/// Represents a generic container with no special meaning.
pub fn[Msg] div(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("div", attrs, children)
}

///|
/// Represents a hyperlink, linking to another resource.
pub fn[Msg] a(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("a", attrs, children)
}

///|
/// Represents emphasized text, like a stress accent.
pub fn[Msg] em(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("em", attrs, children)
}

///|
/// Represents especially important text.
pub fn[Msg] strong(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("strong", attrs, children)
}

///|
/// Represents a side comment, that is, text like a disclaimer or a copyright,
/// which is not essential to the comprehension of the document.
pub fn[Msg] small(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("small", attrs, children)
}

///|
/// Represents content that is no longer accurate or relevant.
pub fn[Msg] s(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("s", attrs, children)
}

///|
/// Represents the title of a work.
pub fn[Msg] cite(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("cite", attrs, children)
}

///|
/// Represents an inline quotation.
pub fn[Msg] q(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("q", attrs, children)
}

///|
/// Represents a term whose definition is contained in its nearest ancestor
/// content.
pub fn[Msg] dfn(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("dfn", attrs, children)
}

///|
/// Represents an abbreviation or an acronym; the expansion of the abbreviation
/// can be represented in the title attribute.
pub fn[Msg] abbr(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("abbr", attrs, children)
}

///|
/// Represents a date and time value; the machine-readable equivalent can be
/// represented in the datetime attribute.
pub fn[Msg] time(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("time", attrs, children)
}

///|
/// Represents computer code.
pub fn[Msg] code(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("code", attrs, children)
}

///|
/// Represents a variable. Specific cases where it should be used include an
/// actual mathematical expression or programming context, an identifier
/// representing a constant, a symbol identifying a physical quantity, a
/// function parameter, or a mere placeholder in prose.
pub fn[Msg] var_(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("var", attrs, children)
}

///|
/// Represents the output of a program or a computer.
pub fn[Msg] samp(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("samp", attrs, children)
}

///|
/// Represents user input, often from the keyboard, but not necessarily; it may
/// represent other input, like transcribed voice commands.
pub fn[Msg] kbd(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("kbd", attrs, children)
}

///|
/// Represent a subscript.
pub fn[Msg] sub(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("sub", attrs, children)
}

///|
/// Represent a superscript.
pub fn[Msg] sup(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("sup", attrs, children)
}

///|
/// Represents some text in an alternate voice or mood, or at least of different
/// quality, such as a taxonomic designation, a technical term, an idiomatic
/// phrase, a thought, or a ship name.
pub fn[Msg] i(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("i", attrs, children)
}

///|
/// Represents a text which to which attention is drawn for utilitarian
/// purposes. It doesn't convey extra importance and doesn't imply an alternate
/// voice.
pub fn[Msg] b(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("b", attrs, children)
}

///|
/// Represents a non-textual annotation for which the conventional presentation
/// is underlining, such labeling the text as being misspelt or labeling a
/// proper name in Chinese text.
pub fn[Msg] u(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("u", attrs, children)
}

///|
/// Represents text highlighted for reference purposes, that is for its
/// relevance in another context.
pub fn[Msg] mark(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("mark", attrs, children)
}

///|
/// Represents content to be marked with ruby annotations, short runs of text
/// presented alongside the text. This is often used in conjunction with East
/// Asian language where the annotations act as a guide for pronunciation, like
/// the Japanese furigana.
pub fn[Msg] ruby(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("ruby", attrs, children)
}

///|
/// Represents the text of a ruby annotation.
pub fn[Msg] rt(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("rt", attrs, children)
}

///|
/// Represents parenthesis around a ruby annotation, used to display the
/// annotation in an alternate way by browsers not supporting the standard
/// display for annotations.
pub fn[Msg] rp(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("rp", attrs, children)
}

///|
/// Represents text that must be isolated from its surrounding for bidirectional
/// text formatting. It allows embedding a span of text with a different, or
/// unknown, directionality.
pub fn[Msg] bdi(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("bdi", attrs, children)
}

///|
/// Represents the directionality of its children, in order to explicitly
/// override the Unicode bidirectional algorithm.
pub fn[Msg] bdo(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("bdo", attrs, children)
}

///|
/// Represents text with no specific meaning. This has to be used when no other
/// text-semantic element conveys an adequate meaning, which, in this case, is
/// often brought by global attributes like `class`, `lang`, or `dir`.
pub fn[Msg] span(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("span", attrs, children)
}

///|
/// Represents a line break.
///
/// A void element: it takes attributes but no children.
pub fn[Msg] br(attrs~ : Array[Attribute[Msg]] = []) -> Html[Msg] {
  @virtual_dom.node("br", attrs, [])
}

///|
/// Represents a line break opportunity, that is a suggested point for wrapping
/// text in order to improve readability of text split on several lines.
///
/// A void element: it takes attributes but no children.
pub fn[Msg] wbr(attrs~ : Array[Attribute[Msg]] = []) -> Html[Msg] {
  @virtual_dom.node("wbr", attrs, [])
}

///|
/// Defines an addition to the document.
pub fn[Msg] ins(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("ins", attrs, children)
}

///|
/// Defines a removal from the document.
pub fn[Msg] del(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("del", attrs, children)
}

///|
/// Represents an image.
///
/// A void element: it takes attributes but no children.
pub fn[Msg] img(attrs~ : Array[Attribute[Msg]] = []) -> Html[Msg] {
  @virtual_dom.node("img", attrs, [])
}

///|
/// Embedded an HTML document.
pub fn[Msg] iframe(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("iframe", attrs, children)
}

///|
/// Represents a integration point for an external, often non-HTML, application
/// or interactive content.
///
/// A void element: it takes attributes but no children.
pub fn[Msg] embed(attrs~ : Array[Attribute[Msg]] = []) -> Html[Msg] {
  @virtual_dom.node("embed", attrs, [])
}

///|
/// Represents an external resource, which is treated as an image, an HTML sub-
/// document, or an external resource to be processed by a plug-in.
pub fn[Msg] object(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("object", attrs, children)
}

///|
/// Defines parameters for use by plug-ins invoked by `object` elements.
///
/// A void element: it takes attributes but no children.
pub fn[Msg] param(attrs~ : Array[Attribute[Msg]] = []) -> Html[Msg] {
  @virtual_dom.node("param", attrs, [])
}

///|
/// Represents a video, the associated audio and captions, and controls.
pub fn[Msg] video(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("video", attrs, children)
}

///|
/// Represents a sound or audio stream.
pub fn[Msg] audio(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("audio", attrs, children)
}

///|
/// Allows authors to specify alternative media resources for media elements
/// like `video` or `audio`.
///
/// A void element: it takes attributes but no children.
pub fn[Msg] source(attrs~ : Array[Attribute[Msg]] = []) -> Html[Msg] {
  @virtual_dom.node("source", attrs, [])
}

///|
/// Allows authors to specify timed text track for media elements like `video`
/// or `audio`.
///
/// A void element: it takes attributes but no children.
pub fn[Msg] track(attrs~ : Array[Attribute[Msg]] = []) -> Html[Msg] {
  @virtual_dom.node("track", attrs, [])
}

///|
/// Represents a bitmap area for graphics rendering.
pub fn[Msg] canvas(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("canvas", attrs, children)
}

///|
/// Defines a mathematical formula.
pub fn[Msg] math(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("math", attrs, children)
}

///|
/// Represents data with more than one dimension.
pub fn[Msg] table(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("table", attrs, children)
}

///|
/// Represents the title of a table.
pub fn[Msg] caption(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("caption", attrs, children)
}

///|
/// Represents a set of one or more columns of a table.
pub fn[Msg] colgroup(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("colgroup", attrs, children)
}

///|
/// Represents a column of a table.
///
/// A void element: it takes attributes but no children.
pub fn[Msg] col(attrs~ : Array[Attribute[Msg]] = []) -> Html[Msg] {
  @virtual_dom.node("col", attrs, [])
}

///|
/// Represents the block of rows that describes the concrete data of a table.
pub fn[Msg] tbody(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("tbody", attrs, children)
}

///|
/// Represents the block of rows that describes the column labels of a table.
pub fn[Msg] thead(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("thead", attrs, children)
}

///|
/// Represents the block of rows that describes the column summaries of a table.
pub fn[Msg] tfoot(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("tfoot", attrs, children)
}

///|
/// Represents a row of cells in a table.
pub fn[Msg] tr(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("tr", attrs, children)
}

///|
/// Represents a data cell in a table.
pub fn[Msg] td(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("td", attrs, children)
}

///|
/// Represents a header cell in a table.
pub fn[Msg] th(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("th", attrs, children)
}

///|
/// Represents a form, consisting of controls, that can be submitted to a server
/// for processing.
pub fn[Msg] form(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("form", attrs, children)
}

///|
/// Represents a set of controls.
pub fn[Msg] fieldset(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("fieldset", attrs, children)
}

///|
/// Represents the caption for a `fieldset`.
pub fn[Msg] legend(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("legend", attrs, children)
}

///|
/// Represents the caption of a form control.
pub fn[Msg] label(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("label", attrs, children)
}

///|
/// Represents a typed data field allowing the user to edit the data.
///
/// A void element: it takes attributes but no children.
pub fn[Msg] input(attrs~ : Array[Attribute[Msg]] = []) -> Html[Msg] {
  @virtual_dom.node("input", attrs, [])
}

///|
/// Represents a button.
pub fn[Msg] button(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("button", attrs, children)
}

///|
/// Represents a control allowing selection among a set of options.
pub fn[Msg] select(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("select", attrs, children)
}

///|
/// Represents a set of predefined options for other controls.
pub fn[Msg] datalist(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("datalist", attrs, children)
}

///|
/// Represents a set of options, logically grouped.
pub fn[Msg] optgroup(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("optgroup", attrs, children)
}

///|
/// Represents an option in a `select` element or a suggestion of a `datalist`
/// element.
pub fn[Msg] option(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("option", attrs, children)
}

///|
/// Represents a multiline text edit control.
pub fn[Msg] textarea(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("textarea", attrs, children)
}

///|
/// Represents the result of a calculation.
pub fn[Msg] output(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("output", attrs, children)
}

///|
/// Represents the completion progress of a task.
pub fn[Msg] progress(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("progress", attrs, children)
}

///|
/// Represents a scalar measurement (or a fractional value), within a known
/// range.
pub fn[Msg] meter(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("meter", attrs, children)
}

///|
/// Represents a widget from which the user can obtain additional information or
/// controls.
pub fn[Msg] details(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("details", attrs, children)
}

///|
/// Represents a summary, caption, or legend for a given `details`.
pub fn[Msg] summary(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("summary", attrs, children)
}

///|
/// Represents a command that the user can invoke.
pub fn[Msg] menuitem(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("menuitem", attrs, children)
}

///|
/// Represents a list of commands.
pub fn[Msg] menu(
  attrs~ : Array[Attribute[Msg]] = [],
  children : Array[Html[Msg]],
) -> Html[Msg] {
  @virtual_dom.node("menu", attrs, children)
}
