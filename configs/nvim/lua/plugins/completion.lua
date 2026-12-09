return {
  {
    "saghen/blink.cmp",
    -- Inicializar el menú antes de la primera entrada en modo inserción.
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      keymap = {
        preset = "enter",
        ["<Tab>"] = { "accept", "snippet_forward", "fallback" },
        ["<C-y>"] = false,
      },
      completion = {
        list = { selection = { preselect = true, auto_insert = false } },
      },
    },
  },
}
