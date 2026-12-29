# ~/.bashrc: executed by bash(1) for non-login shells.
# see /usr/share/doc/bash/examples/startup-files (in the package bash-doc)
# for examples

# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

# don't put duplicate lines or lines starting with space in the history.
# See bash(1) for more options
HISTCONTROL=ignoreboth

# append to the history file, don't overwrite it
shopt -s histappend

# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
HISTSIZE=1000
HISTFILESIZE=2000

# check the window size after each command and, if necessary,
# update the values of LINES and COLUMNS.
shopt -s checkwinsize

# If set, the pattern "**" used in a pathname expansion context will
# match all files and zero or more directories and subdirectories.
#shopt -s globstar

# make less more friendly for non-text input files, see lesspipe(1)
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# set variable identifying the chroot you work in (used in the prompt below)
if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
    debian_chroot=$(cat /etc/debian_chroot)
fi

# set a fancy prompt (non-color, unless we know we "want" color)
case "$TERM" in
    xterm-color|*-256color) color_prompt=yes;;
esac

# uncomment for a colored prompt, if the terminal has the capability; turned
# off by default to not distract the user: the focus in a terminal window
# should be on the output of commands, not on the prompt
#force_color_prompt=yes

if [ -n "$force_color_prompt" ]; then
    if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
	# We have color support; assume it's compliant with Ecma-48
	# (ISO/IEC-6429). (Lack of such support is extremely rare, and such
	# a case would tend to support setf rather than setaf.)
	color_prompt=yes
    else
	color_prompt=
    fi
fi

if [ "$color_prompt" = yes ]; then
    PS1='${debian_chroot:+($debian_chroot)}\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '
else
    PS1='${debian_chroot:+($debian_chroot)}\u@\h:\w\$ '
fi
unset color_prompt force_color_prompt

# If this is an xterm set the title to user@host:dir
case "$TERM" in
xterm*|rxvt*)
    PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1"
    ;;
*)
    ;;
esac

# enable color support of ls and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='ls --color=auto'
    #alias dir='dir --color=auto'
    #alias vdir='vdir --color=auto'

    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
fi

# colored GCC warnings and errors
#export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

# some more ls aliases
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'

# Add an "alert" alias for long running commands.  Use like so:
#   sleep 10; alert
alias alert='notify-send --urgency=low -i "$([ $? = 0 ] && echo terminal || echo error)" "$(history|tail -n1|sed -e '\''s/^\s*[0-9]\+\s*//;s/[;&|]\s*alert$//'\'')"'

# Alias definitions.
# You may want to put all your additions into a separate file like
# ~/.bash_aliases, instead of adding them here directly.
# See /usr/share/doc/bash-doc/examples in the bash-doc package.

if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi

# enable programmable completion features (you don't need to enable
# this, if it's already enabled in /etc/bash.bashrc and /etc/profile
# sources /etc/bash.bashrc).
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi
# ============================================================
# mise - ランタイム・ツールバージョン管理
# ============================================================
eval "$($HOME/.local/bin/mise activate bash)"

# ============================================================
# zoxide - スマートディレクトリジャンプ (z / zi)
# ============================================================
eval "$(zoxide init bash)"

# ============================================================
# fzf - ファジーファインダー (Ctrl+R / Ctrl+T)
# ============================================================
if command -v fzf >/dev/null 2>&1; then
  source <(fzf --bash)
fi

export FZF_DEFAULT_COMMAND='rg --files --hidden --follow --glob "!.git/*"'
export FZF_DEFAULT_OPTS='
  --height=80%
  --layout=reverse
  --border
  --ansi
  --preview "bat --style=numbers --color=always {}"
  --preview-window=right:60%
'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_CTRL_T_OPTS="
  --preview 'bat --style=numbers --color=always {}'
  --bind 'ctrl-/:change-preview-window(down|hidden|)'
"

# ============================================================
# uv - Python パッケージマネージャ補完
# ============================================================
if command -v uv >/dev/null 2>&1; then
  eval "$(uv generate-shell-completion bash)"
fi

# ============================================================
# gcloud - Google Cloud SDK補完
# ============================================================
source "$(mise where gcloud)/completion.bash.inc"

# ============================================================
# mise - コマンド補完
# ============================================================
eval "$(mise completion bash)"

# ============================================================
# Git - main 以外のローカルブランチ整理
# ============================================================
# gbclean [base]
#   base（デフォルト: main）にマージ済みのローカルブランチのみ削除。
#   安全側の `-d` を使うため、未マージブランチは残ります。
gbclean() {
  local base="${1:-main}"
  git switch "$base" || return 1
  git branch --format='%(refname:short)' --merged "$base" \
    | grep -vx "$base" \
    | xargs -r git branch -d
}

# gbclean_force [base]
#   base（デフォルト: main）以外のローカルブランチを強制削除。
#   未マージ作業も消えるため、実行前に必ず内容を確認してください。
gbclean_force() {
  local base="${1:-main}"
  git switch "$base" || return 1
  git branch --format='%(refname:short)' \
    | grep -vx "$base" \
    | xargs -r git branch -D
}

# ============================================================
# Python - 一時 .venv を使った脆弱性確認（pip-audit）
# ============================================================
# pyaudit [mode]
#   mode:
#     auto         : ファイルを自動判定（既定）
#     requirements : requirements.txt を利用
#     uv           : uv.lock を利用（uv sync --frozen）
#
#   処理:
#   1) .venv を作り直し（Python 3.12）
#   2) pip をインストール
#   3) 指定した依存定義でインストール
#   4) pip-audit を実行
#   5) 実行後に .venv を削除
pyaudit_312() {
  local mode="${1:-auto}"

  if [ "$mode" = "auto" ]; then
    if [ -f requirements.txt ]; then
      mode="requirements"
    elif [ -f uv.lock ]; then
      mode="uv"
    else
      echo "依存定義ファイルが見つかりません（requirements.txt / uv.lock）" >&2
      return 1
    fi
  fi

  rm -rf .venv
  uv venv --python 3.12 || {
    rm -rf .venv
    return 1
  }

  uv pip install pip || {
    rm -rf .venv
    return 1
  }

  case "$mode" in
    requirements)
      uv pip install -r requirements.txt || {
        rm -rf .venv
        return 1
      }
      ;;
    uv)
      uv sync --frozen --python 3.12 || {
        rm -rf .venv
        return 1
      }
      ;;
    *)
      echo "mode は auto / requirements / uv のいずれかを指定してください。" >&2
      rm -rf .venv
      return 1
      ;;
  esac

  PIPAPI_PYTHON_LOCATION=.venv/bin/python uvx pip-audit
  local rc=$?
  rm -rf .venv
  return "$rc"
}
