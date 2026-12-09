return {
  { "dobsontom/dbt-ft.nvim" },
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "jinja", "jinja_inline", "sql" } },
  },
  {
    "neovim/nvim-lspconfig",
    opts = { servers = { dbt = { mason = vim.fn.executable("dbt") == 0 } } },
  },
  {
    "mason-org/mason.nvim",
    opts = { ensure_installed = { "sqlfmt" } },
  },
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        dbt = { "dbt_format" },
        sql = { "sqlfmt" },
        mysql = { "sqlfmt" },
        plsql = { "sqlfmt" },
      },
      formatters = {
        dbt_format = {
          command = "dbt",
          args = { "format", "$FILENAME" },
          stdin = false,
          cwd = function(_, ctx)
            return vim.fs.root(ctx.dirname, "dbt_project.yml")
          end,
          require_cwd = true,
        },
      },
    },
  },
  {
    "mfussenegger/nvim-lint",
    opts = function(_, opts)
      opts.linters_by_ft.dbt = { "sqlfluff_dbt" }
      opts.linters.sqlfluff_dbt = vim.tbl_extend("force", require("lint").linters.sqlfluff, {
        stdin = false,
        args = { "lint", "--format=json" },
        condition = function()
          return not vim.bo.modified and vim.fn.filereadable(vim.api.nvim_buf_get_name(0)) == 1
        end,
      })
    end,
  },
}
