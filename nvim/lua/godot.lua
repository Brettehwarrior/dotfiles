-- Godot Editor External Text Editor Settings:
-- --server /tmp/godot.pipe --remote-send "<esc>:n {file}<CR>:call cursor({line},{col})<CR>"
local M = {}

local pipe = "/tmp/godot.pipe"

local function get_godot_root(bufnr)
  local file = vim.api.nvim_buf_get_name(bufnr)
  if file == "" then
    return nil
  end

  return vim.fs.root(vim.fs.dirname(file), { "project.godot" })
end

local function start_nvim_server()
  if vim.tbl_contains(vim.fn.serverlist(), pipe) then
    return
  end

  local ok, err = pcall(vim.fn.serverstart, pipe)
  if not ok then
    vim.notify(
      "Couldn't start Neovim server at " .. pipe .. ": " .. tostring(err),
      vim.log.levels.ERROR
    )
  end
end

local function setup_godot_lsp(bufnr)
  local root = get_godot_root(bufnr)
  if not root then
    return
  end

  local port = tonumber(vim.env.GDScript_Port) or 6005

  vim.lsp.start({
    name = "Godot",
    cmd = vim.lsp.rpc.connect("127.0.0.1", port),
    root_dir = root,
  })
end

-- Start Neovim's RPC listener for any file inside a Godot project,
-- including .cs files and files in project subfolders.
vim.api.nvim_create_autocmd("BufEnter", {
  callback = function(ev)
    if get_godot_root(ev.buf) then
      start_nvim_server()
    end
  end,
})

-- Connect to Godot's GDScript language server only for GDScript buffers.
vim.api.nvim_create_autocmd("FileType", {
  pattern = "gdscript",
  callback = function(ev)
    setup_godot_lsp(ev.buf)
  end,
})

return M
