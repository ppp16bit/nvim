local M = {}

function M.setup()
  local api = vim.api
  local window, buffer
  local group = api.nvim_create_augroup("FileInfoFooter", { clear = true })

  local function close()
    if window and api.nvim_win_is_valid(window) then
      api.nvim_win_close(window, true)
    end
    window, buffer = nil, nil
  end

  local function update()
    if vim.fn.getcmdtype() ~= "" then
      return
    end
    local buf = api.nvim_get_current_buf()
    local name = api.nvim_buf_get_name(buf)
    if vim.bo[buf].buftype ~= "" or name == "" then
      close()
      return
    end
    if vim.o.cmdheight == 0 then
      vim.o.cmdheight = 1
    end
    local lines = api.nvim_buf_line_count(buf)
    local bytes = api.nvim_buf_get_offset(buf, lines)
    if vim.bo[buf].fileformat == "dos" and bytes > 0 then
      bytes = bytes + lines - (vim.bo[buf].endofline and 0 or 1)
    end
    local state = (vim.bo[buf].readonly or not vim.bo[buf].modifiable) and "ro" or "w"
    local text = (' "%s" %dL, %dB [%s]%s'):format(
      vim.fn.strtrans(vim.fn.fnamemodify(name, ":t")), lines, bytes, state, vim.bo[buf].modified and " [+]" or ""
    )

    if not window or not api.nvim_win_is_valid(window) then
      buffer = api.nvim_create_buf(false, true)
      vim.bo[buffer].bufhidden = "wipe"
      window = api.nvim_open_win(buffer, false, {
        relative = "laststatus", row = 1, col = 0, width = vim.o.columns, height = 1,
        focusable = false, mouse = false, style = "minimal", border = "none", zindex = 200, noautocmd = true,
      })
      vim.wo[window].winhighlight = "NormalFloat:Normal,Normal:Normal"
      vim.wo[window].wrap = false
    elseif api.nvim_win_get_width(window) ~= vim.o.columns then
      api.nvim_win_set_width(window, vim.o.columns)
    end
    if api.nvim_buf_get_lines(buffer, 0, 1, false)[1] ~= text then
      api.nvim_buf_set_lines(buffer, 0, 1, false, { text })
    end
  end

  api.nvim_create_autocmd({ "CmdlineEnter", "TabLeave" }, { group = group, callback = close })
  api.nvim_create_autocmd({
    "BufEnter", "WinEnter", "TabEnter", "CmdlineLeave", "BufFilePost", "BufWritePost",
    "TextChanged", "TextChangedI", "BufModifiedSet", "VimResized", "VimEnter",
  }, { group = group, callback = vim.schedule_wrap(update) })
  api.nvim_create_autocmd("OptionSet", {
    group = group, pattern = { "readonly", "modifiable", "endofline", "fileformat", "cmdheight" },
    callback = vim.schedule_wrap(update),
  })
  vim.schedule(update)
end

return M
