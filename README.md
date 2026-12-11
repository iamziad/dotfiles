# dotfiles

`home/` mirrors `$HOME`. `install.sh` symlinks every file in it into place,
one file at a time (no GNU Stow needed).

```sh
./install.sh                          # link everything
./install.sh .config/i3 .xprofile     # only paths starting with these prefixes
./install.sh -n                       # dry run
```

- An existing real file is moved to `~/.dotfiles-backup/<timestamp>/` first.
- Links left dangling by files deleted from the repo are cleaned up.
- To add a config: put the file at the same relative path under `home/`, run `./install.sh`.

## Layout

| Path (under `home/`)       | What                                             |
| -------------------------- | ------------------------------------------------ |
| `.emacs.d/`                | Emacs (`init.el`, `early-init.el`, `lisp/`, `themes/`, `snippets/`) |
| `.config/nvim`, `vim`      | Neovim (0.12+, `vim.pack`) and a small vimrc     |
| `.config/fish`, `tmux`, `git`, `alacritty`, `ghostty` | shell / terminal        |
| `.config/i3/`              | i3 config, `i3blocks.conf`, `blocks/` (status-bar scripts) |
| `.config/{picom,dunst,redshift,xsettingsd,gtk-*}` | X11 desktop pieces        |
| `.local/bin/my-*`          | personal scripts (all referenced from the i3 config) |
| `.xprofile`, `.Xresources` | X session environment                            |

## Needs

`i3`, `i3blocks`, `dunst`, `picom`, `feh`, `maim`, `xclip`, `xkb-switch`, `ddcutil`,
`wpctl` (PipeWire), `fnm`, `fish`, `tmux`, `emacs`, `nvim`.
