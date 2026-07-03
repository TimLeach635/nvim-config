return {
  -- black handles line wrapping; ruff's own E501 uses its own default
  -- line-length and doesn't read [tool.black], so it just double-reports
  -- lines black already considers fine. Silence it.
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        pyright = {
          -- point pyright at each project's poetry-managed .venv without
          -- touching project files (kept nvim-only since I'm the only one
          -- on the team using pyright/nvim for this)
          before_init = function(_, config)
            local venv = config.root_dir .. "/.venv"
            if vim.fn.isdirectory(venv) == 1 then
              -- mutate config.settings/python in place rather than
              -- reassigning: vim.lsp.Client snapshots a reference to
              -- config.settings at construction time (before before_init
              -- runs), so replacing the table wholesale (e.g. via
              -- vim.tbl_deep_extend, which always returns a new table)
              -- leaves the client's copy stale and the settings never
              -- actually reach the server.
              config.settings = config.settings or {}
              config.settings.python = config.settings.python or {}
              config.settings.python.pythonPath = venv .. "/bin/python"
              config.settings.python.venvPath = config.root_dir
              config.settings.python.venv = ".venv"
            end
          end,
        },
        ruff = {
          init_options = {
            settings = {
              lint = { ignore = { "E501" } },
            },
          },
        },
        -- installed in mason from past experimentation but never referenced
        -- in config; mason-lspconfig's automatic_enable was silently
        -- attaching it to every python buffer, and its bundled pycodestyle
        -- checker (79-char default) was the real source of the E501 noise.
        pylsp = { enabled = false },
      },
    },
  },
}
