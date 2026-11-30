import gleam/list
import gleeunit
import grabovoi/history

pub fn main() -> Nil {
  gleeunit.main()
}

// gleeunit test functions end in `_test`
pub fn hello_world_test() {
  let name = "Joe"
  let greeting = "Hello, " <> name <> "!"

  assert greeting == "Hello, Joe!"
}

pub fn history_json_round_trip_test() {
  let entries = [
    history.Entry(number: "12345", reason: "a quiet morning"),
    history.Entry(number: "67890", reason: "café ☕"),
  ]

  assert history.decode(history.encode(entries)) == entries
}

pub fn invalid_history_json_is_ignored_test() {
  assert history.decode("not JSON") == []
  assert history.decode("[1, {}]") == []
}

pub fn history_keeps_recent_unique_entries_test() {
  let entries = [
    history.Entry(number: "1", reason: "one"),
    history.Entry(number: "2", reason: "two"),
  ]
  let updated = history.remember(entries, "1", "updated")

  assert list.length(updated) == 2
  assert updated
    == [
      history.Entry(number: "1", reason: "updated"),
      history.Entry(number: "2", reason: "two"),
    ]
}

pub fn history_is_limited_to_ten_entries_test() {
  let entries = [
    history.Entry(number: "1", reason: "one"),
    history.Entry(number: "2", reason: "two"),
    history.Entry(number: "3", reason: "three"),
    history.Entry(number: "4", reason: "four"),
    history.Entry(number: "5", reason: "five"),
    history.Entry(number: "6", reason: "six"),
    history.Entry(number: "7", reason: "seven"),
    history.Entry(number: "8", reason: "eight"),
    history.Entry(number: "9", reason: "nine"),
    history.Entry(number: "10", reason: "ten"),
  ]
  let updated = history.remember(entries, "11", "eleven")

  assert list.length(updated) == 10
  assert updated |> list.first
    == Ok(history.Entry(number: "11", reason: "eleven"))
  assert updated |> list.contains(history.Entry(number: "10", reason: "ten"))
    == False
}
