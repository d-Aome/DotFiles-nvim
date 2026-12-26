# DotFiles-nvim

My Neovim config. Plugins are installed with Neovim's built-in [`vim.pack`](https://neovim.io/doc/user/pack.html) and lazy loaded with `:packadd`. It is laid out as a [GNU Stow](https://www.gnu.org/software/stow/) package.

```
DotFiles-nvim/
└── nvim/                  # stow package
    └── .config/nvim/      # linked to ~/.config/nvim
        ├── init.lua
        ├── nvim-pack-lock.json # pinned plugin versions
        └── lua/
            ├── pack.lua       # lazy loading on top of vim.pack
            ├── options.lua, mappings.lua, autocmds.lua
            ├── plugins/       # plugin list
            └── configs/       # per-plugin settings
```

## Prerequisites

Install these before opening Neovim.

| Tool | Why |
| --- | --- |
| [Neovim](https://github.com/neovim/neovim/releases) 0.13+ | Has `vim.pack` and the `:packupdate` command |
| git | Downloads plugins |
| C compiler and `make` | Builds telescope-fzf-native, LuaSnip's jsregexp and the Treesitter parsers |
| [tree-sitter CLI](https://github.com/tree-sitter/tree-sitter/releases) 0.26.1+ | Builds parsers. Use a package manager or a release binary, **not npm** |
| `curl`, `tar`, `gzip`, `unzip` | Used by Mason and nvim-treesitter for downloads |
| [ripgrep](https://github.com/BurntSushi/ripgrep) | Telescope grep (`<leader>fg`, `<leader>fw`) |
| [fd](https://github.com/sharkdp/fd) | Directory picker (`<leader>fo`) and Python venv picker (`,v`). Must be called `fd` |
| [Node.js](https://nodejs.org/) and npm | Builds the spell checker (fastspell.nvim). Mason also uses npm for the HTML, CSS, Bash, Vue and YAML servers, prettier and eslint_d |
| Python 3 with `pip` and `venv` | Mason uses it for basedpyright, mypy, mbake and debugpy |
| [Go](https://go.dev/dl/) | Mason uses it for gopls, goimports, gofumpt, golines and delve |
| [LuaRocks](https://luarocks.org/) | Mason uses it for luacheck |
| [Nerd Font](https://www.nerdfonts.com/) | Icons. Also select it in your terminal |
| Clipboard tool | `wl-clipboard` (Wayland) or `xclip` (X11). Built in on macOS |
| [GNU Stow](https://www.gnu.org/software/stow/) | Links the config into place. Optional, see step 2 |

**Arch**

```bash
sudo pacman -S --needed neovim git base-devel tree-sitter-cli curl tar gzip unzip \
  ripgrep fd nodejs npm python python-pip go luarocks wl-clipboard stow
```

**Fedora**

```bash
sudo dnf install neovim git gcc make tree-sitter-cli curl tar gzip unzip \
  ripgrep fd-find nodejs npm python3 python3-pip golang luarocks wl-clipboard stow
```

**macOS**

```bash
xcode-select --install
brew install neovim git tree-sitter-cli ripgrep fd node python go luarocks stow
```

**Debian/Ubuntu:** the packaged Neovim and tree-sitter CLI are often too old, so get both from their release pages. The `fd-find` package installs `fdfind`, so link it: `ln -s "$(command -v fdfind)" ~/.local/bin/fd`.

Check the versions:

```bash
nvim --version | head -1   # 0.13 or later
tree-sitter --version      # 0.26.1 or later
```

## Installation

### 1. Back up any existing config

Skip any that don't exist.

```bash
mv ~/.config/nvim ~/.config/nvim.bak
mv ~/.local/share/nvim ~/.local/share/nvim.bak
mv ~/.local/state/nvim ~/.local/state/nvim.bak
mv ~/.cache/nvim ~/.cache/nvim.bak
```

### 2. Clone and link

```bash
git clone https://github.com/d-Aome/DotFiles-nvim.git ~/DotFiles-nvim
cd ~/DotFiles-nvim
mkdir -p ~/.config
stow -t ~ nvim
```

Without Stow:

```bash
ln -s ~/DotFiles-nvim/nvim/.config/nvim ~/.config/nvim
```

### 3. First launch

```bash
nvim
```

Every plugin is installed at the version in `nvim-pack-lock.json`, then the Treesitter parsers are built. Wait until the messages stop, then restart Neovim.

Next, open any file. Mason starts installing the language servers, formatters, linters and debuggers. Follow progress with `:Mason`.

Enter your [WakaTime API key](https://wakatime.com/api-key) if asked, or remove `wakatime/vim-wakatime` from `lua/plugins/init.lua`.

### 4. Check

```vim
:checkhealth
:PackStatus
:Mason
```

`:PackStatus` lists which plugins are loaded and which are still waiting.

### Upgrading from the NvChad version

Follow step 3. Once everything works, delete the old plugins with `rm -rf ~/.local/share/nvim/lazy ~/.local/share/nvim/base46`.

## Installed by Mason

No manual install needed.

- **Language servers:** clangd, lua_ls, gopls, html, cssls, basedpyright, ruff, bashls, vue_ls, yamlls, arduino_language_server, bacon_ls
- **Formatters:** stylua, ruff, goimports, gofumpt, golines, shfmt, prettier
- **Linters:** luacheck, ruff, mypy, eslint_d, shellcheck, mbake
- **Debuggers:** codelldb, delve, debugpy, js-debug-adapter

## Tools to install yourself

Only needed for the languages or features you use.

| For | Install |
| --- | --- |
| Rust | [rustup](https://rustup.rs/), then `rustup component add rust-analyzer clippy`, and `cargo install lspmux`. The config connects to lspmux on `127.0.0.1:27631`, so `lspmux server` must be running |
| JavaScript/TypeScript | TypeScript in the project, any version: 7 and newer use its built-in language server (`tsc --lsp`), 6 and older use typescript-tools. For files outside such a project, `npm install -g typescript` |
| Debugging in the browser | Chrome, and a live server such as `npm install -g live-server`, see below |
| C/C++ | `clang-format` for formatting, and `cmake` (includes `ctest`) for CMake projects |
| CMake files | [neocmakelsp](https://github.com/neocmakelsp/neocmakelsp): `cargo install neocmakelsp`, and `cmakefmt` for formatting |
| Assembly | [asm-lsp](https://github.com/bergercookie/asm-lsp): `cargo install asm-lsp` |
| Racket | [Racket](https://racket-lang.org/), then `raco pkg install racket-langserver` |
| GLSL | [glsl_analyzer](https://github.com/nolanderc/glsl_analyzer): `:MasonInstall glsl_analyzer` |
| Zig | [Zig](https://ziglang.org/download/), then `:MasonInstall zls` |
| TOML | `:MasonInstall taplo` |
| Arduino | [arduino-cli](https://arduino.github.io/arduino-cli/) and clangd at `/usr/bin/clangd`, see below |
| LaTeX in Markdown | `latex2text`: `pipx install pylatexenc` |
| Pane navigation (`<C-h/j/k/l>`) | [tmux](https://github.com/tmux/tmux) with the [vim-tmux-navigator](https://github.com/christoomey/vim-tmux-navigator#tmux) bindings |

### JavaScript/TypeScript debugging

`lua/configs/dap.lua` uses `~/vscode-js-debug/dist/src/dapDebugServer.js` if it exists, and Mason's js-debug-adapter (the same debugger, prebuilt) if not. To build your own:

```bash
git clone https://github.com/microsoft/vscode-js-debug ~/vscode-js-debug
cd ~/vscode-js-debug
npm install --ignore-scripts --legacy-peer-deps
npx gulp dapDebugServer
```

### Debugging in the browser

1. Open a terminal in the folder with your `index.html` and run `live-server --no-browser`.
2. Open Neovim in that same folder, so breakpoints match the files being served.
3. Set a breakpoint, press `<F5>` and pick **Browser: Live server (Chrome)**.
4. Check the URL and press Enter. It suggests port 5500 or 8080, whichever is in use.

### Arduino

`lua/configs/lspconfig.lua` expects `~/.arduino15/arduino-cli.yaml` and is set to the Arduino Nano ESP32 (`arduino:esp32:nano_nora`).

```bash
arduino-cli config init
arduino-cli core update-index
arduino-cli core install arduino:esp32
```

For another board, change the `-fqbn` value in that file.

## Distrobox

When `CONTAINER_ID` is set, the config:

- keeps a separate Mason folder, `~/.local/share/nvim/mason-<CONTAINER_ID>`
- skips gopls, goimports, gofumpt, golines and debugpy

It still tries to install delve, which fails unless the container has Go.

## Updating

| Task | How |
| --- | --- |
| Update plugins | `:packupdate`, review the changes, then `:write` to accept or `:quit` to cancel |
| Update one plugin | `:packupdate oil.nvim` |
| Match the versions in the lockfile, for example after `git pull` | `:packupdate ++lockfile` |
| Undo an update | `git restore` the lockfile, restart, then `:packupdate ++offline ++lockfile` |
| Remove a plugin | Delete it from `lua/plugins/init.lua`, restart, then `:packdel name` |
| Update language tools | `:MasonUpdate`, then `U` in `:Mason` |

Restart Neovim after updating, and commit `nvim-pack-lock.json` when everything works.

`nvim-treesitter` is pinned to one commit in `lua/plugins/init.lua`, because newer ones use a Vim parser that other plugins don't support yet.

## Adding a plugin

Add it to `lua/plugins/init.lua`:

```lua
{ 'owner/plugin.nvim', event = 'BufReadPost', opts = {} },
```

Load it with `event`, `ft` or `cmd`, or leave all three out to load it the first time something calls `require 'plugin'`. The top of `lua/pack.lua` lists every option.

## Main keys

Leader is `Space`.

| Key | Action |
| --- | --- |
| `<leader>fk` | Search all mappings |
| `<leader>ra` | Rename symbol. Save other changed files with `:wa` |
| `<leader>ff` / `<leader>fg` | Find files / grep |
| `-` | File explorer (Oil) |
| `<leader>nf` / `<leader>nc` | Write a doc comment for the function / class (Neogen) |
| `<leader>gg` | Neogit |
| `<leader>fm` | Format |
| `<leader>ca` | Code action |
| `<leader>xx` | Diagnostics |
| `<leader>tw` | Turn spell check on or off for this file. On by default in Markdown, text and commit messages |
| `<F5>` / `<leader>b` | Debug: start / breakpoint |
| `<leader>tr` | Run nearest test |

## Troubleshooting

| Problem | Fix |
| --- | --- |
| `'fzf' extension doesn't exist` | Install `make` and a C compiler, then run `make` in `~/.local/share/nvim/site/pack/core/opt/telescope-fzf-native.nvim` |
| No Treesitter highlighting | Check `tree-sitter --version`, then `:TSInstallAll` |
| A Mason package fails | Open `:MasonLog`. Usually npm, Go, Python or LuaRocks is missing |
| Boxes instead of icons | Select a Nerd Font in your terminal |
| Yank doesn't reach the system clipboard | Install a clipboard tool, then `:checkhealth vim.provider` |

To start over, delete `~/.local/share/nvim`, `~/.local/state/nvim` and `~/.cache/nvim`, then repeat from step 3.
