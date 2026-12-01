# Neovim for TypeScript, Vue, Go, and C++

An NvChad-based configuration using Neovim's native LSP API, nvim-cmp, and
Treesitter. The leader key is **Space**.

See [KEYBINDINGS.md](KEYBINDINGS.md) for the complete keybinding reference and
an Obsidian migration shortlist.

## Setup

Requirements:

- **Neovim 0.12+** (the pinned Treesitter `main` branch requires it).
- **Node.js 22+ and npm**, plus **Go** for Go projects and tools.
- Git, ripgrep, a C compiler, curl, tar, unzip, and **tree-sitter-cli 0.26.1+**.
- A Nerd Font for the UI icons.

On macOS, install missing prerequisites with Homebrew:

```sh
brew install neovim node go ripgrep tree-sitter-cli
```

Open Neovim and let Lazy install plugins. Mason installs the configured language
servers and tools automatically. For an explicit first-time installation:

```vim
:Lazy install
:MasonToolsInstall
:TSInstallAll
```

Wait for installation to finish, then restart Neovim. Install each project's
dependencies with its package manager before opening it. For reproducible plugin
versions, use `:Lazy restore` with the checked-in `lazy-lock.json`.

## Language support

| Files | Language support | Save behavior |
| --- | --- | --- |
| JS, JSX, TS, TSX | `vtsls`: types, auto-imports, references, refactoring, inlay hints | ESLint fixes, then Prettier |
| `.vue` | `vtsls` + Vue's TypeScript plugin + `vue_ls`: typed script/template expressions, component props, embedded HTML/CSS | ESLint fixes, then Prettier for the whole SFC |
| HTML | HTML LSP, Emmet, automatic tag closing/renaming | Prettier |
| CSS, SCSS, Less | CSS LSP, Emmet, color previews; Stylelint when configured | Prettier |
| Go | `gopls`: diagnostics, completion, references, hints, staticcheck | `goimports`, then `gofumpt` |
| C, C++ | `clangd`: completion, automatic includes, diagnostics, clang-tidy, refactoring, inlay hints | clang-format |
| JSON/JSONC, YAML | LSP completion and validation with SchemaStore schemas | Prettier |
| Lua | `lua_ls` with Neovim API definitions | StyLua |

### TypeScript and Vue projects

- `vtsls` uses the project's TypeScript version when available. One TypeScript
  client serves both regular TS files and Vue SFCs in a workspace, including
  navigation between them. `vue_ls` supplies Vue-specific and embedded-language
  features; its built-in TypeScript bridge remains enabled.
- Keep `typescript`, `vue`, and your framework's TS configuration in the project.
  Use a `tsconfig.json` / `jsconfig.json` that includes the files you edit. Vue 3
  and `<script setup lang="ts">` are supported directly. Vue 2 needs a compatible
  Vue language-tools version and project configuration.
- ESLint starts when the project has an ESLint configuration. Both `eslint.config.*`
  and legacy `.eslintrc*` projects are supported according to their ESLint version.
  Install ESLint and the appropriate TypeScript/Vue parsers and plugins **in the
  project**. The language server does not replace these dependencies.
- Prettier/prettierd use project-local Prettier when available and honor project
  configuration, plugins, `.editorconfig`, and ignore files. Vue support is built
  into Prettier. Formatting uses `prettierd` when available, otherwise `prettier`.
- Tailwind LSP supports Vue templates and `clsx`, `cn`, `cva`, `cx`, and `tv` calls.
  Keep Tailwind installed in the project; the server detects its configuration
  or v4 CSS entry points. Emmet is limited to markup, styles, JSX/TSX, and Vue.
- Stylelint starts only in configured projects. Install Stylelint and its config
  locally; Vue styles need a `postcss-html` override and SCSS needs the appropriate
  custom syntax/config in that project.

### Go projects

Open a module containing `go.mod` or a workspace with `go.work`. `gopls` owns LSP
features; `go.nvim` adds tests, coverage, struct tags, and code generation. Delve
and nvim-dap provide debugging.

Go buffers use real tabs. Import organization and formatting share Conform's save
hook. `golangci-lint` additionally runs after saves when a `.golangci.yml`,
`.golangci.yaml`, `.golangci.toml`, or `.golangci.json` is present. Use a linter
version compatible with the project's Go version and configuration.

### C and C++ projects

