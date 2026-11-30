const LEGACY_MAGIC = [0x47, 0x52, 0x01]
const LEGACY_HEADER_SIZE = 7
const RAW_MARKER = 0x01
const DEFLATE_MARKER = 0x02
const MAX_BYTES = 4096

export function encode(reason, dispatch) {
  encodeNumber(reason).then(dispatch, () => dispatch(""))
}

export function decode(number, dispatch) {
  decodeNumber(number).then(dispatch, () => dispatch(""))
}

export async function encodeNumber(reason) {
  const content = new TextEncoder().encode(reason)
  if (content.length > MAX_BYTES) return ""

  let marker = RAW_MARKER
  let payload = content
  if (typeof CompressionStream !== "undefined" && content.length > 0) {
    try {
      const compressed = await transform(
        content,
        new CompressionStream("deflate"),
        MAX_BYTES + 64,
      )
      if (compressed.length < content.length) {
        marker = DEFLATE_MARKER
        payload = compressed
      }
    } catch {
      // Compression is a size optimisation; the raw reversible format still works.
    }
  }

  return toDecimal([marker, ...payload])
}

export async function decodeNumber(number) {
  if (!/^\d+$/.test(number) || number.length > 10000) return ""

  try {
    const bytes = bytesFromNumber(number)
    if (bytes.length === 0) return ""

    // Preserve links generated before the compact format was introduced.
    if (hasPrefix(bytes, LEGACY_MAGIC)) return decodeLegacy(bytes)

    if (bytes[0] === RAW_MARKER) {
      return decodeText(bytes.slice(1))
    }

    if (bytes[0] === DEFLATE_MARKER && typeof DecompressionStream !== "undefined") {
      const content = await transform(
        bytes.slice(1),
        new DecompressionStream("deflate"),
        MAX_BYTES,
      )
      return decodeText(content)
    }

    return ""
  } catch {
    return ""
  }
}

function toDecimal(bytes) {
  const hex = Array.from(bytes, (byte) => byte.toString(16).padStart(2, "0")).join("")
  return BigInt(`0x${hex}`).toString(10)
}

function bytesFromNumber(number) {
  let hex = BigInt(number).toString(16)
  if (hex.length % 2 !== 0) hex = `0${hex}`

  const bytes = new Uint8Array(hex.length / 2)
  for (let index = 0; index < bytes.length; index += 1) {
    bytes[index] = Number.parseInt(hex.slice(index * 2, index * 2 + 2), 16)
  }
  return bytes
}

function hasPrefix(bytes, prefix) {
  return bytes.length >= prefix.length && prefix.every((byte, index) => bytes[index] === byte)
}

function decodeLegacy(bytes) {
  if (bytes.length < LEGACY_HEADER_SIZE) return ""
  const contentLength =
    bytes[3] * 0x1000000 + bytes[4] * 0x10000 + bytes[5] * 0x100 + bytes[6]
  if (contentLength > MAX_BYTES || bytes.length !== LEGACY_HEADER_SIZE + contentLength) return ""
  return decodeText(bytes.slice(LEGACY_HEADER_SIZE))
}

function decodeText(bytes) {
  if (bytes.length > MAX_BYTES) return ""
  return new TextDecoder("utf-8", { fatal: true }).decode(bytes)
}

async function transform(bytes, stream, maximumOutput) {
  const reader = new Blob([bytes]).stream().pipeThrough(stream).getReader()
  const chunks = []
  let length = 0

  while (true) {
    const { done, value } = await reader.read()
    if (done) break
    length += value.length
    if (length > maximumOutput) {
      await reader.cancel()
      throw new Error("Compressed content exceeds the size limit")
    }
    chunks.push(value)
  }

  const output = new Uint8Array(length)
  let offset = 0
  for (const chunk of chunks) {
    output.set(chunk, offset)
    offset += chunk.length
  }
  return output
}
