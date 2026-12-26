# samp1e.dev

My personal blog and the home for my Rust projects.

I'm learning Rust, a language I'd never worked with before, and using this
site to stay consistent and keep a record of my progress.

In full disclosure I did have to consult AI in order to establish a pattern for hosting this site as I was initially unfamiliar with how github actions work, but I'm still committed to keeping projects completely ai free.

## What's here
- **Blog:** regular notes on what I'm learning, building and stuck on
- **Projects:** larger projects, with write-ups and source links
- **Demos:** small Rust (WebAssembly) and JavaScript programs that run in the browser

The blog posts and the code in the projects I host here are written by me, without AI.

## How it works
Posts are Markdown files built by [Zola](https://www.getzola.org/). Pushing to
`main` builds the site and demos with GitHub Actions, then copies them to my
VPS, where Caddy serves them over HTTPS.

For the one-time server setup, see [docs/deployment.md](docs/deployment.md).

## Day to day

Install Zola locally for previews (https://www.getzola.org/documentation/getting-started/installation/), then run the commands below. On Windows, the `.sh` scripts need Git Bash.

EXAMPLE
```bash
chmod +x new-post.sh            # once
./new-post.sh "Learning WASM" rust wasm
zola serve
git add . && git commit -m "Post: Learning WASM" && git push
```

## Demos and projects

### Demos (code that runs on the site)
Demos are **standalone**. Each one lives in `demos/<name>/` and gets two pages:
- `/play/<name>/`: the raw demo, fullscreen
- `/demos/<name>/`: its page with your notes and the demo embedded

**1. Create it**
```bash
./new-demo.sh rust my-sim     # Rust (macroquad → WebAssembly)
./new-demo.sh js my-thing     # plain HTML/JavaScript
```
This creates an empty `demos/<name>/` and a page file `content/demos/<name>.md`. For Rust demos it also registers the demo in `demos/Cargo.toml`.

**2. Build it**
- Rust as a desktop window (fastest while coding): `cd demos && cargo run -p my-sim`
- See it on the site locally:
  ```bash
  rustup target add wasm32-unknown-unknown   # once
  ./build-demos.sh
  zola serve
  ```

**3. Describe it.** Fill in the title, description and notes in `content/demos/<name>.md`.

**4. (Optional) embed it in a blog post** with one line:
```
{{ demo(name="my-sim") }}
{{ demo(name="my-sim", height=600) }}
```

**5. Publish:** `git push`. GitHub builds the demos and the site together.

### Projects (bigger things in their own repos)
Create `content/projects/<name>.md`:
```
+++
title = "My project"
date = 2026-12-18
description = "One line about it."
[extra]
repo = "https://github.com/you/my-project"
+++

What it is, what you learned.
```
