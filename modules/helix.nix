{ pkgs, inputs, ... }:
let
  # Grove file tree plugin with local changes (folder colours, hidden/ignored
  # file toggle, faster redraws, async git status). Regenerate the patch with
  # `git diff` in a grove.hx checkout.
  grove = pkgs.applyPatches {
    name = "grove-hx";
    src = inputs.grove-hx;
    patches = [ ./patches/grove.patch ];
  };
in
{
  # Steel cogs, loaded by ~/.config/helix/init.scm via (require "grove/grove.scm")
  home.file.".local/share/steel/cogs/grove".source = grove;
  home.file.".local/share/steel/cogs/devicons".source = inputs.devicons-hx;

  # Steel plugin config: init.scm runs at startup, helix.scm exports :commands
  xdg.configFile."helix/init.scm".source = ./helix/init.scm;
  xdg.configFile."helix/helix.scm".source = ./helix/helix.scm;

  programs.helix = {
    enable = true;
    # Steel plugin-enabled fork (mattwparas:steel-event-system)
    # Built from source (not in the binary cache), so only build the
    # tree-sitter grammars listed here instead of all ~300. Names are the
    # [[grammar]] names in helix's languages.toml; add one to get highlighting.
    package = inputs.helix-steel.packages.${pkgs.stdenv.hostPlatform.system}.default.override {
      includeGrammarIf = grammar: builtins.elem grammar.name [
        # web
        "html" "css" "scss" "javascript" "typescript" "tsx" "vue" "svelte"
        # systems / backend
        "go" "gomod" "gotmpl" "rust" "zig" "c" "cpp" "dart" "python" "sql"
        # config / data / docs
        "nix" "json" "toml" "yaml" "markdown" "markdown_inline" "dockerfile" "make"
        # shell / git / misc
        "bash" "lua" "scheme" "regex" "comment" "diff" "git-rebase" "git-config"
      ];
    };
    settings = {
      theme = "dark_plus";
      editor = {
        true-color = true;
        line-number = "relative";
        mouse = true;
        lsp.display-messages = true;
        # tab-width = 2;
        # indent-unit = "  ";
      };
      editor.cursor-shape = {
        insert = "bar";
        normal = "block";
        select = "underline";
      };
    };
    languages = {
      language-server = {
        "typescript-language-server".config.plugins = [
          {
            name = "@vue/typescript-plugin";
            location = "/Users/marufs/.npm-global/lib/node_modules/@vue/language-server";
            languages = [ "vue" ];
          }
        ];
        volar = {
          command = "vue-language-server";
          args = [ "--stdio" ];
          config = {
            vue.hybridMode = false;
            typescript.tsdk = "/Users/marufs/.npm-global/lib/node_modules/typescript/lib";
          };
        };
      };
      language = [
        {
          name = "vue";
          scope = "source.vue";
          injection-regex = "vue";
          file-types = [ "vue" ];
          roots = [ "package.json" ".git" ];
          auto-format = true;
          language-servers = [ "volar" ];
          formatter = {
            command = "prettier";
            args = [ "--parser" "vue" ];
          };
        }

        {
          name = "go";
          auto-format = false;
        }
        {
          name = "rust";
          auto-format = false;
        }
        {
          name = "zig";
          auto-format = true;
        }
      ];
    };
  };
}
