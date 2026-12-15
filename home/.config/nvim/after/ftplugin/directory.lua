vim.keymap.set('n', '<CR>', '<Plug>(nvim-dir-open)', { buffer = true })
vim.keymap.set('n', 'l', '<Plug>(nvim-dir-open)', { buffer = true })
vim.keymap.set('n', 'h', '<Plug>(nvim-dir-up)', { buffer = true })

vim.keymap.set('n', 'N', function()
  local dir = vim.api.nvim_buf_get_name(0)
  vim.ui.input({ prompt = 'New file or directory: ' }, function(input)
    if input == nil or input == '' or input == '/' then
      return
    end
    local invalid = vim.tbl_contains(vim.split(input, '/'), function(v)
      return v == '.' or v == '..' or v:find('\0', 1, true)
    end, { predicate = true })
    if invalid then
      vim.notify('Invalid: ' .. input, vim.log.levels.WARN)
      return
    end

    local path = vim.fs.joinpath(dir, input)
    if vim.endswith(input, '/') then
      vim.fs.mkdir(path, { parents = true })
    else
      vim.fs.mkdir(vim.fs.dirname(path), { parents = true })
      local fd, err = vim.uv.fs_open(path, 'wx', tonumber('666', 8))
      if not fd then
        vim.notify('Cannot create: ' .. err, vim.log.levels.WARN)
        return
      end
      vim.uv.fs_close(fd)
    end
    require('nvim.dir')._reload()
  end)
end, { buffer = true })
