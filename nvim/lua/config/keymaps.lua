-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local map = vim.keymap.set

local function git_root_or_nil()
  -- 1) Try current buffer path
  local buf_name = vim.api.nvim_buf_get_name(0)
  if buf_name ~= "" then
    local from_buf = vim.fs.find(".git", { path = buf_name, upward = true })[1]
    if from_buf then
      return vim.fn.fnamemodify(from_buf, ":h")
    end
  end

  -- 2) Try current working directory
  local from_cwd = vim.fs.find(".git", { path = vim.uv.cwd(), upward = true })[1]
  if from_cwd then
    return vim.fn.fnamemodify(from_cwd, ":h")
  end

  return nil
end

if vim.fn.executable("lazygit") == 1 then
  map("n", "<leader>gg", function()
    local ok, snacks = pcall(require, "snacks")
    if not ok then
      vim.notify("Snacks.nvim no está disponible", vim.log.levels.ERROR)
      return
    end

    local git_root = git_root_or_nil()
    if not git_root then
      vim.notify("No estoy dentro de un repo git. Abrí nvim en el proyecto o hacé :cd a su raíz.", vim.log.levels.WARN)
      return
    end

    snacks.lazygit({ cwd = git_root })
  end, { desc = "Lazygit (Git Root seguro)" })
end
