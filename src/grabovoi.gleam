import gleam/list
import gleam/string
import grabovoi/browser
import grabovoi/codec
import grabovoi/history.{type Entry, Entry}
import grabovoi/recent
import lustre
import lustre/attribute
import lustre/effect.{type Effect}
import lustre/element/html
import lustre/event

pub type Model {
  Model(
    purpose: String,
    route_number: String,
    decoded_reason: String,
    error: String,
    is_working: Bool,
    history: List(Entry),
  )
}

type Message {
  PurposeChanged(String)
  Generate
  NumberEncoded(String, String)
  NumberDecoded(String, String)
}

pub fn main() {
  let app = lustre.application(init, update, view)
  let assert Ok(_) = lustre.start(app, "#app", Nil)
  Nil
}

fn init(_flags: a) -> #(Model, Effect(Message)) {
  let route_number = browser.route_number()
  let saved_history = recent.load()

  case route_number {
    "" -> #(
      Model(
        purpose: "",
        route_number: "",
        decoded_reason: "",
        error: "",
        is_working: False,
        history: saved_history,
      ),
      effect.none(),
    )
    _ -> #(
      Model(
        purpose: "",
        route_number:,
        decoded_reason: "",
        error: "",
        is_working: True,
        history: saved_history,
      ),
      effect.from(fn(dispatch) {
        codec.decode(route_number, fn(reason) {
          dispatch(NumberDecoded(route_number, reason))
        })
      }),
    )
  }
}

fn update(model: Model, message: Message) -> #(Model, Effect(Message)) {
  case message {
    PurposeChanged(purpose) -> #(
      Model(..model, purpose:, error: ""),
      effect.none(),
    )
    Generate -> {
      let purpose = string.trim(model.purpose)
      case purpose {
        "" -> #(
          Model(
            ..model,
            error: "Describe an intention before generating a number.",
            is_working: False,
          ),
          effect.none(),
        )
        _ -> #(
          Model(..model, purpose:, error: "", is_working: True),
          effect.from(fn(dispatch) {
            codec.encode(purpose, fn(number) {
              dispatch(NumberEncoded(number, purpose))
            })
          }),
        )
      }
    }
    NumberEncoded(number, purpose) ->
      case number {
        "" -> #(
          Model(
            ..model,
            error: "That description is too long to encode.",
            is_working: False,
          ),
          effect.none(),
        )
        _ -> {
          let updated_history = save_history(model.history, number, purpose)
          browser.navigate(number)
          #(
            Model(
              purpose:,
              route_number: number,
              decoded_reason: purpose,
              history: updated_history,
              error: "",
              is_working: False,
            ),
            effect.none(),
          )
        }
      }
    NumberDecoded(number, reason) ->
      case reason {
        "" -> #(Model(..model, is_working: False), effect.none())
        _ -> {
          let updated_history = save_history(model.history, number, reason)
          #(
            Model(
              ..model,
              purpose: reason,
              decoded_reason: reason,
              history: updated_history,
              error: "",
              is_working: False,
            ),
            effect.none(),
          )
        }
      }
  }
}

fn save_history(
  entries: List(Entry),
  number: String,
  reason: String,
) -> List(Entry) {
  let updated = history.remember(entries, number, reason)
  recent.save(updated)
  updated
}

fn view(model: Model) {
  html.main([], [
    html.header([], [
      html.p([], [html.text("INSTITUTE OF INTENTIONAL NUMERICS · EST. TOTALLY")]),
      html.h1([], [html.text("Grabovoi number generator")]),
      html.p([], [
        html.text(
          "A rigorous-looking instrument for encoding whatever is on your mind.",
        ),
      ]),
    ]),
    html.fieldset([], [
      html.legend([], [html.text("01 / STATE YOUR PURPOSE")]),
      html.p([], [
        html.label([attribute.attribute("for", "purpose")], [
          html.text("What would you like a number for?"),
        ]),
      ]),
      html.p([], [
        html.textarea(
          [
            attribute.id("purpose"),
            attribute.attribute("maxlength", "240"),
            attribute.attribute("rows", "4"),
            attribute.attribute("cols", "40"),
            attribute.disabled(model.is_working),
            attribute.placeholder(
              "For example: finding a parking spot near the bakery",
            ),
            event.on_input(PurposeChanged),
          ],
          model.purpose,
        ),
      ]),
      html.p([], [
        html.text(
          "Up to 240 characters. Your description is encoded into the number and can be recovered from its URL.",
        ),
      ]),
      html.p([], [
        html.button(
          [
            attribute.type_("button"),
            attribute.disabled(model.is_working),
            event.on_click(Generate),
          ],
          [html.text(generate_button_label(model.is_working))],
        ),
      ]),
      case model.error {
        "" -> html.text("")
        error ->
          html.p([attribute.attribute("role", "alert")], [html.text(error)])
      },
    ]),
    result_card(model),
    history_card(model.history),
    html.fieldset([], [
      html.legend([], [html.text("A BRIEF METHODOLOGICAL NOTE")]),
      html.p([], [
        html.text(
          "Operational definition: a Grabovoi number is a finite decimal sequence calibrated to couple focused intention with a preferred outcome through numerological resonance. The Institute of Intentional Numerics protocol converts each objective into digits using byte-accurate reversible encoding—a process whose precision is, technically, real. Results are reviewed by rereading the sequence with increasing conviction.",
        ),
      ]),
    ]),
    html.footer([], [
      html.text(
        "Peer review is available by staring at the digits until they look peer-reviewed.",
      ),
    ]),
  ])
}

fn generate_button_label(is_working: Bool) -> String {
  case is_working {
    True -> "Compressing…"
    False -> "Generate number"
  }
}

fn result_card(model: Model) {
  case model.route_number {
    "" ->
      html.fieldset([], [
        html.legend([], [html.text("02 / YOUR RESULT")]),
        html.p([], [
          html.text("Your highly numerical result will appear here."),
        ]),
      ])
    _number if model.is_working ->
      html.fieldset([], [
        html.legend([], [html.text("02 / DECODING SEQUENCE")]),
        html.p([], [html.text("Decoding the numerical intent field…")]),
      ])
    number if model.decoded_reason == "" ->
      html.fieldset([], [
        html.legend([], [html.text("02 / UNRECOGNIZED SEQUENCE")]),
        html.p([], [html.code([], [html.text(number)])]),
        html.p([], [
          html.text(
            "This path is numeric, but it does not contain a valid Grabovoi-style encoding.",
          ),
        ]),
      ])
    number ->
      html.fieldset([], [
        html.legend([], [html.text("02 / GENERATED SEQUENCE")]),
        html.p([], [html.code([], [html.text(number)])]),
        html.p([], [
          html.text("Encoded purpose: "),
          html.text(model.decoded_reason),
        ]),
        html.p([], [
          html.a([attribute.href(browser.number_href(number))], [
            html.text("Open or share this number ↗"),
          ]),
        ]),
      ])
  }
}

fn history_card(history: List(Entry)) {
  html.fieldset([], [
    html.legend([], [html.text("RECENTLY GENERATED · THIS BROWSER ONLY")]),
    case history {
      [] ->
        html.p([], [
          html.text("Numbers you generate will be kept here on this device."),
        ])
      entries ->
        html.ul(
          [attribute.class("history-list")],
          list.map(entries, history_item),
        )
    },
  ])
}

fn history_item(entry: Entry) {
  let Entry(number:, reason:) = entry
  html.li([], [
    html.a([attribute.href(browser.number_href(number))], [
      html.code([], [html.text(number)]),
    ]),
    html.text(" — " <> reason),
  ])
}
