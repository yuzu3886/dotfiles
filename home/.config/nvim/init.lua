if vim.loader then
  vim.loader.enable()
end

local group = vim.api.nvim_create_augroup("MyGroup")

vim.opt.autocomplete = true
vim.opt.autocompletedelay = 100
vim.opt.backspace = { "indent", "eol", "nostop" }
vim.opt.clipboard = { "unnamed", "unnamedplus" }
vim.opt.cmdheight = 0
vim.opt.complete:prepend({ "o" })
vim.opt.completeopt = { "menuone", "noselect" }
vim.opt.expandtab = true
vim.opt.ignorecase = true
vim.opt.list = true
vim.opt.listchars = { tab = ">_", trail = "-" }
vim.opt.pumblend = 20
vim.opt.pumheight = 10
vim.opt.scrolloff = 5
vim.opt.shiftwidth = 0
vim.opt.signcolumn = "yes"
vim.opt.smartcase = true
vim.opt.softtabstop = -1
vim.opt.swapfile = false
vim.opt.tabstop = 2
vim.opt.virtualedit = { "block" }
vim.opt.wildignorecase = true

vim.keymap.set("c", "<C-n>", "<Down>")
vim.keymap.set("c", "<C-p>", "<Up>")

local ui2_ok, ui2 = pcall(require, "vim._core.ui2")
if ui2_ok then
  ui2.enable({ msg = { targets = "msg" } })

  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "msg",
    callback = function()
      vim.api.nvim_win_set_config(0, { border = { "", "", "", " ", "", "", "", " " } })
      vim.wo[0].winhighlight = vim.wo[0].winhighlight .. ",FloatBorder:NormalFloat"
    end,
  })

  local last_progress_messages = {}
  vim.api.nvim_create_autocmd("LspProgress", {
    group = group,
    callback = function(ev)
      local value = ev.data.params.value
      if type(value) ~= "table" or not value.kind then
        return
      end
      local client = vim.lsp.get_client_by_id(ev.data.client_id)
      local client_name = client and client.name or "LSP"
      local is_end = value.kind == "end"
      local id = ("lsp.%d.%s"):format(ev.data.client_id, tostring(ev.data.params.token))

      local message
      if is_end then
        message = value.message or "done"
        last_progress_messages[id] = nil
      else
        message = value.message or last_progress_messages[id] or ""
        last_progress_messages[id] = message
      end

      vim.api.nvim_echo({ { message } }, is_end, {
        id = id,
        kind = "progress",
        source = "vim.lsp",
        title = ("%s: %s"):format(client_name, value.title or "progress"),
        status = is_end and "success" or "running",
        percent = is_end and 100 or value.percentage,
      })
    end,
  })
end

vim.filetype.add({
  extension = {
    gotmpl = "gotmpl",
    tmpl = "gotmpl",
  },
})

if vim.fn.executable("fcitx5-remote") == 1 then
  vim.api.nvim_create_autocmd("InsertLeave", {
    group = group,
    callback = function()
      vim.system({ "fcitx5-remote", "-c" })
    end,
  })
end

if vim.fn.has("gui_running") == 1 then
  vim.opt.guifont = { "SOROEMONO:h12" }
end

vim.api.nvim_create_autocmd("PackChanged", {
  group = group,
  callback = function(ev)
    if ev.data.spec.name == "nvim-treesitter" and ev.data.kind ~= "delete" then
      if not ev.data.active then
        vim.cmd.packadd("nvim-treesitter")
      end
      vim.cmd.TSUpdate()
    end
  end,
})

vim.pack.add({ "https://github.com/cocopon/iceberg.vim" })
vim.cmd.colorscheme("iceberg")

vim.pack.add({ "https://github.com/nvim-treesitter/nvim-treesitter" })
require("nvim-treesitter").install({ "gleam", "go", "rust" })
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  callback = function()
    pcall(vim.treesitter.start)
  end,
})

vim.pack.add({ "https://github.com/neovim/nvim-lspconfig" })
vim.diagnostic.config({
  severity_sort = true,
  virtual_lines = true,
})
vim.api.nvim_create_autocmd("LspAttach", {
  group = group,
  callback = function(ev)
    vim.keymap.set("n", "K", function()
      vim.lsp.buf.hover({
        border = "single",
        max_width = 80,
        max_height = 10,
      })
    end, { buffer = ev.buf })
  end,
})
vim.lsp.enable({ "gleam", "gopls", "rust_analyzer" })

vim.pack.add({ "https://github.com/stevearc/conform.nvim" })
require("conform").setup({
  formatters_by_ft = {
    gleam = { "gleam" },
    go = { "gofmt" },
    rust = { "rustfmt" },
  },
  format_on_save = {
    timeout_ms = 500,
    lsp_format = "fallback",
  },
})
