require("options")
require("keymaps")
require("plugins")
require("lsp")

-- Colours come from the terminal: notermguicolors limits nvim to the 16 ANSI
-- palette slots, and the built-in "default" scheme maps every group onto
-- those slots. Change the terminal's theme (ghostty/config) and nvim follows,
-- same as helix (base16_terminal), tmux, bat, delta, fzf and btop.
-- &background is still auto-detected from the terminal's reported bg.
vim.o.termguicolors = false
vim.cmd.colorscheme("default")
