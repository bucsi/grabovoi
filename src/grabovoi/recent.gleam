import gleam/list
import grabovoi/history.{type Entry}
import plinth/javascript/storage as browser_storage
import varasto

const storage_key = "net.grabovoi.recent.v1"

pub fn load() -> List(Entry) {
  case new_storage() {
    Error(_) -> []
    Ok(typed_storage) ->
      case varasto.get(typed_storage, storage_key) {
        Ok(entries) -> list.take(entries, 10)
        Error(varasto.NotFound) -> []
        Error(varasto.DecodeError(_)) -> []
      }
  }
}

pub fn save(entries: List(Entry)) -> Nil {
  case new_storage() {
    Error(_) -> Nil
    Ok(typed_storage) ->
      case varasto.set(typed_storage, storage_key, list.take(entries, 10)) {
        Ok(_) -> Nil
        Error(_) -> Nil
      }
  }
}

fn new_storage() {
  case browser_storage.local() {
    Ok(local) -> Ok(varasto.new(local, history.decoder(), history.to_json))
    Error(_) -> Error(Nil)
  }
}
