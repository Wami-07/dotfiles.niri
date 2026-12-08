 local M = {}

function M.setup()
  require('base16-colorscheme').setup({
    base00 = '#151929',
    base01 = '#1c2236',
    base02 = '#222a44',
    base03 = '#626571',
    base04 = '#afb0b6',
    base05 = '#f2f2f3',
    base06 = '#f2f2f3',
    base07 = '#f2f2f3',
    base08 = '#fd4663',
    base09 = '#b566cc',
    base0A = '#7d5cd6',
    base0B = '#6784e4',
    base0C = '#d696e9',
    base0D = '#93a7ec',
    base0E = '#ac96e9',
    base0F = '#ccbef4',
  })

  local hi = function(group, opts)
    vim.api.nvim_set_hl(0, group, opts)
  end

  -- telescope.nvim
  hi('TelescopeNormal',         { fg = '#f2f2f3',          bg = '#151929' })
  hi('TelescopeBorder',         { fg = '#626571',             bg = '#151929' })
  hi('TelescopePromptNormal',   { fg = '#f2f2f3',          bg = '#151929' })
  hi('TelescopePromptBorder',   { fg = '#626571',             bg = '#151929' })
  hi('TelescopePromptPrefix',   { fg = '#6784e4',             bg = '#151929' })
  hi('TelescopePromptCounter',  { fg = '#afb0b6',  bg = '#151929' })
  hi('TelescopePromptTitle',    { fg = '#151929',             bg = '#6784e4' })
  hi('TelescopePreviewTitle',   { fg = '#151929',             bg = '#7d5cd6' })
  hi('TelescopeResultsTitle',   { fg = '#151929',             bg = '#b566cc' })
  hi('TelescopeSelection',      { fg = '#f2f2f3',          bg = '#222a44' })
  hi('TelescopeSelectionCaret', { fg = '#6784e4',             bg = '#222a44' })
  hi('TelescopeMatching',       { fg = '#6784e4',             bold = true })

  -- mini.pick
  hi('MiniPickNormal',         { fg = '#f2f2f3',          bg = '#151929' })
  hi('MiniPickBorder',         { fg = '#626571',             bg = '#151929' })
  hi('MiniPickPrompt',   { fg = '#f2f2f3',          bg = '#151929' })
  hi('MiniPickPromptPrefix',   { fg = '#6784e4',             bg = '#151929' })
  hi('MiniPickBorderText',    { fg = '#151929',             bg = '#6784e4' })
  hi('MiniPickMatchCurrent',      { fg = '#f2f2f3',          bg = '#222a44' })
  hi('MiniPickPromptCaret', { fg = '#6784e4',             bg = '#222a44' })
  hi('MiniPickMatchRanges',       { fg = '#6784e4',             bold = true })
end

-- Register a signal handler for SIGUSR1 (matugen updates).
-- The handler re-requires this module, which re-runs the code below, so the
-- previous handle is stopped first; otherwise handlers double on every signal.
if _G.__matugen_signal then
  _G.__matugen_signal:stop()
  _G.__matugen_signal:close()
end

local signal = vim.uv.new_signal()
_G.__matugen_signal = signal
signal:start(
  'sigusr1',
  vim.schedule_wrap(function()
    package.loaded['matugen'] = nil
    require('matugen').setup()
  end)
)

return M
