local COMPOSE_FILES = {
  "compose.yaml",
  "compose.yml",
  "docker-compose.yaml",
  "docker-compose.yml",
}

local function find_compose_root()
  local buf_path = vim.api.nvim_buf_get_name(0)
  local start = (buf_path ~= "" and vim.fn.filereadable(buf_path) == 1) and vim.fs.dirname(buf_path) or vim.fn.getcwd()
  local found = vim.fs.find(COMPOSE_FILES, { path = start, upward = true, stop = vim.uv.os_homedir() })[1]
  return found and vim.fs.dirname(found) or nil
end

local function open_terminal(cmd, opts)
  Snacks.terminal(cmd, opts)
end

local function is_terminal_running(term)
  if not (term and term:buf_valid()) then
    return false
  end
  local chan = vim.bo[term.buf].channel
  return chan and chan > 0 and vim.fn.jobwait({ chan }, 0)[1] == -1
end

local function open_compose(args)
  local root = find_compose_root()
  if not root then
    vim.notify("No compose file found upward from current buffer/cwd", vim.log.levels.WARN, { title = "Docker" })
    return
  end
  local cmd = vim.list_extend({ "docker", "compose" }, args)
  local opts = { cwd = root, auto_close = false }
  local existing = Snacks.terminal.get(cmd, vim.tbl_extend("force", opts, { create = false }))
  if existing and not is_terminal_running(existing) then
    local buf = existing.buf
    existing:close()
    if buf and vim.api.nvim_buf_is_valid(buf) then
      pcall(vim.api.nvim_buf_delete, buf, { force = true })
    end
  end
  open_terminal(cmd, opts)
end

return {
  {
    "folke/which-key.nvim",
    optional = true,
    opts = {
      spec = {
        { "<leader>k", group = "docker" },
      },
    },
  },
  {
    "folke/snacks.nvim",
    keys = {
      {
        "<leader>kd",
        function()
          if vim.fn.executable("lazydocker") ~= 1 then
            vim.notify("lazydocker not found on PATH", vim.log.levels.ERROR, { title = "Docker" })
            return
          end
          open_terminal({ "lazydocker" }, { cwd = find_compose_root() or vim.fn.getcwd() })
        end,
        desc = "Lazydocker",
      },
      {
        "<leader>kp",
        function()
          open_compose({ "ps" })
        end,
        desc = "Docker Compose ps",
      },
      {
        "<leader>kl",
        function()
          open_compose({ "logs", "-f", "--tail", "100" })
        end,
        desc = "Docker Compose logs",
      },
      {
        "<leader>ks",
        function()
          open_terminal({ "docker", "stats" })
        end,
        desc = "Docker stats",
      },
    },
  },
}
