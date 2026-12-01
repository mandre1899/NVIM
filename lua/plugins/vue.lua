return {
  -- Auto-close HTML tags (useful for Vue templates)
  {
    "windwp/nvim-ts-autotag",
    ft = { "html", "vue", "javascriptreact", "typescriptreact" },
    opts = {
      opts = {
        enable_close = true,
        enable_rename = true,
        enable_close_on_slash = true,
      },
    },
  },
}
