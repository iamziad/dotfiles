set -g fish_greeting ""

# environment
set -gx EDITOR emacsclient
set -gx TERMINAL alacritty
set -gx JAVA_HOME /usr/lib/jvm/default-jdk

# PATH
fish_add_path -g ~/.local/bin ~/.opencode/bin ~/.local/share/fnm $JAVA_HOME/bin node_modules/.bin

#  node (fnm)
type -q fnm; and fnm env --use-on-cd --shell fish | source

# aliases
alias ls 'ls --color=auto'
alias grep 'grep --color'
alias rm 'rm -i'
alias mvn 'mvn -gs ~/.config/maven/settings.xml'

# abbreviations
abbr -a dots 'bash ~/.dotfiles/install.sh'
abbr -a c 'xclip -selection clipboard'

abbr -a gs 'git status'
abbr -a gss 'git status --short'
abbr -a ga 'git add'
abbr -a gc 'git commit'
abbr -a gl 'git log'
abbr -a gd 'git diff'

abbr -a tl 'tmux list-sessions'
abbr -a ta 'tmux attach-session -t'
abbr -a tn 'tmux new-session -s'
abbr -a tk 'tmux kill-session -t'

abbr -a ecf 'emacsclient -c'
abbr -a ect 'emacsclient -t'
abbr -a et 'emacs -nw'
abbr -a ed 'ect .'

abbr -a emacs-kill "emacsclient -e '(kill-emacs)'"
abbr -a emacs-start 'emacs --daemon'
abbr -a emacs-reload "emacsclient -e '(kill-emacs)' 2>/dev/null; sleep 0.3; emacs --daemon"

# opencode
fish_add_path /home/ziad/.opencode/bin
