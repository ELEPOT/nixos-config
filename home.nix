{
  config,
  pkgs,
  pkgs-master,
  pkgs-cuda,
  inputs,
  functions,
  ...
}: {
  imports =
    [
      inputs.nixvim.homeModules.nixvim
    ]
    ++ functions.ifExists ./../device-specific/home.nix;

  home.username = "elepot";
  home.homeDirectory = "/home/elepot";

  home.stateVersion = "25.11";

  home.file = {
    "./scripts" = {
      source = "${inputs.assets}/scripts";
      recursive = true;
    };

    "./.local/share/backgrounds/bg.jpg" = {
      source = "${inputs.assets}/bg.jpg";
    };

    "./.var/app/org.godotengine.Godot/config/godot/text_editor_themes" = {
      source = "${inputs.assets}/godot-themes";
      recursive = true;
    };

    "./.config/libreoffice/4/user/config" = {
      source = "${inputs.assets}/libreoffice/palettes";
      recursive = true;
    };
  };

  home.sessionVariables = {
  };

  xdg.desktopEntries = {
    codeblocks = {
      name = "Code::Blocks IDE";
      exec = "nix-shell -p gcc --command codeblocks %F";
      icon = "codeblocks";
      mimeType = [
        "application/x-codeblocks"
        "application/x-codeblocks-workspace"
      ];
    };

    "org.gnome.Nautilus" = {
      name = "n 檔案";
      exec = "nautilus --new-window %U";
      icon = "org.gnome.Nautilus";
      mimeType = ["inode/directory" "application/x-7z-compressed" "application/x-7z-compressed-tar" "application/x-bzip" "application/x-bzip-compressed-tar" "application/x-compress" "application/x-compressed-tar" "application/x-cpio" "application/x-gzip" "application/x-lha" "application/x-lzip" "application/x-lzip-compressed-tar" "application/x-lzma" "application/x-lzma-compressed-tar" "application/x-tar" "application/x-tarz" "application/x-xar" "application/x-xz" "application/x-xz-compressed-tar" "application/zip" "application/gzip" "application/bzip2" "application/x-bzip2-compressed-tar" "application/vnd.rar" "application/zstd" "application/x-zstd-compressed-tar"];
      actions = {
        "new-window" = {
          name = "New Window";
          exec = "nautilus --new-window";
        };
      };
    };
  };

  dconf = {
    enable = true;
    settings = {
      "org/gnome/shell" = {
        enabled-extensions = [
          "advanced-alt-tab@G-dH.github.com"
          "kimpanel@kde.org"
          "paperwm@paperwm.github.com"
          "workspaces-by-open-apps@favo02.github.com"
        ];
        disabled-extensions = [];
      };

      "org/gnome/desktop/interface" = {
        color-scheme = "prefer-dark";
        accent-color = "orange";
        enable-hot-corners = false;
      };

      "org/gnome/desktop/background" = {
        picture-uri = "file:///home/elepot/.local/share/backgrounds/bg.jpg";
        picture-uri-dark = "file:///home/elepot/.local/share/backgrounds/bg.jpg";
      };

      "org/gnome/desktop/wm/keybindings" = {
        switch-input-source = [];
        switch-input-source-backward = [];
        activate-window-menu = [];
      };

      "org/gnome/shell/extensions/paperwm/keybindings" = {
        close-window = ["<Super>x"];
        switch-left = ["<Super>h"];
        switch-right = ["<Super>l"];
        switch-up = ["<Super>k"];
        switch-down = ["<Super>j"];
        move-left = ["<Control><Super>h"];
        move-right = ["<Control><Super>l"];
        move-up = ["<Control><Super>k"];
        move-down = ["<Control><Super>j"];
        live-alt-tab = [];
        slurp-in = ["<Super>semicolon"];
        barf-out = ["<Shift><Super>quotedbl"];
        barf-out-active = ["<Super>quotedbl"];
        switch-up-workspace = ["<Super>i"];
        switch-down-workspace = ["<Super>u"];
        move-up-workspace = ["<Control><Super>i"];
        move-down-workspace = ["<Control><Super>u"];
        switch-monitor-right = ["<Super>o"];
        switch-monitor-left = ["<Super>y"];
        move-monitor-right = ["<Control><Super>o"];
        move-monitor-left = ["<Control><Super>y"];
      };

      "org/gnome/shell/extensions/paperwm" = {
        animation-time = 0.0;
        disable-topbar-styling = true;
        show-focus-mode-icon = false;
        show-open-position-icon = false;
        minimap-scale = 0.0;
        minimap-shade-opacity = 0;
        vertical-margin = 10;
        vertical-margin-bottom = 10;
        horizontal-margin = 10;
      };

      "org/gnome/shell/extensions/advanced-alt-tab-window-switcher" = {
        switcher-popup-show-if-no-win = true;
        app-switcher-popup-fav-apps = false;
        app-switcher-popup-include-show-apps-icon = false;
      };
    };
  };

  programs.obs-studio = {
    enable = true;
    package = pkgs-cuda.obs-studio;
    plugins = with pkgs.obs-studio-plugins; [
      advanced-scene-switcher
      obs-text-pthread
      obs-aitum-multistream
    ];
  };

  programs.alacritty = {
    enable = true;
    settings = {
      general = {
        import = ["${inputs.alacritty-catppuccin}/catppuccin-mocha.toml"];
      };
      font.normal = {
        family = "JetBrainsMonoNLNerdFontMono";
        style = "Regular";
      };
      window = {
        decorations = "None";
        opacity = 1;
      };
    };
  };

  programs.nixvim = {
    enable = true;

    opts = {
      relativenumber = true;
      expandtab = true;
      tabstop = 4;
      softtabstop = 4;
      shiftwidth = 4;
      clipboard = "unnamedplus";
      smartindent = true;
    };

    colorscheme = "catppuccin";

    autoCmd = [
      {
        command = "set tabstop=2 softtabstop=2 shiftwidth=2";
        event = ["BufEnter"];
        pattern = ["*.nix"];
      }
    ];

    keymaps = [
      {
        action = '':TermExec cmd="g++ -o a.out % && ./a.out" go_back=0<CR>'';
        key = "<leader>cc";
      }
      {
        action = '':TermExec cmd="g++ -o a.out % && ./a.out < test.in"<CR>'';
        key = "<leader>cd";
      }
      {
        action = '':vnew test.in<CR>'';
        key = "<leader>t";
      }
      {
        action = ''<C-\><C-N>'';
        key = "<Esc>";
        mode = ["t"];
      }
    ];

    plugins = {
      lsp = {
        enable = true;
        inlayHints = true;
        servers = {
          clangd = {
            enable = true;
          };
          nixd = {
            enable = true;
          };
          pyright = {
            enable = true;
          };
        };
      };

      cmp = {
        enable = true;
        autoEnableSources = true;
        settings = {
          sources = [
            {name = "nvim_lsp";}
            {name = "path";}
            {name = "buffer";}
          ];

          mapping = {
            "<Tab>" = "cmp.mapping(cmp.mapping.select_next_item(), {'i', 's'})";
            "<C-j>" = "cmp.mapping.select_next_item()";
            "<C-k>" = "cmp.mapping.select_prev_item()";
          };
        };
      };

      conform-nvim = {
        enable = true;
        settings = {
          formatters_by_ft = {
            python = [
              "black"
            ];
          };
          format_on_save = {
            lsp_format = "fallback";
            timeout_ms = 500;
          };
        };
      };

      toggleterm = {
        enable = true;
        settings = {
          shade_terminals = false;
          open_mapping = "[[<C-\\>]]";
          winbar = {
            enable = true;
          };
          auto_scroll = false;
        };
      };

      mini-statusline = {
        enable = true;
      };

      telescope = {
        enable = true;
        keymaps = {
          "<leader>ff" = {
            action = "find_files";
          };
          "<leader>fg" = {
            action = "live_grep";
          };
        };
      };
    };

    withRuby = true;
    withPython3 = true;
  };

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "ELEPOT";
        email = "elepotmail0@gmail.com";
      };
    };
  };

  programs.mpv = {
    enable = true;

    package = (
      pkgs.mpv.override {
        mpv-unwrapped = pkgs.mpv-unwrapped.override {
          ffmpeg = pkgs.ffmpeg-full;
        };
      }
    );
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.bash = {
    enable = true;
  };

  programs.chromium.enable = true;

  programs.firefox = {
    enable = true;
    configPath = "${config.xdg.configHome}/mozilla/firefox";
  };

  programs.home-manager.enable = true;
}
