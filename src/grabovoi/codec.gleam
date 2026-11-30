pub type HistoryEntry =
  #(String, String)

@external(javascript, "./codec_ffi.mjs", "encode")
pub fn encode(reason: String, dispatch: fn(String) -> Nil) -> Nil

@external(javascript, "./codec_ffi.mjs", "decode")
pub fn decode(number: String, dispatch: fn(String) -> Nil) -> Nil
