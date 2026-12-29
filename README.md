<p align="center">
  <img src="assets/logo.png" alt="bsqlite Studio — Native macOS SQLite Client Built in Blood" width="100%" />
</p>

# bsqlite Studio

A native macOS desktop SQLite client built entirely in **[Blood](https://github.com/anomalyco/blood)** (`v0.0.25`) using Anomaly's first-party GPU UI and pure-Blood SQLite 3 packages.

We built this as a hands-on experiment to see what Blood's "agent-native systems language" pitch actually feels like in practice—going from zero toolchain installed to a working native macOS app—with **Antigravity** doing the coding, type-checking, linting, and testing loop.

---

## Features

* **Native macOS Metal GPU UI** — Built with Anomaly's `pkg/ui`, `pkg/ui/app`, and `pkg/ui/desktop` (no Electron, no WebView, no Chromium).
* **Open & Create SQLite 3 Databases** — Native macOS Open (`Browse...`) and Save (`New DB...`) file dialogs, CLI path launch, and a dynamic macOS title bar (`bsqlite Studio — sample.db`).
* **Table Explorer & Visual Table Builder** — Discover tables/views via `sqlite_master` or create new tables with a visual column designer (`INT` / `TEXT` / `REAL` / `BLOB`, single or composite `PK`, `NOT NULL`) and live `CREATE TABLE` SQL preview.
* **Interactive SQL Runner** — Monospace query bar with `Cmd+Enter` execution, timing display, structured `NULL` styling, and clear error callouts.
* **Custom Quick Functions** — Create, run, and delete reusable SQL snippets right from the left sidebar (or save your current editor query in one click), persisted locally to `quick_functions.json` via `@derive(std.Json)`.
* **Transparent `bsqlite` Info Modal** — Built-in callout summarizing `pkg/bsqlite`'s documented `v0.0.25` README limitations with clickable links straight to the Blood repo.

---

## By the Numbers

Measured locally on Apple Silicon (macOS arm64) with `blood 0.0.25`:

| Metric | Value |
|---|---|
| **Standalone macOS arm64 binary** | **6.2 MB** (`./bsqlite-studio`) |
| **Third-party runtime dependencies** | **0** (links only 16 built-in Apple frameworks/libs — not even `libsqlite3`) |
| **App source code** | **1,908 lines** of Blood across 4 files |
| **Incremental `blood check`** | **0.30 s** |
| **Lexicon `blood lint` (`{"lexicon": true}`)** | **0.12 s** (0 findings) |
| **Unit tests (`blood test`)** | **5 / 5 passing** |

---

## Powered by Anomaly's Blood Stack

Every major piece of the app uses first-party packages from **[anomalyco/blood](https://github.com/anomalyco/blood)** (`v0.0.25`):

* **[`pkg/bsqlite`](https://github.com/anomalyco/blood/tree/v0.0.25/pkg/bsqlite)** — Pure-Blood SQLite 3 reader, transaction engine, and WAL writer (`allow_ffi: false`).
* **`pkg/ui` & `pkg/ui/app`** — Elm-style retained/declarative native GPU UI framework targeting Metal on macOS.
* **`pkg/ui/desktop`** — Native macOS Open/Save file dialogs and URL launcher.
* **Capability-checked manifest** — Explicit host capabilities (`caps: [.Clock, .Fs, .Stdio]`) and FFI opt-ins declared in [`package.blood`](package.blood).

---

## Prerequisites & Quick Start

Requires **macOS 15+ (Apple Silicon)**, **Clang 16+**, and the **Blood `0.0.25` toolchain**:

```bash
# Install Blood (if not already installed)
curl -fsSLO https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh && sh install.sh
export PATH="$HOME/.blood/bin:$PATH"

# Check, lint, test, and build
blood check
blood lint
blood test
blood build bsqlite_studio.main -o ./bsqlite-studio

# Launch (auto-creates sample.db on first run, or pass any .db/.sqlite file)
./bsqlite-studio
./bsqlite-studio /path/to/your.sqlite
```

---

## Project Layout

```text
BSqlite-Studio/
├── assets/
│   ├── logo.png           # GitHub hero logo banner (1344×520)
│   ├── app-icon.png       # macOS squircle app icon (1024×1024 transparent PNG)
│   ├── app-icon-square.png# Full-bleed square icon (1024×1024 PNG)
│   └── BSqliteStudio.icns # Multi-resolution macOS .icns app icon
├── package.blood          # Manifest (name: "bsqlite-studio") & capability grants
├── package.lock           # Pinned Blood v0.0.25 package hashes
├── blood-lint.json        # Enables Blood's official lexicon naming linter
├── main.blood             # Native Metal UI, modals, sidebar, and event loop
├── db.blood               # bsqlite queries, schema discovery, DB & table creation
├── quick_functions.blood  # Saved quick functions model & JSON persistence
├── db_tests.blood         # Unit tests for DB ops, title naming, and quick functions
└── X_POST.md              # Launch thread draft
```

---

## Honest Caveats (`bsqlite` v0.0.25)

Blood and `bsqlite` are **pre-alpha**. Because `bsqlite` is a clean-room Blood implementation rather than C `libsqlite3`, it does **not** cover 100% of SQLite 3 yet. Per the [`pkg/bsqlite` README](https://github.com/anomalyco/blood/blob/v0.0.25/pkg/bsqlite/README.md) as of `v0.0.25`:

* **Unsupported SQL:** `WITH RECURSIVE`, `RIGHT`/`FULL`/`NATURAL` joins, `ATTACH`/`DETACH`, `EXPLAIN`, `ANALYZE`, `REGEXP`, `ORDER BY` inside aggregates, general correlated subqueries, `json_group_*` / `json_pretty` / `jsonb_*`.
* **Schema & encoding:** No UTF-16 databases, auto-vacuum writes, expression indexes, custom collations, `VACUUM INTO`, or virtual tables other than FTS5 (subset) and `json_each` / `json_tree`.
* **Clock & WAL:** SQL time functions (`'now'`, `CURRENT_TIMESTAMP`) default to a frozen clock (`2026-12-15 16:00:00 UTC`) unless explicitly set, and WAL commits cap at 262,144 frames per WAL generation.

Treat this repo as an exploration and learning playground—not a production database tool!
