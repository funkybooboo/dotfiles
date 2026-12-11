-- neotest.lua -- adapter wiring for LazyVim's test.core extra.
--
-- The extra (lazyvim.json -> lazyvim.plugins.extras.test.core) provides the
-- <leader>t keymaps (tt run file, tr nearest, td debug nearest via the DAP
-- strategy, ...) and the neotest core config, which `require`s every entry in
-- opts.adapters. So each adapter PLUGIN must actually be installed -> declare
-- it as a dependency of the neotest spec here, or require() throws.

return {
  "nvim-neotest/neotest",
  dependencies = {
    "nvim-neotest/neotest-python",
    -- The dap strategy (<leader>td) needs a registered "python" DAP adapter;
    -- nvim-dap-python's config (dap.lua) registers it from Mason's debugpy.
    "mfussenegger/nvim-dap-python",
  },
  opts = {
    adapters = {
      ["neotest-python"] = {
        -- problem_practice tests are unittest classes in `test.py` /
        -- `test_*.py` files, not pytest's discovery layout.
        runner = "unittest",
        -- Default is_test_file only matches `test_*.py`; these files are
        -- often just `test.py`, so accept any test-prefixed name. Keep
        -- solution.py etc. out so <leader>tt stays meaningful.
        is_test_file = function(path)
          return vim.fn.fnamemodify(path, ":t"):match("^test.*%.py$") ~= nil
        end,
      },
    },
  },
}