Mason installs `clangd` and `clang-format`. Completion includes function argument
placeholders and can insert missing headers when accepting a completion. Existing
snippet, signature-help, navigation, rename, and code-action keys work in C++.
Treesitter provides C/C++ highlighting and folding, plus CMake highlighting.

For accurate includes, compiler flags, and the C++ standard, generate a
`compile_commands.json` for your project. For CMake with Makefiles or Ninja:

```sh
cmake -S . -B build -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
```

clangd discovers a `build/compile_commands.json` under the project root. For other
build directory names, link the database into the project root or set
`CompileFlags: { CompilationDatabase: path/to/build }` in the project's `.clangd`.
For simple projects, a root `compile_flags.txt` can list one flag per line (for
example `-std=c++20` and `-Iinclude`). Install a C++ compiler and your project's
build tools separately; on macOS, `xcode-select --install` supplies Apple Clang
and the SDK, and `brew install cmake ninja` supplies optional CMake build tools.

Formatting honors the project's `.clang-format`; clang-tidy checks honor
`.clang-tidy`. Use `<leader>ch` to switch between a source file and its header,
`<leader>ca` for available fixes/refactors, and `<leader>ih` to toggle inlay hints.

## Everyday keys

### Completion and navigation

| Key | Action |
| --- | --- |
| `Ctrl-Space` | Request completion |
| `Ctrl-n` / `Ctrl-p`, `Tab` / `Shift-Tab` | Select completion; Tab also expands/jumps through snippets |
| `Enter` | Accept the selected completion; otherwise insert a newline |
| `Ctrl-e` | Dismiss completion |
| `Ctrl-k` | Accept Copilot's inline suggestion (`:Copilot setup` to authenticate) |
| `Ctrl-g Ctrl-s` in insert mode | Signature help |
| `gd` / `gy` / `gi` / `gr` | Definition / type definition / implementation / references |
| `gS` | TypeScript/Vue source definition |
| `<leader>ch` | C/C++: switch source/header (with clangd attached) |
| `K` | Hover documentation, with expanded TS type declarations when available |
| `<leader>rn` | Rename a symbol |
| `<leader>ca` | Code actions (normal or visual mode) |
| `<leader>ih` | Toggle inlay hints for the buffer |
| `za` / `zR` / `zM` | Toggle / open all / close all Treesitter folds |

### Formatting and diagnostics

| Key | Action |
| --- | --- |
| `Ctrl-s` | Save, fix, and format |
| `<leader>lf` | Format the file or visual selection |
| `<leader>uf` | Toggle automatic fixes/formatting for this buffer |
| `<leader>ce` | Apply ESLint fixes manually |
| `]d` / `[d` | Next / previous diagnostic |
| `<leader>d` | Diagnostic details |
| `<leader>ll` | Switch between current-line diagnostic details and inline text |
| `<leader>xx` / `<leader>xX` | Workspace / buffer diagnostics in Trouble |
| `<leader>cs` | Symbol outline |

Use `:let g:disable_autoformat = v:true` to disable automatic fixes/formatting
globally, and `v:false` to restore it. Manual formatting remains available.
Automatic fixes/formatting are also paused for buffers displayed in diff panes.

### Visual merge conflicts

