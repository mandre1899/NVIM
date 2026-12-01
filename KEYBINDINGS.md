# Keybindings

This is the effective keybinding reference for this Neovim configuration and a
translation guide for recreating the same muscle memory in Obsidian.

## Notation

- `<leader>` is `Space`.
- `<localleader>` is not configured, so Neovim normally uses `\`.
- `Ctrl-x`, `Alt-x`, and `Shift-x` mean holding the named modifier.
- Keys are normal-mode mappings unless another mode or context is stated.
- **Custom** mappings are defined by this repository. **Inherited** mappings
  come from NvChad or a configured plugin.
- Buffer-local mappings override global mappings while their plugin view is
  focused.

## Obsidian migration shortlist

These actions have a direct or useful conceptual equivalent in Obsidian. Start
with this table before reproducing language-server or Git workflows.

| Current key | Neovim action | Suggested Obsidian action |
| --- | --- | --- |
| `jk` | Leave insert mode | Leave insert mode with Obsidian Vim mode |
| `Ctrl-s` | Save | Save current file |
| `;` | Enter command mode | Keep as Vim command mode |
| `Ctrl-h/j/l` | Move to the left/down/right window | Focus left/down/right pane |
| `Ctrl-k` | Accept Copilot in insert mode; disabled otherwise | Candidate for focus-up only if the Copilot conflict is resolved |
| `Ctrl-n` | Toggle file tree | Toggle or focus Files |
| `<leader>e` | Focus and refresh file tree | Focus Files |
| `<leader>ff` | Find files | Quick switcher / open note |
| `<leader>fa` | Find all files | Search all files, including hidden content if supported |
| `<leader>fw` | Live grep | Search all notes |
| `<leader>fb` | List open buffers | Switch tab / open note |
| `<leader>fo` | Recently opened files | Recent files |
| `<leader>fz` | Search current buffer | Search current note |
| `<leader>fh` | Search help | Open command palette or help |
| `<leader>ma` | Search marks | Bookmarks |
| `gd` | Go to definition | Follow link under cursor |
| `gr` | Find references | Show backlinks |
| `K` | Hover documentation | Show link preview |
| `<leader>rn` | Rename symbol | Rename current note |
| `<leader>ca` | Code actions | Command palette / contextual action |
| `<leader>/` | Toggle comment | Toggle comment, if provided by an Obsidian plugin |
| `<leader>x` | Close buffer | Close current tab |
| `Tab` / `Shift-Tab` | Next / previous buffer | Next / previous tab when not completing text |
| `<leader>n` | Toggle line numbers | Toggle line numbers, if exposed by a plugin |
| `<leader>wK` | Show all keybindings | Open hotkey reference |
| `<leader>wk` | Query a keybinding | Search commands / hotkeys |
| `]t` / `[t` | Next / previous TODO | Next / previous task or TODO, if supported |
| `za` / `zR` / `zM` | Toggle / open all / close all folds | Fold heading / unfold all / fold all |

Obsidian hotkeys do not natively support every Vim-style multi-key sequence.
Bindings such as `Space f f` may require a Vim keymap plugin or custom Vim
commands rather than Obsidian's regular Hotkeys settings.

## Portable editor bindings

### Editing and UI

| Key | Mode | Action | Origin |
| --- | --- | --- | --- |
| `jk` | Insert | Return to normal mode | Custom |
| `;` | Normal | Enter command-line mode, like `:` | Custom |
| `Ctrl-s` | Normal, insert, visual | Save the current file | Custom |
| `Ctrl-c` | Normal | Copy the whole file to the system clipboard | Inherited |
| `Esc` | Normal | Clear search highlighting | Inherited |
| `<leader>/` | Normal, visual | Toggle comment on the line or selection | Inherited |
| `<leader>n` | Normal | Toggle absolute line numbers | Inherited |
| `<leader>wK` | Normal | Show all WhichKey mappings | Inherited |
| `<leader>wk` | Normal | Prompt for a WhichKey lookup | Inherited |
| `q` | Selected utility buffers | Close the current utility window | Custom, contextual |

`q` closes help, LSP info, man, notifications, quickfix, query, Spectre,
startup-time, Treesitter playground, and Plenary test popup windows.

### Windows, buffers, and files

| Key | Action | Origin |
| --- | --- | --- |
| `Ctrl-h` / `Ctrl-j` / `Ctrl-l` | Focus left / lower / right window | Inherited |
| `Ctrl-k` | Reserved for Copilot; window-up is currently unavailable on this key | Custom override |
| `<leader>b` | Create a new buffer | Inherited |
| `Tab` / `Shift-Tab` | Next / previous buffer | Inherited |
| `<leader>x` | Close the current buffer | Inherited |
| `Ctrl-n` | Toggle NvimTree | Inherited |
| `<leader>e` | Focus and refresh NvimTree | Custom override |

The buffer mappings depend on NvChad's tabufline being enabled.

### Search and discovery

| Key | Action | Origin |
| --- | --- | --- |
| `<leader>ff` | Find files | Inherited |
| `<leader>fa` | Find all files, including hidden and ignored files | Inherited |
| `<leader>fw` | Search text across the workspace | Inherited |
| `<leader>fb` | List open buffers | Inherited |
| `<leader>fo` | List recently opened files | Inherited |
| `<leader>fz` | Search the current buffer | Inherited |
| `<leader>fh` | Search help tags | Inherited |
| `<leader>ma` | Search marks | Inherited |
| `<leader>cm` | Search Git commits | Inherited |
| `<leader>pt` | Show hidden terminals | Inherited |
| `<leader>th` | Choose an NvChad theme | Inherited |

### Completion and insert mode

| Key | Action | Origin |
| --- | --- | --- |
| `Ctrl-Space` | Request completion | Custom |
| `Ctrl-n` / `Ctrl-p` | Select next / previous completion | Custom |
| `Tab` / `Shift-Tab` | Select completion or jump forward / backward through a snippet | Custom |
| `Enter` | Accept the selected completion; otherwise insert a newline | Custom |
| `Ctrl-e` | Dismiss completion | Custom override |
| `Ctrl-d` / `Ctrl-f` | Scroll completion documentation up / down | Custom |
| `Ctrl-k` | Accept Copilot's inline suggestion | Custom |
| `Ctrl-g Ctrl-s` | Show signature help | Custom |
| `Ctrl-b` | Move to the beginning of the line | Inherited |
| `Ctrl-h/j/l` | Move left / down / right | Inherited |
| `Alt-e` | Fast-wrap an automatic pair | Plugin default |

Copilot's default `Tab` mapping is disabled so completion and snippets own
`Tab`. Autopairs may make `Ctrl-h`, `Ctrl-w`, and `Backspace` pair-aware.

### Navigation and LSP

| Key | Action | Origin |
| --- | --- | --- |
| `gd` | Go to definition | Custom |
| `gD` | Go to declaration | Custom |
| `gi` | Go to implementation | Custom |
| `gy` | Go to type definition | Custom |
| `gr` | Find references | Custom |
| `gS` | Go to TypeScript/Vue source definition | Custom |
| `K` | Show hover documentation and expanded TS type details | Custom |
| `<leader>rn` | Rename symbol | Custom override |
| `<leader>ca` | Show code actions; works on a visual selection too | Custom |
| `<leader>ch` | Switch C/C++ source and header when clangd is attached | Custom, contextual |
| `<leader>ih` | Toggle inlay hints for the current buffer | Custom |

### Formatting and diagnostics

| Key | Action | Origin |
| --- | --- | --- |
| `<leader>lf` | Format the file or visual selection | Custom |
| `<leader>fm` | Format with Conform and an LSP fallback | Inherited |
| `<leader>uf` | Toggle format-on-save for the current buffer | Custom |
| `<leader>ce` | Apply all ESLint fixes | Custom |
| `]d` / `[d` | Next / previous diagnostic and show its details | Custom |
| `<leader>d` | Show diagnostic details | Custom |
| `<leader>ll` | Toggle current-line diagnostic details versus inline text | Custom |
| `<leader>ds` | Put diagnostics in the location list | Inherited |
| `<leader>xx` / `<leader>xX` | Workspace / current-buffer diagnostics in Trouble | Custom |
| `<leader>cs` | Symbol outline in Trouble | Custom |
| `<leader>cl` | LSP locations in Trouble | Custom |
| `<leader>xL` / `<leader>xQ` | Location list / quickfix list in Trouble | Custom |
| `<leader>xt` | Show all TODO comments | Custom |
| `<leader>xT` | Show TODO, FIX, and FIXME comments | Custom |
| `]t` / `[t` | Next / previous TODO comment | Custom |

### Native folds

Treesitter folding is enabled, so Neovim's native fold keys are useful without
additional mappings.

| Key | Action |
| --- | --- |
| `za` | Toggle the fold under the cursor |
| `zo` / `zc` | Open / close the fold under the cursor |
| `zR` / `zM` | Open / close all folds |

## Development workflows

### Git hunks

These mappings appear when Gitsigns attaches to a file.

| Key | Action |
| --- | --- |
| `]h` / `[h` | Next / previous hunk |
| `<leader>ghp` | Preview hunk |
| `<leader>ghb` | Show full blame for the line |
| `<leader>ghd` | Diff the current file |
| `<leader>ghs` | Stage the hunk or visual selection |
| `<leader>ghr` | Reset the hunk or visual selection |

### TypeScript and Vue

| Key | Action |
| --- | --- |
| `<leader>to` | Organize imports |
| `<leader>ta` | Add missing imports |
| `<leader>tu` | Remove unused imports |
| `<leader>tf` | Apply TypeScript fixes |
| `<leader>tr` | Rename the file and update imports |
| `<leader>tc` | Open the active project configuration |

### Go

| Key | Action |
| --- | --- |
| `<leader>gt` | Run package tests |
| `<leader>gT` | Test the current file |
| `<leader>gn` | Test the nearest function |
| `<leader>gc` | Show coverage |
| `<leader>gi` | Organize imports |
| `<leader>gfd` | Add a function description template |
| `<leader>gfs` | Fill a struct |
| `<leader>gat` | Add struct tags |
| `<leader>gae` | Add an `if err` check |

### Debugging

| Key | Action |
| --- | --- |
| `<leader>db` | Toggle breakpoint |
| `<leader>dc` | Start or continue debugging |
| `<leader>do` / `<leader>di` / `<leader>dO` | Step over / into / out |
| `<leader>dq` | Terminate the session |
| `<leader>du` | Toggle the debug UI |

During a go.nvim debug session, temporary single-letter mappings replace many
normal operations: `r` run, `c` continue, `n` step over, `s` step into, `o` step
out, `S` stop, `b` breakpoint, `P` pause, and `p` evaluate. They are removed when
the debug session ends.

### Tailwind values

| Key | Action |
| --- | --- |
| `Ctrl-a` | Tailwind-aware increment, falling back to native increment |
| `Ctrl-x` | Tailwind-aware decrement, falling back to native decrement |

## Plugin view appendix

### NvimTree

| Key | Action |
| --- | --- |
| `Enter` / `o` | Open the selected node |
| `Tab` | Preview the selected node |
| `Ctrl-v` / `Ctrl-x` / `Ctrl-t` | Open in vertical split / horizontal split / tab |
| `a` / `r` / `d` | Create / rename / delete |
| `c` / `x` / `p` | Copy / cut / paste |
| `y` / `Y` / `gy` | Copy name / relative path / absolute path |
| `P` / `Backspace` | Parent directory / close directory |
| `H` / `I` | Toggle dotfiles / Git-ignored files |
| `f` / `F` | Start / clear live filter |
| `R` | Reload the tree |
| `g?` | Show help |
| `q` | Close the tree |

### Telescope

| Key | Mode | Action |
| --- | --- | --- |
| `Ctrl-n` / `Ctrl-p` | Insert | Next / previous result |
| `j` / `k` | Normal | Next / previous result |
| `Enter` | Either | Open the selected result |
| `Ctrl-x` / `Ctrl-v` / `Ctrl-t` | Either | Open in horizontal split / vertical split / tab |
| `Tab` / `Shift-Tab` | Either | Toggle selection and move |
| `Ctrl-q` | Either | Send results to quickfix |
| `Ctrl-u` / `Ctrl-d` | Either | Scroll preview up / down |
| `Esc` or `q` | Normal | Close the picker |
| `Ctrl-c` | Insert | Close the picker |
| `?` | Normal | Show picker mappings |

### Trouble

| Key | Action |
| --- | --- |
| `Enter` | Jump to the item |
| `o` | Jump and close Trouble |
| `]]` / `[[` | Next / previous item |
| `p` / `P` | Preview / toggle preview |
| `zo` / `zc` / `za` | Open / close / toggle fold |
| `r` | Refresh |
| `q` | Close Trouble |
| `?` | Show help |

### Terminal

| Key | Mode | Action |
| --- | --- | --- |
| `<leader>h` / `<leader>v` | Normal | Open a horizontal / vertical terminal |
| `Alt-h` / `Alt-v` | Normal, terminal | Toggle horizontal / vertical terminal |
| `Alt-i` | Normal, terminal | Toggle floating terminal |
| `Ctrl-x` | Terminal | Leave terminal mode |

### Diffview and merge conflicts

| Key | Action |
| --- | --- |
| `<leader>mm` | Open Diffview and focus its file panel |
| `<leader>mq` or `q` | Close Diffview |
| `<leader>mo` / `<leader>mt` | Choose ours / theirs |
| `<leader>mb` | Keep ours followed by theirs |
| `<leader>mB` / `<leader>mx` | Choose base / remove conflict contents |
| `<leader>mn` / `<leader>mp` | Next / previous conflict |
| `<leader>me` / `<leader>mf` | Focus / toggle the file panel |
| `<leader>ml` | Cycle layouts |
| `Tab` / `Shift-Tab` | Next / previous file |
| `Enter` in file panel | Open the file and focus the editable result |
| `s` in file panel | Stage / unstage the selected file |
| `g?` | Show contextual help |

Diffview's usual `<leader>ca` mapping is disabled so the global LSP code action
remains available.

### GitHub and Octo

| Key | Action |
| --- | --- |
| `<leader>op` / `<leader>oP` | List / create pull requests |
| `<leader>oi` | List issues |
| `<leader>or` / `<leader>ou` | Start / resume a review |
| `<leader>os` / `<leader>oq` | Submit / close a review |
| `<leader>om` | Check out a PR, merge its base, and open conflict resolution |
| `<leader>oa` | Add a general PR comment from a PR overview |
| `<leader>oc` | Add a review comment on a line or visual selection |
| `<leader>oE` | Edit an existing comment |
| `<leader>oj` / `<leader>ok` | Next / previous changed file |
| `<leader>oJ` / `<leader>oK` | Last / first changed file |
| `<leader>oe` / `<leader>ob` | Focus / toggle changed-files panel |
| `]t` / `[t` | Next / previous review thread |
| `]c` / `[c` | Next / previous comment |
| `Ctrl-b` / `Ctrl-y` | Open in browser / copy URL |

Octo also retains its `<localleader>` mappings, normally prefixed by `\`. Use
the plugin's contextual help for less common label, assignee, reaction, merge,
reviewer, and thread actions.

## Effective overrides and conflicts

| Key | Effective behavior | What it replaces or affects |
| --- | --- | --- |
| `Ctrl-k` | Accept Copilot in insert mode; disabled elsewhere | NvChad's insert move-up and normal window-up mappings |
| `<leader>rn` | Rename symbol | NvChad's relative-number toggle |
| `<leader>e` | Focus and refresh NvimTree | NvChad's focus-only mapping |
| `<leader>gt` | Run Go package tests globally | NvChad's Telescope Git-status mapping |
| `Ctrl-e` in insert mode | Dismiss completion | NvChad's move-to-end-of-line mapping after completion loads |
| `<leader>ch` in clangd buffers | Switch source/header | NvChad's cheatsheet mapping in those buffers |
| `[t` / `]t` in Octo review diffs | Previous / next review thread | Global TODO navigation in that context |
| `<leader>d` | Show diagnostic details | Also prefixes debug mappings, so Neovim waits briefly for another key |

## Sources

Custom mappings are primarily defined in:

- `lua/mappings.lua`
- `lua/autocmds.lua`
- `lua/configs/lspconfig.lua`
- `lua/configs/diffview.lua`
- `lua/plugins/diagnostics.lua`
- `lua/plugins/frontend.lua`
- `lua/plugins/git.lua`
- `lua/plugins/init.lua`
- `lua/plugins/typescript.lua`

Inherited mappings come from the pinned NvChad and plugin versions in
`lazy-lock.json`. Plugin defaults may change when those versions are updated.
