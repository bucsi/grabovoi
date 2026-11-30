import gleam/dynamic/decode
import gleam/json
import gleam/list

pub type Entry {
  Entry(number: String, reason: String)
}

pub fn decoder() -> decode.Decoder(List(Entry)) {
  decode.list(entry_decoder())
}

pub fn to_json(entries: List(Entry)) -> json.Json {
  json.array(entries, entry_to_json)
}

pub fn encode(entries: List(Entry)) -> String {
  entries |> to_json |> json.to_string
}

pub fn decode(serialized: String) -> List(Entry) {
  case json.parse(serialized, decoder()) {
    Ok(entries) -> list.take(entries, 10)
    Error(_) -> []
  }
}

pub fn remember(
  entries: List(Entry),
  number: String,
  reason: String,
) -> List(Entry) {
  let without_duplicate =
    list.filter(entries, fn(entry) {
      let Entry(number: saved_number, ..) = entry
      saved_number != number
    })
  [Entry(number:, reason:), ..without_duplicate] |> list.take(10)
}

fn entry_to_json(entry: Entry) -> json.Json {
  let Entry(number:, reason:) = entry
  json.object([
    #("number", json.string(number)),
    #("reason", json.string(reason)),
  ])
}

fn entry_decoder() -> decode.Decoder(Entry) {
  use number <- decode.field("number", decode.string)
  use reason <- decode.field("reason", decode.string)
  decode.success(Entry(number:, reason:))
}
