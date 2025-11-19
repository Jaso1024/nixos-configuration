{ config, lib, pkgs, ... }:

{
  options.modules.home.editors.neovim.enable = lib.mkEnableOption "Neovim editor configuration";

  config = lib.mkIf config.modules.home.editors.neovim.enable {
    programs.neovim = {
      enable = true;
      viAlias = true;
      vimAlias = true;
      plugins = with pkgs.vimPlugins; [
        nvim-tree-lua
        nvim-web-devicons
        telescope-nvim
        plenary-nvim
      ];
      extraLuaConfig = ''
        vim.g.mapleader = ' '

        vim.opt.shortmess:append('I')

        require('nvim-tree').setup({
          view = { width = 32 },
          renderer = { icons = { show = { git = false } } },
          hijack_cursor = true,
          respect_buf_cwd = true,
          sync_root_with_cwd = true,
          on_attach = function(bufnr)
            local api = require('nvim-tree.api')
            local function opts(desc)
              return { desc = 'nvim-tree: ' .. desc, buffer = bufnr, noremap = true, silent = true, nowait = true }
            end
            api.config.mappings.default_on_attach(bufnr)
            vim.keymap.set('n', 'l', api.node.open.edit, opts('Open/Edit or Expand/Collapse'))
            vim.keymap.set('n', 'h', api.node.navigate.parent_close, opts('Close Directory'))
          end,
        })
        vim.keymap.set('n', '<leader>e', ':NvimTreeToggle<CR>', { silent = true, desc = 'Toggle file explorer' })

        local telescope = require('telescope')
        telescope.setup({ defaults = { mappings = { i = { ["<esc>"] = require('telescope.actions').close } } } })
        vim.keymap.set('n', '<leader>ff', require('telescope.builtin').find_files, { desc = 'Find files' })
        vim.keymap.set('n', '<leader>fg', require('telescope.builtin').live_grep, { desc = 'Live grep' })

       local function set_transparent()
          vim.api.nvim_set_hl(0, 'Normal',      { bg = 'none' })
          vim.api.nvim_set_hl(0, 'NormalNC',    { bg = 'none' })
          vim.api.nvim_set_hl(0, 'NormalFloat', { bg = 'none' })
        end
        set_transparent()
        vim.api.nvim_create_autocmd('ColorScheme', {
          callback = set_transparent,
          desc = 'Keep transparent background on colorscheme change',
        })
      '';
    };
  };
}
