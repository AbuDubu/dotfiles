-- ansi: a colorscheme that uses only the terminal's 16 palette slots, so nvim
-- follows the terminal theme like helix (base16_terminal), tmux, bat and fzf.
-- Needs `termguicolors = false` (init.lua). Numbers are ANSI indices:
--   0 black   1 red   2 green   3 yellow   4 blue   5 magenta   6 cyan   7 white
--   8-15 the bright variants. "NONE" = the terminal's own fg/bg.
--
-- Why not the built-in "default" scheme: in 16-colour mode it only colours
-- strings, functions and identifiers; keywords, types, numbers and comments
-- are all plain fg, so it looks nearly monochrome.

vim.cmd("highlight clear")
if vim.fn.exists("syntax_on") == 1 then
    vim.cmd("syntax reset")
end
vim.g.colors_name = "ansi"

local function hi(group, fg, bg, attrs)
    local spec = attrs or {}
    spec.ctermfg = fg
    spec.ctermbg = bg
    vim.api.nvim_set_hl(0, group, spec)
end
local function link(group, target)
    vim.api.nvim_set_hl(0, group, { link = target })
end

local black, red, green, yellow, blue, magenta, cyan, white = 0, 1, 2, 3, 4, 5, 6, 7
local grey = 8 -- bright black: comments, line numbers, borders

-- ── Editor UI ────────────────────────────────────────────────────────────
hi("Normal", "NONE", "NONE")
hi("NormalFloat", "NONE", "NONE")
hi("FloatBorder", grey, "NONE")
hi("FloatTitle", blue, "NONE", { bold = true })
hi("WinSeparator", grey, "NONE")
hi("LineNr", grey, "NONE")
hi("LineNrAbove", grey, "NONE")
hi("LineNrBelow", grey, "NONE")
hi("CursorLineNr", yellow, "NONE", { bold = true })
hi("CursorLine", "NONE", "NONE")
hi("CursorColumn", "NONE", black)
hi("ColorColumn", "NONE", black)
hi("SignColumn", "NONE", "NONE")
hi("FoldColumn", grey, "NONE")
hi("Folded", grey, "NONE", { italic = true })
hi("Visual", "NONE", "NONE", { reverse = true })
hi("Search", black, yellow)
hi("CurSearch", black, red, { bold = true })
link("IncSearch", "CurSearch")
hi("Substitute", black, magenta)
hi("MatchParen", yellow, "NONE", { bold = true, underline = true })
hi("NonText", grey, "NONE")
hi("Whitespace", grey, "NONE")
hi("SpecialKey", grey, "NONE")
hi("EndOfBuffer", grey, "NONE")
hi("Conceal", grey, "NONE")
hi("Directory", blue, "NONE", { bold = true })
hi("Title", blue, "NONE", { bold = true })
hi("StatusLine", white, black)
hi("StatusLineNC", grey, black)
hi("TabLine", grey, black)
hi("TabLineFill", "NONE", black)
hi("TabLineSel", black, blue, { bold = true })
hi("WinBar", white, "NONE", { bold = true })
hi("WinBarNC", grey, "NONE")
hi("Pmenu", "NONE", black)
hi("PmenuSel", black, blue, { bold = true })
hi("PmenuSbar", "NONE", black)
hi("PmenuThumb", "NONE", grey)
hi("PmenuKind", magenta, black)
hi("PmenuExtra", grey, black)
hi("PmenuMatch", yellow, black, { bold = true })
hi("PmenuMatchSel", black, blue, { bold = true, underline = true })
hi("QuickFixLine", "NONE", "NONE", { bold = true, reverse = true })
hi("ModeMsg", "NONE", "NONE", { bold = true })
hi("MoreMsg", green, "NONE")
hi("Question", green, "NONE")
hi("ErrorMsg", red, "NONE", { bold = true })
hi("WarningMsg", yellow, "NONE")
hi("WildMenu", black, blue)
hi("SpellBad", "NONE", "NONE", { undercurl = true, ctermfg = red })
hi("SpellCap", "NONE", "NONE", { undercurl = true })
hi("SpellRare", "NONE", "NONE", { undercurl = true })
hi("SpellLocal", "NONE", "NONE", { undercurl = true })

-- ── Syntax ───────────────────────────────────────────────────────────────
hi("Comment", grey, "NONE", { italic = true })
hi("Constant", yellow, "NONE")
hi("String", green, "NONE")
hi("Character", green, "NONE")
hi("Number", yellow, "NONE")
hi("Boolean", yellow, "NONE")
hi("Float", yellow, "NONE")
hi("Identifier", "NONE", "NONE")
hi("Function", blue, "NONE")
hi("Statement", magenta, "NONE")
hi("Conditional", magenta, "NONE")
hi("Repeat", magenta, "NONE")
hi("Label", magenta, "NONE")
hi("Operator", "NONE", "NONE")
hi("Keyword", magenta, "NONE")
hi("Exception", magenta, "NONE")
hi("PreProc", red, "NONE")
hi("Include", red, "NONE")
hi("Define", red, "NONE")
hi("Macro", red, "NONE")
hi("PreCondit", red, "NONE")
hi("Type", cyan, "NONE")
hi("StorageClass", magenta, "NONE")
hi("Structure", cyan, "NONE")
hi("Typedef", cyan, "NONE")
hi("Special", cyan, "NONE")
hi("SpecialChar", red, "NONE")
hi("Tag", blue, "NONE")
hi("Delimiter", "NONE", "NONE")
hi("SpecialComment", grey, "NONE", { bold = true })
hi("Debug", red, "NONE")
hi("Underlined", "NONE", "NONE", { underline = true })
hi("Error", red, "NONE", { bold = true })
hi("Todo", black, yellow, { bold = true })
hi("Added", green, "NONE")
hi("Changed", yellow, "NONE")
hi("Removed", red, "NONE")

