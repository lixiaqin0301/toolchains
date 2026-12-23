#!/bin/bash
set -euo pipefail
export PATH="/home/lixq/toolchains/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin"

if [[ -d "$HOME/.config/nvim" ]]; then
    cd "$HOME/.config/nvim" || exit 1
    git restore .
    git clean -ffdx
    cat /home/lixq/toolchains/data/lazyvim/options.lua >> lua/config/options.lua
    cat /home/lixq/toolchains/data/lazyvim/autocmds.lua >> lua/config/autocmds.lua
    sed -i '/import = "lazyvim.plugins"/r /home/lixq/toolchains/data/lazyvim/lazy.lua' lua/config/lazy.lua
    mkdir -p lua/plugins
    rsync -a /home/lixq/toolchains/data/lazyvim/plugins/ lua/plugins/
    if grep -q 'insteadOf = https://github.com/' "$HOME/.gitconfig" 2> /dev/null; then
        cp /home/lixq/toolchains/data/lazyvim/plugins_treesitter.lua lua/plugins/plugins_treesitter.lua
    fi
fi
if [[ -f "$HOME"/.local/share/nvim/lazy/nvim-treesitter/lua/nvim-treesitter/parsers.lua ]] && sed -n '/git_config = {/,/},/p' "$HOME"/.local/share/nvim/lazy/nvim-treesitter/lua/nvim-treesitter/parsers.lua | grep -q revision; then
    REV=$(sed -n '/git_config = {/,/},/p' "$HOME"/.local/share/nvim/lazy/nvim-treesitter/lua/nvim-treesitter/parsers.lua | awk '$1=="revision"{print $3}' | awk -F "'" '{print $2}')
    [[ -n "$REV" ]]
    if [[ ! -f "$HOME"/.local/share/nvim/site/parser-info/git_config.revision ]] || ! grep -q "$REV" "$HOME"/.local/share/nvim/site/parser-info/git_config.revision; then
        WORK_DIR="$(mktemp -d /tmp/tree-sitter-git-config.XXXXXX)"
        git clone --quiet https://github.com/the-mikedavis/tree-sitter-git-config "$WORK_DIR"
        git -C "$WORK_DIR" checkout --quiet "$REV"
        cd "$WORK_DIR"
        tree-sitter build -o parser.so
        [[ -s "$WORK_DIR"/parser.so ]]
        mkdir -p "$HOME"/.local/share/nvim/site/parser "$HOME"/.local/share/nvim/site/parser-info
        cp "$WORK_DIR"/parser.so "$HOME"/.local/share/nvim/site/parser/git_config.so
        chmod 755 "$HOME"/.local/share/nvim/site/parser/git_config.so
        printf '%s\n' "$REV" > "$HOME"/.local/share/nvim/site/parser-info/git_config.revision
        rm -rf "$WORK_DIR"
    fi
fi
/home/lixq/toolchains/nvim-linux-x86_64/bin/nvim --headless "+Lazy! sync" +qa
if ! grep -q 'insteadOf = https://github.com/' "$HOME/.gitconfig" 2> /dev/null; then
    /home/lixq/toolchains/nvim-linux-x86_64/bin/nvim --headless "+lua local ok, err = pcall(function() local ts = require('nvim-treesitter'); local dir = require('nvim-treesitter.config').get_install_dir('parser-info'); local langs = vim.tbl_filter(function(l) return vim.uv.fs_stat(vim.fs.joinpath(dir, l .. '.revision')) ~= nil end, ts.get_installed('parsers')); if #langs > 0 then ts.update(langs, { summary = true }):wait() end end); if not ok then io.stderr:write('treesitter update failed: ' .. tostring(err) .. '\n'); vim.cmd('cquit 1') end" +qa
else
    /home/lixq/toolchains/data/lazyvim/remote_ts_mirror_fetch.sh
    /home/lixq/toolchains/nvim-linux-x86_64/bin/nvim --headless "+lua local ok, err = pcall(function() vim.cmd('Lazy! load nvim-treesitter'); local ts = require('nvim-treesitter'); local dir = require('nvim-treesitter.config').get_install_dir('parser-info'); local langs = vim.tbl_filter(function(l) return vim.uv.fs_stat(vim.fs.joinpath(dir, l .. '.revision')) ~= nil end, ts.get_installed('parsers')); if #langs > 0 then ts.update(langs, { summary = true }):wait() end end); if not ok then io.stderr:write('treesitter update failed: ' .. tostring(err) .. '\n'); vim.cmd('cquit 1') end" +qa
fi
