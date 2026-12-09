return {
  {
    "lmilojevicc/herdr-splits.nvim",
    -- setup() escribe la config que leen los scripts de herdr; fuera de herdr usa wincmd normal
    event = "VeryLazy",
    -- Sincroniza los scripts de Herdr sólo al construir el plugin.
    build = function()
      local splits = require("herdr-splits")
      local config = require("herdr-splits.config")
      local previous = config.auto_sync_herdr
      config.auto_sync_herdr = true
      local ok, err = pcall(splits.sync_herdr)
      config.auto_sync_herdr = previous
      if not ok then
        error(err, 0)
      end
    end,
    opts = { auto_sync_herdr = false },
  },
}
