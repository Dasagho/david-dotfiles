-- Keep VERSION, COMMIT, and LIB_SHA256 in sync whenever bumping codediff.nvim
local VERSION = "4.0.8"
local COMMIT = "eee54e78e6f152a6eb03b090e95f7576c96a5ad9"
local LIB_SHA256 = "3967eae44afcf771223814d030f843c4dd92c57516471193ab174aa8b830a137"
local LIB_URL = string.format(
  "https://github.com/esmuellert/codediff.nvim/releases/download/v%s/libvscode_diff_linux_x64_%s.so",
  VERSION,
  VERSION
)

local function lib_path(plugin_dir)
  return plugin_dir .. "/libvscode_diff_" .. VERSION .. ".so"
end

local function verify_and_install_lib(plugin)
  local target = lib_path(plugin.dir)
  local tmp = plugin.dir .. "/.libvscode_diff.download." .. vim.fn.getpid()

  local function sha256_file(path)
    local res = vim.system({ "sha256sum", path }, { text = true }):wait()
    if res.code ~= 0 then
      return nil, "sha256sum failed: " .. (res.stderr or res.stdout or "")
    end
    local digest = (res.stdout or ""):match("^(%x+)")
    return digest and digest:lower() or nil, nil
  end

  if vim.fn.filereadable(target) == 1 then
    local existing = sha256_file(target)
    if existing == LIB_SHA256 then
      return
    end
    vim.fn.delete(target)
  end

  local dl = vim
    .system({ "curl", "-fsSL", "--retry", "2", "--max-time", "120", "-o", tmp, LIB_URL }, { text = true })
    :wait()
  if dl.code ~= 0 then
    vim.fn.delete(tmp)
    error("codediff.nvim: failed to download native diff library: " .. (dl.stderr or dl.stdout or ""))
  end

  local actual, hash_err = sha256_file(tmp)
  if not actual then
    vim.fn.delete(tmp)
    error("codediff.nvim: " .. (hash_err or "failed to compute sha256"))
  end

  if actual ~= LIB_SHA256 then
    vim.fn.delete(tmp)
    error(string.format("codediff.nvim: sha256 mismatch for %s (expected %s, got %s)", LIB_URL, LIB_SHA256, actual))
  end

  local ok, rename_err = vim.uv.fs_rename(tmp, target)
  if not ok then
    vim.fn.delete(tmp)
    error("codediff.nvim: failed to install library to " .. target .. ": " .. tostring(rename_err))
  end
end

return {
  {
    "esmuellert/codediff.nvim",
    commit = COMMIT,
    cmd = { "CodeDiff", "VscodeDiff" },
    init = function()
      vim.env.VSCODE_DIFF_NO_AUTO_INSTALL = "1"
      vim.env.CODEDIFF_WATCHER_NO_AUTO_INSTALL = "1"
    end,
    build = verify_and_install_lib,
    keys = {
      { "<leader>gv", "<cmd>CodeDiff<cr>", desc = "CodeDiff (Working Tree)" },
      { "<leader>gV", "<cmd>CodeDiff history<cr>", desc = "CodeDiff History" },
    },
    opts = {},
    config = function(plugin, opts)
      require("codediff").setup(opts)

      local target = lib_path(plugin.dir)
      local function guarded_diff(cmd_opts)
        if vim.fn.filereadable(target) ~= 1 then
          vim.notify(
            "codediff.nvim: native diff library missing; run :Lazy build codediff.nvim",
            vim.log.levels.ERROR,
            { title = "CodeDiff" }
          )
          return
        end
        require("codediff.commands").vscode_diff(cmd_opts)
      end
      local cmd_spec = {
        nargs = "*",
        bang = true,
        range = true,
        complete = function(arg_lead, cmd_line)
          return require("codediff.commands").complete(arg_lead, cmd_line)
        end,
        desc = "Live code review workspace for Neovim",
      }
      for _, name in ipairs({ "CodeDiff", "VscodeDiff" }) do
        vim.api.nvim_create_user_command(name, guarded_diff, cmd_spec)
      end
    end,
  },
}
