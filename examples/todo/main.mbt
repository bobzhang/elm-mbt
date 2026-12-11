// A todo list written with the elm/html port: text input (`on_input`),
// form submission (`on_submit`, default prevented), checkboxes (`on_check`)
// and a keyed list, so items keep their DOM nodes when others are removed.

///|
using @html {
  type Html,
  text,
  div,
  h1,
  form,
  input,
  button,
  label,
  span,
  footer,
  p,
}

///|
#derive(Eq)
struct Item {
  id : Int32
  title : String
  done : Bool
}

///|
#derive(Eq)
enum Filter {
  All
  Active
  Completed
}

///|
#derive(Eq)
struct Model {
  draft : String
  items : Array[Item]
  next_id : Int32
  filter : Filter
}

///|
enum Msg {
  Typed(String)
  Add
  Toggle(Int32, Bool)
  Remove(Int32)
  ClearCompleted
  Show(Filter)
}

///|
fn update(model : Model, msg : Msg) -> Model {
  match msg {
    Typed(s) => { ..model, draft: s, }
    Add => {
      let title = model.draft.trim().to_owned()
      if title == "" {
        return model
      }
      {
        ..model,
        draft: "",
        items: [..model.items, { id: model.next_id, title, done: false, }],
        next_id: model.next_id + 1,
      }
    }
    Toggle(id, done) =>
      {
        ..model,
        items: model.items.map(it => {
          if it.id == id {
            { ..it, done, }
          } else {
            it
          }
        }),
      }
    Remove(id) => { ..model, items: model.items.filter(it => it.id != id), }
    ClearCompleted => { ..model, items: model.items.filter(it => !it.done), }
    Show(filter) => { ..model, filter, }
  }
}

///|
fn view_item(item : Item) -> Html[Msg] {
  @html.li(attrs=[@ha.class(if item.done { "item done" } else { "item" })], [
    label([
      input(attrs=[
        @ha.type_("checkbox"),
        @ha.checked(item.done),
        @he.on_check(done => Toggle(item.id, done)),
      ]),
      span([text(item.title)]),
    ]),
    button(attrs=[@ha.class("remove"), @he.on_click(Remove(item.id))], [
      text("×"),
    ]),
  ])
}

///|
fn filter_button(current : Filter, filter : Filter, name : String) -> Html[Msg] {
  button(
    attrs=[
      @ha.class(if current == filter { "filter selected" } else { "filter" }),
      @he.on_click(Show(filter)),
    ],
    [text(name)],
  )
}

///|
fn view(model : Model) -> Html[Msg] {
  let visible = model.items.filter(it => {
    match model.filter {
      All => true
      Active => !it.done
      Completed => it.done
    }
  })
  let left = model.items.filter(it => !it.done).length()
  div(attrs=[@ha.class("demo todo")], [
    h1([text("todos")]),
    form(attrs=[@he.on_submit(Add)], [
      input(attrs=[
        @ha.placeholder("What needs to be done?"),
        @ha.value(model.draft),
        @ha.autofocus(true),
        @he.on_input(s => Typed(s)),
      ]),
      button(attrs=[@ha.type_("submit")], [text("Add")]),
    ]),
    @hk.ul(
      attrs=[@ha.class("items")],
      visible.map(it => ("todo-\{it.id}", view_item(it))),
    ),
    footer([
      span([text("\{left} item\{if left == 1 { "" } else { "s" }} left")]),
      filter_button(model.filter, All, "All"),
      filter_button(model.filter, Active, "Active"),
      filter_button(model.filter, Completed, "Completed"),
      button(attrs=[@ha.class("clear"), @he.on_click(ClearCompleted)], [
        text("Clear completed"),
      ]),
    ]),
    p(attrs=[@ha.class("readout")], [
      text("Rendered with bobzhang/html; rabbita patches the DOM."),
    ]),
  ])
}

///|
fn main {
  let model = {
    draft: "",
    items: [
      { id: 0, title: "Port elm/svg to MoonBit", done: true, },
      { id: 1, title: "Port elm-charts", done: true, },
      { id: 2, title: "Publish to mooncakes.io", done: false, },
    ],
    next_id: 3,
    filter: All,
  }
  @rabbita.elmish(
    model~,
    update=(model, msg, _) => (update(model, msg), @cmd.none),
    view=(model, emit) => view(model).to_rabbita(emit),
  ).mount("app")
}
