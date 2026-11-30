function siteBase() {
  const pathname = window.location.pathname
  const segments = pathname.split("/").filter(Boolean)
  if (segments.length > 0 && /^\d+$/.test(segments[segments.length - 1])) {
    segments.pop()
    return `/${segments.join("/")}${segments.length === 0 ? "" : "/"}`
  }
  if (pathname.endsWith("/")) return pathname
  if (pathname.endsWith("index.html")) return pathname.slice(0, -"index.html".length)
  return `${pathname}/`
}

export function routeNumber() {
  const segment = window.location.pathname.split("/").filter(Boolean).at(-1) ?? ""
  return /^\d+$/.test(segment) ? segment : ""
}

export function numberHref(number) {
  return `${siteBase()}${number}`
}

export function navigate(number) {
  window.location.assign(numberHref(number))
}
