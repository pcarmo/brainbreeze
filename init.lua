-- brainbreeze/init.lua — v0.0 (ultra-MVP)
-- Single job: read the current file path + line number and append it to a log file.
-- No git, no repo IDs, no JSON, no UI. Just write a line to disk.
--
-- Log format (tab-separated):
--   <ISO8601 timestamp>\t<absolute file path>:<line>

local M = {}

local log_path = vim.fn.stdpath("data") .. "/brainbreeze_log.txt"

local function append_line(s)
    local ok, err = pcall(function()
        local f = assert(io.open(log_path, "a"))
        f:write(s)
        f:close()
    end)
    if not ok then
        vim.notify("brainbreeze: failed to write log: " .. tostring(err), vim.log.levels.ERROR)
    end
end
a
local function iso8601()
    return os.date("%Y-%m-%dT%H:%M:%S%z")
end

function M.save_here()
    local buf = vim.api.nvim_get_current_buf()
    local file = vim.api.nvim_buf_get_name(buf)
    if file == nil or file == "" then
        return vim.notify("brainbreeze: buffer has no file name", vim.log.levels.WARN)
    end
    local cur = vim.api.nvim_win_get_cursor(0) -- {line (1-based), col}
    local line = cur[1]
    local entry = string.format("%s\t%s:%d\n", iso8601(), vim.fn.fnamemodify(file, ":p"), line)
    append_line(entry)
    vim.notify("brainbreeze: saved " .. vim.fn.fnamemodify(file, ":t") .. ":" .. line, vim.log.levels.INFO)
end

function M.show_log()
    vim.cmd.edit(vim.fn.fnameescape(log_path))
end

function M.setup()
    vim.api.nvim_create_user_command("BBSaveHere", function() M.save_here() end, {})
    vim.api.nvim_create_user_command("BBShowLog", function() M.show_log() end, {})
end

return M
