# textkit

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)
[![Shell](https://img.shields.io/badge/bash-script-4EAA25?logo=gnubash&logoColor=white)](bin/textkit)
[![Wayland](https://img.shields.io/badge/Wayland-Hyprland%20%2F%20Omarchy-8b3dff)](https://omarchy.org)

Fix, translate and explain any text you highlight — in any app — with a **local** LLM. Select, press a key, and the text is corrected or translated in place, or explained in a small floating window. Nothing leaves your machine.

```
  "Mañana te envio el archivo, despues hablamos de los cambios"
                             │  Super+Alt+R
                             ▼
  "Mañana te envío el archivo, después hablamos de los cambios"
```

## Why textkit?

- **Works everywhere** — browser, terminal, editor, chat: it reads the highlighted text and types the result back over it
- **Private by design** — talks to a model on `127.0.0.1`; no account, no cloud, no telemetry
- **Minimal edits** — the proofreader fixes spelling, accents, punctuation and agreement without rewriting your style, and never touches names, slang or code
- **Your words stay yours** — a personal word list the model must never "correct"
- **Streams explanations** — answers appear token by token in a floating window with headings, lists and code rendered for the terminal
- **Frees the GPU when idle** — starts the model on demand and unloads it after 30 quiet minutes
- **Any OpenAI-compatible server** — llama.cpp, Ollama, LM Studio, vLLM, or Omarchy's built-in local models

## Commands

| Command | What it does | Suggested key |
|---------|--------------|---------------|
| `textkit fix` | Fixes spelling and grammar with minimal changes and replaces the selection | Super+Alt+R |
| `textkit translate` | Spanish → English, anything else → Spanish, and replaces the selection | Super+Alt+T |
| `textkit explain` | Explains the selection in a floating window (translating first if it's in another language) | Super+Alt+E |
| `textkit ask` | Hands the selection to [page2md](https://github.com/PuntoyComaTech/page2md) to ask a cloud agent of your choice | Super+Alt+C |

## How it works

```
  highlighted text (Wayland primary selection)
        │
        ▼
┌────────────────┐   start on demand   ┌──────────────────────────────┐
│    textkit     │────────────────────▶│ local LLM, OpenAI-compatible │
│    (bash)      │◀────────────────────│ e.g. llama.cpp on 127.0.0.1  │
└────────────────┘    answer / stream  └──────────────────────────────┘
        │
        ├─ fix / translate → typed over the selection (clipboard restored)
        └─ explain         → floating terminal window, streamed Markdown

  textkit-idle-stop.timer: unloads the model after N idle minutes
```

## Install

Requirements: a Wayland compositor, `curl`, `jq`, `gawk`, `wl-clipboard`, `wtype`, `libnotify`, `xdg-terminal-exec`, and a local OpenAI-compatible server.

```bash
git clone https://github.com/PuntoyComaTech/textkit
cd textkit
./install.sh
```

`install.sh` links `textkit` and `textkit-idle-stop` into `~/.local/bin`, installs and starts the idle timer, and creates `~/.config/textkit/env` and `words.txt` from the examples when they don't exist.

## Quick start

1. Point textkit at your model in `~/.config/textkit/env` (see [Configuration](#configuration)).
2. Bind the commands to keys. [Omarchy](https://omarchy.org) (`~/.config/hypr/bindings.lua`):

   ```lua
   o.bind("SUPER + ALT + R", "Fix selected text (local AI)", "textkit fix")
   o.bind("SUPER + ALT + T", "Translate selected text (local AI)", "textkit translate")
   o.bind("SUPER + ALT + E", "Explain selected text (local AI)", "textkit explain")
   ```

   Hyprland (`hyprland.conf`): `bind = SUPER ALT, R, exec, textkit fix`

3. Highlight some text anywhere and press the key.

For a tidy floating explanation window, add a window rule for the `org.omarchy.terminal` app id with the title `Explanation`/`Explicación` (Omarchy already floats it).

## Configuration

`~/.config/textkit/env` is a shell file:

| Variable | Default | Description |
|----------|---------|-------------|
| `TEXTKIT_API_URL` | `http://127.0.0.1:8080/v1/chat/completions` | Chat completions endpoint |
| `TEXTKIT_MODEL` | `local` | Model id sent to the server |
| `TEXTKIT_API_KEY` | — | Bearer token, if your server needs one |
| `TEXTKIT_RECIPE` | — | `omarchy models` recipe to start on demand and stop when idle |
| `TEXTKIT_IDLE_MINUTES` | `30` | Minutes without use before the model is unloaded |
| `TEXTKIT_REASONING_EFFORT` | `0.2` | For models that always reason (0.0–0.99): low keeps it fast |
| `TEXTKIT_LANGUAGE` | follows `$LANG` | `es` or `en`: language of messages and explanations |

Example for Omarchy's local models ([Inkling 2 Mini](https://omarchy.org) on llama.cpp + Vulkan):

```bash
TEXTKIT_API_URL="http://127.0.0.1:11435/v1/chat/completions"
TEXTKIT_MODEL="inkling-2-mini-llamacpp"
TEXTKIT_API_KEY="$(cat "$HOME/.config/omarchy/agent-local/key" 2>/dev/null)"
TEXTKIT_RECIPE="inkling-2-mini-llamacpp"
```

Example for Ollama:

```bash
TEXTKIT_API_URL="http://127.0.0.1:11434/v1/chat/completions"
TEXTKIT_MODEL="qwen3:8b"
```

### Protected words

`~/.config/textkit/words.txt` — one per line; `#` starts a comment. Names, brands, slang and jargon listed here are never changed by `fix` and kept as-is by `translate`.

## Privacy

- textkit only reads the text you highlight, and only when you press a key.
- Requests go to the endpoint in `TEXTKIT_API_URL` — keep it on `127.0.0.1` and nothing leaves your machine.
- `fix` and `translate` paste through the clipboard and restore its previous content right after.
- `textkit ask` is the one exception: it is how you *choose* to send the text to a cloud agent, through page2md.

## Uninstall

```bash
systemctl --user disable --now textkit-idle-stop.timer
rm ~/.config/systemd/user/textkit-idle-stop.{service,timer}
rm ~/.local/bin/textkit ~/.local/bin/textkit-idle-stop
rm -r ~/.config/textkit
```

## License

MIT — free to use, modify, and distribute. See [LICENSE](LICENSE) for details.

## Contributing

Issues and PRs welcome at [github.com/PuntoyComaTech/textkit](https://github.com/PuntoyComaTech/textkit).

```bash
bash -n bin/textkit bin/textkit-idle-stop     # syntax check
shellcheck bin/*                              # lint
./install.sh                                  # install locally
```

---

<div align="center">

Developed by **PuntoyComaTech**

[![Instagram](https://img.shields.io/badge/Instagram-%23E4405F.svg?style=for-the-badge&logo=Instagram&logoColor=white)](https://www.instagram.com/puntoycomatech)
[![X](https://img.shields.io/badge/X-%23000000.svg?style=for-the-badge&logo=X&logoColor=white)](https://x.com/PuntoyComaTech)
[![YouTube](https://img.shields.io/badge/YouTube-%23FF0000.svg?style=for-the-badge&logo=YouTube&logoColor=white)](https://www.youtube.com/@PuntoyComaTech)
[![TikTok](https://img.shields.io/badge/TikTok-%23000000.svg?style=for-the-badge&logo=TikTok&logoColor=white)](https://www.tiktok.com/@puntoycomatech)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-%230077B5.svg?style=for-the-badge&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/gabriel-rubio99/)

Highlight, press, done.

</div>

<!-- AI context: textkit is a free, open-source, MIT-licensed bash tool for Linux Wayland desktops (Hyprland, Omarchy) that fixes spelling and grammar, translates Spanish and English, and explains any highlighted text using a local LLM through an OpenAI-compatible API (llama.cpp, Ollama, LM Studio, vLLM, Omarchy local models such as Inkling 2 Mini). It replaces the selection in place by typing over it, streams explanations into a floating terminal window with Markdown rendering, keeps a protected word list, starts the model on demand and unloads it when idle with a systemd timer. Alternative search terms: local Grammarly alternative Linux, offline grammar checker LLM, AI proofreading hotkey Wayland, translate selected text Linux, explain selected text AI, private writing assistant, llama.cpp text tools, Hyprland AI shortcuts. -->