-- ── Treesitter (most @groups already link to the ones above) ────────────
hi("@variable", "NONE", "NONE")
link("@variable.builtin", "Special")
link("@variable.parameter", "Identifier")
hi("@variable.member", "NONE", "NONE")
hi("@property", "NONE", "NONE")
link("@constant.builtin", "Constant")
link("@function.builtin", "Function")
link("@function.macro", "Macro")
link("@constructor", "Type")
hi("@module", cyan, "NONE")
link("@type.builtin", "Type")
link("@keyword.import", "Include")
link("@keyword.directive", "PreProc")
link("@punctuation", "Delimiter")
link("@punctuation.special", "Special")
link("@string.escape", "SpecialChar")
link("@string.regexp", "SpecialChar")
link("@tag", "Tag")
hi("@tag.attribute", cyan, "NONE")
link("@tag.delimiter", "Delimiter")
hi("@markup.heading", blue, "NONE", { bold = true })
hi("@markup.strong", "NONE", "NONE", { bold = true })
hi("@markup.italic", "NONE", "NONE", { italic = true })
hi("@markup.strikethrough", "NONE", "NONE", { strikethrough = true })
hi("@markup.underline", "NONE", "NONE", { underline = true })
link("@markup.raw", "String")
hi("@markup.link", cyan, "NONE", { underline = true })
link("@markup.link.label", "Function")
link("@markup.list", "Special")
link("@markup.quote", "Comment")
link("@diff.plus", "Added")
link("@diff.minus", "Removed")
link("@diff.delta", "Changed")
hi("@lsp.type.unresolvedReference", "NONE", "NONE", { undercurl = true })

-- ── Diagnostics / LSP ────────────────────────────────────────────────────
local diag = { Error = red, Warn = yellow, Info = blue, Hint = cyan, Ok = green }
for name, c in pairs(diag) do
    hi("Diagnostic" .. name, c, "NONE")
    hi("DiagnosticVirtualText" .. name, c, "NONE", { italic = true })
    hi("DiagnosticUnderline" .. name, "NONE", "NONE", { undercurl = true })
    link("DiagnosticSign" .. name, "Diagnostic" .. name)
    link("DiagnosticFloating" .. name, "Diagnostic" .. name)
end
hi("DiagnosticUnnecessary", grey, "NONE")
hi("DiagnosticDeprecated", "NONE", "NONE", { strikethrough = true })
hi("LspReferenceText", "NONE", "NONE", { underline = true })
link("LspReferenceRead", "LspReferenceText")
link("LspReferenceWrite", "LspReferenceText")
hi("LspInlayHint", grey, "NONE", { italic = true })
hi("LspSignatureActiveParameter", yellow, "NONE", { bold = true, underline = true })

-- ── Diff ─────────────────────────────────────────────────────────────────
hi("DiffAdd", green, "NONE")
hi("DiffDelete", red, "NONE")
hi("DiffChange", yellow, "NONE")
hi("DiffText", yellow, "NONE", { bold = true, reverse = true })

-- ── Plugins ──────────────────────────────────────────────────────────────
-- telescope
link("TelescopeBorder", "FloatBorder")
link("TelescopeTitle", "FloatTitle")
link("TelescopeSelection", "PmenuSel")
hi("TelescopeMatching", yellow, "NONE", { bold = true })
hi("TelescopePromptPrefix", blue, "NONE")
-- blink.cmp
link("BlinkCmpMenu", "Pmenu")
link("BlinkCmpMenuBorder", "FloatBorder")
link("BlinkCmpMenuSelection", "PmenuSel")
link("BlinkCmpDoc", "NormalFloat")
link("BlinkCmpDocBorder", "FloatBorder")
link("BlinkCmpSignatureHelpBorder", "FloatBorder")
link("BlinkCmpLabelMatch", "PmenuMatch")
link("BlinkCmpKind", "PmenuKind")
hi("BlinkCmpLabelDeprecated", grey, "NONE", { strikethrough = true })
hi("BlinkCmpGhostText", grey, "NONE", { italic = true })
-- oil
link("OilDir", "Directory")
-- treesitter-context
hi("TreesitterContext", "NONE", black)
hi("TreesitterContextLineNumber", grey, black)
hi("TreesitterContextBottom", "NONE", "NONE", { underline = true, ctermfg = grey })
-- mason
link("MasonHeader", "TabLineSel")
link("MasonHighlight", "Function")
link("MasonHighlightBlock", "PmenuSel")
link("MasonMuted", "Comment")
