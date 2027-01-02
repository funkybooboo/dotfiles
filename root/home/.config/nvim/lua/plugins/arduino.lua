-- Arduino (the Nano on the 8-bit breadboard computer): the language
-- server wraps clangd, feeding it compile commands generated from
-- arduino-cli for the sketch dir. The board is fixed here so any
-- .ino dir just works; the .c sketches in the 8bit repo ride the
-- clangd lane (c-cpp.lua) until that repo names its flash lane.
return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        arduino_language_server = {
          -- clangd and arduino-cli are auto-detected on $PATH:
          -- the 000623 migration puts arduino-language-server,
          -- arduino-cli and clang (clangd) in /usr/bin; mason's
          -- clangd (c-cpp.lua) shadows it inside nvim, either works.
          -- Without an explicit -fqbn the server starts broken
          -- (upstream issue #207), so the Nano is named here.
          cmd = {
            "arduino-language-server",
            "-fqbn",
            "arduino:avr:nano",
          },
        },
      },
    },
  },

  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, _)
      -- .ino is C++ in disguise; no dedicated parser exists, so the
      -- cpp parser highlights it (cpp itself is ensured by c-cpp.lua).
      vim.treesitter.language.register("cpp", "arduino")
    end,
  },
}
