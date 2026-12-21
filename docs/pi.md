# pi — pi coding agent config

Source files for `~/.pi/agent` live in `home/dot_pi/agent`. chezmoi manages the files listed here.
One-way copy: edit here, deploy back with the steps below. The live directory is not modified by this repo.

## Layout

```
pi/
├── settings.json                              → ~/.pi/agent/settings.json
├── npm/
│   ├── package.json                           → ~/.pi/agent/npm/package.json
│   └── package-lock.json                      → ~/.pi/agent/npm/package-lock.json
└── extensions/
    ├── llama-local/index.ts                   → ~/.pi/agent/extensions/llama-local/index.ts
    └── pi-telegram-notify/
        └── config.example.json                → ~/.pi/agent/extensions/pi-telegram-notify/config.json
```

- `settings.json` — theme, installed npm packages, default provider/model.
- `npm/` — version pins for the pi extensions listed in `settings.json`.
- `extensions/llama-local/` — custom provider pointing at a local llama.cpp server (`127.0.0.1:7080`).
- `extensions/pi-telegram-notify/` — only a template; the real `config.json` contains the bot token and is gitignored.

## Excluded (machine-specific / runtime)

Not part of the snapshot; they live only in `~/.pi/agent`:

| File | Why excluded |
|---|---|
| `extensions/pi-telegram-notify/config.json` | contains the live Telegram bot token |
| `trust.json` | per-machine trusted workspaces |
| `auth.json`, `models-store.json` | auth/model state |
| `mcp-cache.json`, `mcp-npx-cache.json`, `mcp-onboarding.json` | MCP caches / onboarding state |
| `plans/`, `sessions/` | session data |
| `npm/node_modules/` | installed packages, managed by pi |

After applying, configure the local Telegram extension only if needed. Copy
`config.example.json` to `config.json` in the destination directory and keep
the real credentials outside Git. Existing tokens are never provisioned.
Pi and its npm dependencies are installed separately.