Press **`<leader>mm`** (`Space m m`) inside a Git repository to open
[Diffview](https://github.com/sindrets/diffview.nvim). During a merge, rebase, or
cherry-pick, conflicted files appear in their own sidebar section, with remaining
conflict counts and a check mark once all markers in a file are resolved.

```text
Files          OURS              THEIRS
               (current)         (incoming)
               ───────────────────────────
               LOCAL — editable result
```

1. The file sidebar starts focused. Select a conflicted file with `j` / `k`, then
   `Enter`, or double-click it. The result pane is focused at the first conflict.
2. Choose ours, theirs, or both using the keys below. You can also edit the result
   directly and use `u` to undo a choice while focused in that pane.
3. Save the result with `Ctrl-s` or `:w`. When its conflicts are resolved, press
   `<leader>me` to focus the sidebar and `s` on that file to stage the saved result.
4. Repeat for the remaining files, then close with `q` or `<leader>mq`. Finish
   with `git commit`, `git rebase --continue`, or `git cherry-pick --continue`
   in your terminal, as appropriate for the operation.

| Key | Action |
| --- | --- |
| `<leader>mm` | Open the visual merge resolver / review working-tree changes |
| `<leader>mo` / `<leader>mt` | Choose ours / theirs for the conflict at the result cursor |
| `<leader>mb` | Keep both: ours followed by theirs, excluding the common ancestor |
| `<leader>mB` / `<leader>mx` | Choose the base version / remove the conflict's contents |
| `<leader>mn` / `<leader>mp`, `]x` / `[x` | Next / previous conflict |
| `Tab` / `Shift-Tab` | Next / previous file |
| `<leader>me` / `<leader>mf` | Focus / toggle the file sidebar |
| `s` in the sidebar | Stage / unstage the selected file's saved contents |
| `<leader>ml` | Cycle layouts, including a four-way view with the common ancestor |
| `g?` | Show the current pane's keybinding help |
| `q` / `<leader>mq` | Close the view |

Resolution keys operate on the conflict under the cursor in **LOCAL**, the
editable result. In this pane, `j` / `k` move the text cursor; use `<leader>me` to
return to the file list, or `<leader>mn` / `<leader>mp` to jump between conflicts.
Pane headers identify each version. During a **rebase**, Git's
“ours” is the branch being rebased onto, and “theirs” is the commit being replayed.
`<leader>mb` concatenates both sides; edit the combined result as needed.
Press `Space m` to discover the available merge actions with WhichKey.

Commands are also available directly: `:DiffviewOpen`, `:DiffviewRefresh`, and
`:DiffviewClose`. For a single file, use `:DiffviewOpen -- path/to/file`.

### GitHub pull requests and reviews (Octo)

[Octo](https://github.com/pwntester/octo.nvim) provides GitHub PR and issue pickers
and line-level review comments. Install the GitHub CLI (`brew install gh` on
macOS), then authenticate with `gh auth login`.

All shortcuts below use **Space** as `<leader>`. Press `Space o` to discover
the available Octo actions with WhichKey.

| Key | Action |
| --- | --- |
| `<leader>op` | List and open pull requests |
| `<leader>oi` | List and open issues |
| `<leader>or` | Start a review for the current PR |
| `<leader>ou` | Resume a pending review |
| `<leader>os` | Open the review submission dialog |
| `<leader>oq` | Close the review and return to the PR overview |
| `<leader>om` | Check out the PR, merge its base branch, and open the conflict resolver |
| `<leader>oa` | Add a general comment in the PR overview |
| `<leader>oE` | Edit an existing comment (uppercase `E`); from a commented diff line, focus its thread first |
| `<leader>oc` | Add a comment on the current line or visual selection in a review diff |
| `<leader>oj` / `<leader>ok` | Next / previous changed file |
| `<leader>oJ` / `<leader>oK` | Last / first changed file (uppercase `J` / `K`) |
| `<leader>oe` / `<leader>ob` | Focus / toggle the changed-files panel |
| `j` / `k`, then `Enter` in the files panel | Select and open a changed file |

File-navigation shortcuts are buffer-local to Octo review diffs, review threads,
and the files panel. Panel focus/toggle shortcuts apply in review diffs and the
files panel. Diffview uses the separate merge shortcuts documented above.

#### Resolve PR merge conflicts

From a local clone, open the PR in Octo and press **`Space o m`** from its overview
or review. Outside Octo, this uses the current branch's PR. Start with saved files
and a clean working tree. The shortcut checks out the PR using `gh`, fetches its
base branch (including for fork PRs), and merges it locally without committing.
Diffview opens with **OURS = PR branch**, **THEIRS = base branch**, and an editable
**LOCAL** result.

Use `Space m o` / `Space m t` / `Space m b` to choose ours / theirs / both,
and `Space m n` to move to the next conflict. Save each resolved file, then press
`Space m e` and `s` in the sidebar to stage it. Once all files are resolved, close
the view and run `git commit` followed by `git push` from the repository to update
the PR. This requires push access to the PR branch. A conflict-free merge also
remains available for inspection before committing.

Use `Space m m` to reopen an in-progress resolution. To cancel the merge, close
Diffview and run `git merge --abort` in the repository.

#### Review comments

1. Open a PR with `<leader>op`, then start a review with `<leader>or` (or resume
   one with `<leader>ou`).
2. Switch files with `<leader>oj` / `<leader>ok`, or use `<leader>oe` to choose
   one from the files panel.
3. Move to a line or select several lines with `V`, then press `<leader>oc`.
   Write the comment and save it with `:w`.
4. Press `<leader>os` when ready. In the submission dialog, use normal-mode
   `Ctrl-a` to approve, `Ctrl-m` to submit comments, or `Ctrl-r` to request changes.

For a general PR comment, return to the PR overview with `<leader>oq` if a review
is open, then press `<leader>oa`. Write the comment and save with `:w` to post it.
The general-comment shortcut is buffer-local to the PR overview; `<leader>oc`
adds line-level comments in the review diff.

To edit a line-level comment, move to its commented line in the review diff
(`]t` / `[t` navigates threads), then press `<leader>oE`. This focuses the thread
and enters insert mode on an editable comment, choosing the first editable one
if necessary. In a PR overview or thread buffer, place the cursor in the comment
you want to edit and press `<leader>oE`. Save with `:w` to update GitHub. Use
`]c` / `[c` in the comment buffer to navigate between comments in a conversation.

The A/B diff buffers are intentionally non-modifiable; file navigation works
without enabling editing. If a shortcut produces a `modifiable` error, press
`Esc` and check `:verbose nmap <Space>oj` in that buffer. After changing the Octo
configuration, restart Neovim and reopen the review to load its buffer mappings.
Use `:checkhealth octo` to check the setup.

### TypeScript / Vue refactoring

| Key | Action |
| --- | --- |
| `<leader>to` | Organize imports |
| `<leader>ta` | Add missing imports |
| `<leader>tu` | Remove unused imports |
| `<leader>tf` | Apply TypeScript fixes |
| `<leader>tr` | Rename the current file and update imports |
| `<leader>tc` | Open the active tsconfig |

Use `<leader>tr` or `:VtsRename old/path new/path` for import-aware file renaming.
`:VtsExec` also exposes project reload, TypeScript version selection, and other
TypeScript commands.

### Go and debugging

| Key | Action |
| --- | --- |
| `<leader>gt` / `<leader>gT` / `<leader>gn` | Test package / file / nearest function |
| `<leader>gc` | Coverage |
| `<leader>gi` | Organize imports |
| `<leader>gfd` | Add a function description template |
| `<leader>gfs` / `<leader>gat` / `<leader>gae` | Fill struct / add tags / add error check |
| `<leader>db` / `<leader>dc` | Toggle breakpoint / start or continue debugging |
| `<leader>do` / `<leader>di` / `<leader>dO` | Step over / into / out |
| `<leader>dq` / `<leader>du` | End session / toggle debug UI |

## Maintenance and troubleshooting

- `:LspInfo` or `:checkhealth vim.lsp`: attached clients and server configuration.
  Expect `vtsls` in TS files, `vtsls` + `vue_ls` in Vue files, one `gopls` in Go,
  and `clangd` in C/C++ files.
  ESLint, Stylelint, Emmet, and Tailwind may also attach where relevant.
- `:ConformInfo`: chosen formatters, availability, and formatter logs.
- `:Mason`: installation status. `:MasonToolsInstall` repairs missing tools;
  `:MasonToolsUpdate` explicitly updates them.
- `:checkhealth nvim-treesitter`: parser/compiler prerequisites. `:TSInstallAll`
  installs the configured parsers; `:TSUpdate` updates installed parsers.
- `:VtsExec restart_tsserver`: restart TypeScript after dependency/config changes.
- `:LspEslintFixAll` / `:LspStylelintFixAll`: project-specific lint fixes.

### Configuration layout

- `lua/plugins/tools.lua`: authoritative Mason installation list and PATH setup.
- `lua/configs/lspconfig.lua`: language-server settings and explicit activation.
- `lua/configs/conform.lua`: formatters and ordered save-time ESLint fixes.
- `lua/plugins/typescript.lua`: completion, snippets, and TypeScript commands.
- `lua/plugins/vue.lua`: HTML/Vue tag editing.
- `lua/plugins/go.lua`: Go test and debug tools.
- `lua/plugins/diagnostics.lua`: Trouble and project-aware Go linting.
- `lua/plugins/git.lua`, `lua/configs/diffview.lua`, `lua/configs/octo_conflicts.lua`: Octo GitHub reviews, visual diffs, and PR merge resolution.
- `lua/plugins/init.lua`: Treesitter parser list and core plugin loading.
- `lua/mappings.lua`, `lua/autocmds.lua`, `lua/options.lua`: editor behavior.

## Credits

Built on [NvChad](https://github.com/NvChad/NvChad), whose starter was inspired by
the [LazyVim starter](https://github.com/LazyVim/starter).
