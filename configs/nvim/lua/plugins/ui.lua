-- UI sobre tokyonight-moon. Solo grupos de highlight y opciones: se calculan
-- una vez al cargar el colorscheme, sin coste por redraw.
return {
  {
    "folke/tokyonight.nvim",
    opts = {
      on_highlights = function(hl, c)
        local blend = require("tokyonight.util").blend_bg
        -- Diff: línea con tinte suave, carácter con el mismo tono más intenso. Los colores de sintaxis
        -- principales medidos mantienen >= 4.5:1 sobre el tinte de línea; tokens tenues (Comment) y el
        -- tinte por carácter quedan por debajo: revisar en el terminal real. El relleno de DiffDelete es aparte.
        local add, del, chg = blend(c.green, 0.12), blend(c.red, 0.14), blend(c.blue, 0.10)
        local add_txt, del_txt, chg_txt = blend(c.green, 0.22), blend(c.red, 0.26), blend(c.blue, 0.24)
        hl.DiffAdd = { bg = add }
        hl.DiffDelete = { bg = del, fg = blend(c.red, 0.40) } -- relleno "╱" tenue
        hl.DiffChange = { bg = chg }
        hl.DiffText = { bg = chg_txt }
        hl.DiffTextAdd = { bg = add_txt }
        -- gitsigns: preview_hunk inline y word_diff (por defecto solo "reverse")
        hl.GitSignsAddInline = { bg = add_txt }
        hl.GitSignsDeleteInline = { bg = del_txt }
        hl.GitSignsChangeInline = { bg = chg_txt }
        hl.GitSignsAddLnInline = { bg = add_txt }
        hl.GitSignsDeleteLnInline = { bg = del_txt }
        hl.GitSignsChangeLnInline = { bg = chg_txt }
        hl.GitSignsAddPreview = { bg = add }
        hl.GitSignsDeletePreview = { bg = del }
        -- codediff.nvim (rama features): carácter explícito en vez de brillo derivado
        hl.UiDiffCharAdd = { bg = add_txt }
        hl.UiDiffCharDelete = { bg = del_txt }
        -- Error: el rojo por defecto (#c53b53) da 3.0:1 sobre el fondo; red da 5.9:1
        hl.DiagnosticError = { fg = c.red }
        hl.DiagnosticVirtualTextError = { fg = c.red, bg = blend(c.red, 0.10) }
        hl.DiagnosticVirtualLinesError = { fg = c.red }
        -- Números relativos y separadores de ventana legibles (1.56:1 y 1.09:1 por defecto)
        hl.LineNr = { fg = c.dark3 }
        hl.LineNrAbove = { fg = c.dark3 }
        hl.LineNrBelow = { fg = c.dark3 }
        hl.WinSeparator = { fg = c.fg_gutter }
      end,
    },
  },
  {
    -- Sin ruta de símbolos de trouble en la statusline: evita que se refresquen los símbolos LSP
    -- automáticamente al editar y moverse (medidas en reports/T4-UI.md). Bajo demanda: <leader>cs.
    -- Para recuperarla, borra esta spec.
    "nvim-lualine/lualine.nvim",
    init = function()
      vim.g.trouble_lualine = false
    end,
  },
  {
    "esmuellert/codediff.nvim",
    optional = true, -- solo aplica si otra spec añade el plugin
    opts = {
      highlights = { char_insert = "UiDiffCharAdd", char_delete = "UiDiffCharDelete" },
    },
  },
  {
    "folke/noice.nvim",
    -- Evita avisos por cada cliente LSP que no devuelve documentación.
    opts = { lsp = { hover = { silent = true } } },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        ["*"] = {
          keys = {
            {
              "K",
              function()
                -- Docs.get("hover") borra el contenido; consulta el mensaje existente.
                -- Usa internos de noice: si cambian, cae al hover normal en vez de fallar.
                local closed = pcall(function()
                  local docs = package.loaded["noice.lsp.docs"]
                  local hover = docs._messages.hover
                  assert(hover and hover:win())
                  docs.hide(hover)
                end)
                if not closed then
                  vim.lsp.buf.hover()
                end
              end,
              desc = "Toggle Hover",
            },
          },
        },
      },
    },
  },
}
