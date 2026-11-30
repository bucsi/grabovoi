# Grabovoi number generator

A small, browser-only Gleam/Lustre app for turning a short purpose into a shareable decimal sequence. It uses browser-native DEFLATE compression when that makes the number shorter, and decodes both compressed sequences and links from the original format. Recent sequences are stored in this browser's local storage.

The site's scientific language is intentionally over-serious parody. The sequence is a reversible encoding, not a cryptographic hash or encryption. Anyone with the URL can recover its description, so do not encode sensitive information.

## Run locally

```sh
gleam run -m lustre/dev start
```

## Test and build

```sh
gleam test --target javascript
node --test test/*.test.mjs
bash scripts/build-pages.sh
```

The build writes a static site to `dist/`, including a `404.html` fallback so number paths work on GitHub Pages. The included Pages workflow deploys `dist/` whenever `main` is updated. Enable GitHub Pages with **GitHub Actions** as the source in the repository settings.
