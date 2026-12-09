-- Perfil profesional (NVIM_PROFILE=profesional): prettier y eslint usan la config común
-- de ~/.config/etraid-linter-formatter en todos los proyectos.
local base = vim.fn.expand("~/.config/etraid-linter-formatter")
local prettier_bin = base .. "/node_modules/.bin/prettier" -- versión fijada por el equipo
local prettier_config = base .. "/.prettierrc.json"
local eslint_config = base .. "/eslint.config.mjs"
local eslint_bin = base .. "/node_modules/.bin/eslint"
-- El LSP de eslint no ejecuta el binario: carga la librería eslint del node_modules donde está instalado
local eslint_node_path = vim.fs.dirname(vim.fs.dirname(eslint_bin))

return {
  {
    "stevearc/conform.nvim",
    opts = {
      formatters = {
        prettier = { command = prettier_bin, prepend_args = { "--config", prettier_config } },
      },
    },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        eslint = {
          settings = {
            nodePath = eslint_node_path,
            options = { overrideConfigFile = eslint_config },
          },
          -- lspconfig sólo arranca eslint si el proyecto tiene su propio eslint.config/.eslintrc;
          -- con la config común debe arrancar siempre (salvo en proyectos Deno)
          root_dir = function(bufnr, on_dir)
            if vim.fs.root(bufnr, { "deno.json", "deno.jsonc", "deno.lock" }) then
              return
            end
            local lockfiles = { "package-lock.json", "yarn.lock", "pnpm-lock.yaml", "bun.lockb", "bun.lock" }
            on_dir(vim.fs.root(bufnr, { lockfiles, ".git" }) or vim.fn.getcwd())
          end,
        },
      },
    },
  },
}
