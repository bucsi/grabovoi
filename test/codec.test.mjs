import assert from "node:assert/strict"
import test from "node:test"
import { decodeNumber, encodeNumber } from "../src/grabovoi/codec_ffi.mjs"

test("round trips ordinary text through a decimal number", async () => {
  const purpose = "finding a parking spot"
  const number = await encodeNumber(purpose)

  assert.match(number, /^\d+$/)
  assert.equal(await decodeNumber(number), purpose)
})

test("round trips Unicode, punctuation, and leading zero bytes", async () => {
  const purpose = "\0平穏とコーヒー ☕ — déjà vu"
  assert.equal(await decodeNumber(await encodeNumber(purpose)), purpose)
})

test("keeps short purposes compact", async () => {
  const purpose = "bar"
  const number = await encodeNumber(purpose)
  assert.ok(number.length < legacyNumber(purpose).length)
  assert.equal(await decodeNumber(number), purpose)
})

test("compresses repetitive descriptions before decimal encoding", async () => {
  const purpose = "a calm and peaceful day, with enough time to rest. ".repeat(4)
  const content = new TextEncoder().encode(purpose)
  const uncompressed = BigInt(`0x01${hex(content)}`).toString(10)
  const number = await encodeNumber(purpose)

  assert.ok(number.length < uncompressed.length)
  assert.equal(await decodeNumber(number), purpose)
})

test("decodes numbers generated with the previous format", async () => {
  assert.equal(await decodeNumber(legacyNumber("old link ☕")), "old link ☕")
})

test("round trips empty text at the codec layer", async () => {
  assert.equal(await decodeNumber(await encodeNumber("")), "")
})

test("rejects malformed and non-decimal values", async () => {
  assert.equal(await decodeNumber("not-a-number"), "")
  assert.equal(await decodeNumber("123456789"), "")
  assert.equal(await decodeNumber("9".repeat(10001)), "")
})

test("rejects legacy payloads that claim an impossible length", async () => {
  const impossiblePayload = BigInt("0x4752010000100100").toString()
  assert.equal(await decodeNumber(impossiblePayload), "")
})

function hex(bytes) {
  return Array.from(bytes, (byte) => byte.toString(16).padStart(2, "0")).join("")
}

function legacyNumber(reason) {
  const content = new TextEncoder().encode(reason)
  const bytes = [
    0x47,
    0x52,
    0x01,
    (content.length >>> 24) & 0xff,
    (content.length >>> 16) & 0xff,
    (content.length >>> 8) & 0xff,
    content.length & 0xff,
    ...content,
  ]
  return BigInt(`0x${hex(bytes)}`).toString(10)
}
