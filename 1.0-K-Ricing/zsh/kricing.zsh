# K-Ricing shell extras: sourced at the end of ~/.zshrc by install.sh
export PATH="$HOME/.local/bin:$PATH"

# The two-line prompt from the screenshots:  ~  /  $
setopt prompt_subst
PROMPT=$'%B%~%b\n%(?..%F{9}%?%f )$ '
RPROMPT=''

alias ff='fastfetch'
alias cmatrix='cmatrix -C white'
alias music-dance='momoi-dance'

# yazi: "y" opens it and leaves you in the folder you quit in
y() {
    local tmp cwd
    tmp=$(mktemp -t yazi-cwd.XXXXXX)
    yazi "$@" --cwd-file="$tmp"
    cwd=$(command cat -- "$tmp")
    [[ -n $cwd && $cwd != "$PWD" ]] && builtin cd -- "$cwd"
    command rm -f -- "$tmp"
}
