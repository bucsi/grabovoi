import assert from "node:assert/strict"
import test from "node:test"
import {
  navigate,
  numberHref,
  routeNumber,
} from "../src/grabovoi/browser_ffi.mjs"

function mockBrowser(pathname) {
  const location = {
    pathname,
    assigned: "",
    assign(href) {
      this.assigned = href
    },
  }
  globalThis.window = { location }
  return location
}

test("reads a numeric final URL segment", () => {
  mockBrowser("/grabovoi/123456")
  assert.equal(routeNumber(), "123456")
})

test("builds number links at the site root and GitHub Pages project base", () => {
  mockBrowser("/")
  assert.equal(numberHref("123"), "/123")

  mockBrowser("/grabovoi/123")
  assert.equal(numberHref("456"), "/grabovoi/456")

  mockBrowser("/grabovoi/")
  assert.equal(numberHref("456"), "/grabovoi/456")
})

test("navigates to the generated number path", () => {
  const location = mockBrowser("/grabovoi/")
  navigate("987")
  assert.equal(location.assigned, "/grabovoi/987")
})
