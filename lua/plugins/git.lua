return {
  {
    "pwntester/octo.nvim",
    cmd = "Octo",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-telescope/telescope.nvim",
      "nvim-tree/nvim-web-devicons",
    },
    keys = {
      { "<leader>op", "<cmd>Octo pr list<cr>", desc = "GitHub: list pull requests" },
      { "<leader>oP", "<cmd>Octo pr create<cr>", desc = "GitHub: create pull request" },
      { "<leader>oi", "<cmd>Octo issue list<cr>", desc = "GitHub: list issues" },
      { "<leader>or", "<cmd>Octo review start<cr>", desc = "GitHub: start review" },
      { "<leader>ou", "<cmd>Octo review resume<cr>", desc = "GitHub: resume review" },
      { "<leader>os", "<cmd>Octo review submit<cr>", desc = "GitHub: submit review" },
      { "<leader>oq", "<cmd>Octo review close<cr>", desc = "GitHub: close review" },
      {
        "<leader>om",
        function()
          require("configs.octo_conflicts").resolve()
        end,
        desc = "GitHub: resolve PR merge conflicts",
      },
      {
        "<leader>oE",
        function()
          local utils = require "octo.utils"
          local buffer = utils.get_current_buffer()
          local from_diff = not buffer
          if from_diff then
            require("octo.reviews.thread-panel").show_review_threads(true)
            buffer = utils.get_current_buffer()
          end
          if not buffer then
            vim.notify("Move to a commented line or an Octo comment first", vim.log.levels.INFO)
            return
          end
          local comment = buffer:get_comment_at_cursor()
          if from_diff and (not comment or not comment.viewerCanUpdate) then
            for _, candidate in ipairs(buffer.commentsMetadata) do
              if candidate.viewerCanUpdate then
                buffer:navigate_to_comment { id = candidate.id }
                comment = buffer:get_comment_at_cursor()
                break
              end
            end
          end
          if not comment or not comment.viewerCanUpdate then
            vim.notify("Place the cursor in a comment you can edit", vim.log.levels.INFO)
            return
          end
          vim.cmd "startinsert"
        end,
        desc = "GitHub: edit existing comment",
      },
    },
    opts = function()
      local mappings = {}
      mappings.pull_request = {
        add_comment = { lhs = "<leader>oa", desc = "add general PR comment" },
      }
      for _, context in ipairs { "review_diff", "review_thread", "file_panel" } do
        mappings[context] = {
          select_next_entry = { lhs = "<leader>oj", desc = "next changed file" },
          select_prev_entry = { lhs = "<leader>ok", desc = "previous changed file" },
          select_last_entry = { lhs = "<leader>oJ", desc = "last changed file" },
          select_first_entry = { lhs = "<leader>oK", desc = "first changed file" },
        }
      end
      for _, context in ipairs { "review_diff", "file_panel" } do
        mappings[context].focus_files = { lhs = "<leader>oe", desc = "focus changed files panel" }
        mappings[context].toggle_files = { lhs = "<leader>ob", desc = "toggle changed files panel" }
      end
      mappings.review_diff.add_review_comment = {
        lhs = "<leader>oc",
        desc = "add review comment",
        mode = { "n", "x" },
      }
      return {
        picker = "telescope",
        enable_builtin = true,
        mappings = mappings,
      }
    end,
  },
  {
    "sindrets/diffview.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    cmd = {
      "DiffviewOpen",
      "DiffviewClose",
      "DiffviewFileHistory",
      "DiffviewFocusFiles",
      "DiffviewToggleFiles",
      "DiffviewRefresh",
      "DiffviewLog",
    },
    keys = {
      {
        "<leader>mm",
        "<cmd>DiffviewOpen<cr><cmd>DiffviewFocusFiles<cr>",
        desc = "Merge: open visual resolver / diff",
      },
      { "<leader>mq", "<cmd>DiffviewClose<cr>", desc = "Merge: close visual resolver" },
    },
    opts = function()
      return require "configs.diffview"
    end,
  },
  {
    "folke/which-key.nvim",
    opts = function(_, opts)
      opts.spec = opts.spec or {}
      table.insert(opts.spec, { "<leader>m", group = "Merge / diff" })
      table.insert(opts.spec, { "<leader>o", group = "GitHub / Octo" })
    end,
  },
}
