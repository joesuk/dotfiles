-- Loaded only when nvim runs inside kitty (see init.vim / ~/.local/bin/vw).
-- Vimwiki buffers have filetype "vimwiki" but are markdown underneath.
vim.treesitter.language.register('markdown', 'vimwiki')

local fts = { 'markdown', 'vimwiki' }

local ok_rm, rm = pcall(require, 'render-markdown')
if ok_rm then
  rm.setup({
    file_types = fts,
    -- Keep editing feel close to plain vimwiki: show raw text on the cursor line.
    render_modes = { 'n', 'c' },
    heading = { sign = false, icons = {} },
    code = { sign = false },
    pipe_table = { preset = 'round', cell = 'padded' },
    -- vimwiki uses [text](link) everywhere; just show the text, no icons.
    link = { enabled = true, hyperlink = '', wiki = { icon = '' } },
    bullet = { enabled = false },
  })
end

local ok_img, image = pcall(require, 'image')
if ok_img then
  image.setup({
    backend = 'kitty',
    processor = 'magick_cli',
    integrations = {
      markdown = {
        enabled = true,
        filetypes = fts,
        clear_in_insert_mode = true,
        only_render_image_at_cursor = false,
        -- notion exports use %20 in paths
        resolve_image_path = function(doc, img, fallback)
          img = img:gsub('%%(%x%x)', function(h) return string.char(tonumber(h, 16)) end)
          return fallback(doc, img)
        end,
      },
    },
    max_width_window_percentage = 60,
    max_height_window_percentage = 50,
    window_overlap_clear_enabled = true,
  })
end
