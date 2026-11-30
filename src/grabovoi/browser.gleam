@external(javascript, "./browser_ffi.mjs", "routeNumber")
pub fn route_number() -> String

@external(javascript, "./browser_ffi.mjs", "numberHref")
pub fn number_href(number: String) -> String

@external(javascript, "./browser_ffi.mjs", "navigate")
pub fn navigate(number: String) -> Nil
