-- ~/.config/nvim/lua/plugins/telescope.lua

return {
  -- { "nvim-telescope/telescope.nvim", enable = false },
  "nvim-telescope/telescope.nvim",

  opts = {
    defaults = {
      find_files = {
        hidden = true, -- Menampilkan file tersembunyi dalam pencarian
        follow = true, -- Ikuti symlink jika ada
        no_ignore = false, -- Pastikan file yang diabaikan oleh `.gitignore` tetap dicari
      },
    },
  },

  keys = {
    -- disable the keymap to grep files
    { "<leader>/", false },
    -- change a keymap

    -- add a keymap to browse plugin files
    {
      "<leader>fp",
      function()
        require("telescope.builtin").find_files({ cwd = require("lazy.core.config").options.root })
      end,
      desc = "Find Plugin File",
    },

    --  add a keymap selection environment fro rest nvim
    {
      "<leader>re",
      function()
        -- Load extension secara on-demand agar aman dan tidak memberatkan startup
        require("telescope").load_extension("rest")
        require("telescope").extensions.rest.select_env()
      end,
      desc = "REST: Select Environment (.env)",
    },
  },
}
-- return {
--   {
--     "nvim-telescope/telescope-fzf-native.nvim",
--     build = "make",
--     config = function()
--       require("telescope").load_extension("fzf")
--     end,
--   },
-- }
