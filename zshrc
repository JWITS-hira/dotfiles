eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"

export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""

# このファイル（~/.zshrc のリンク先）の場所。リンク先を移動しても追従する。
DOTFILES_DIR="${${(%):-%N}:A:h}"

# gcloud プラグインは CLOUDSDK_HOME を自力で探すが brew(linux) の配置を知らないので先に教える。
# brew 版は補完ファイルを site-functions に貼るものの `#compdef` タグが無く compinit が
# 登録してくれないため、プラグイン経由で completion.zsh.inc を読ませる必要がある。
if [[ -z "$CLOUDSDK_HOME" && -d "$HOMEBREW_PREFIX/share/google-cloud-sdk" ]]; then
  export CLOUDSDK_HOME="$HOMEBREW_PREFIX/share/google-cloud-sdk"
fi

plugins=(
  git
  gcloud
  command-not-found
  extract
  colored-man-pages
  zsh-autosuggestions
  zsh-syntax-highlighting
)

source "$ZSH/oh-my-zsh.sh"

# 貼り付け直後は予測を消し、次の 1 文字を打つまで出さない。
# 貼り付け前に出ていた予測が残ったまま → で確定され、貼った文字の後ろに足されるのを防ぐ。
ZSH_AUTOSUGGEST_CLEAR_WIDGETS+=(bracketed-paste)

eval "$(zoxide init zsh)"
eval "$(fzf --zsh)"
eval "$(mise activate zsh)"
# starship の設定はリポジトリ内のファイルを直接読む（~/.config/starship.toml のリンクは使わない）。
# 元の設定に戻すときは starship.toml に切り替える。外から STARSHIP_CONFIG を渡せば、それを優先する。
export STARSHIP_CONFIG="${STARSHIP_CONFIG:-$DOTFILES_DIR/starship.rich.toml}"
eval "$(starship init zsh)"

# 端末の幅に応じて starship のプロファイルを切り替える（設定に [profiles] があるときだけ）。
# COLUMNS は precmd 時点の値を見るので、リサイズ後の次のプロンプトから反映される。
if grep -qs '^\[profiles\]' "$STARSHIP_CONFIG"; then
  _starship_pick_profile() {
    if (( COLUMNS < 80 )); then
      _STARSHIP_PROFILE_ARG=--profile=narrow
    elif (( COLUMNS < 110 )); then
      _STARSHIP_PROFILE_ARG=--profile=mid
    else
      _STARSHIP_PROFILE_ARG=
    fi
  }
  autoload -Uz add-zsh-hook
  add-zsh-hook precmd _starship_pick_profile
  PROMPT=${PROMPT/ prompt --terminal-width/ prompt \$_STARSHIP_PROFILE_ARG --terminal-width}
fi

# 基本コマンドを新しい実装に置き換える（オリジナルは command ls のように呼ぶ）
alias ls='eza'
alias ll='eza -l'   # 詳細表示
alias la='eza -la'  # 隠しファイルも含めた詳細表示
alias cat='bat'

# 打つのが長いコマンドの短縮
alias tf='terraform'
alias tfi='terraform init'
alias tfp='terraform plan'
alias tfa='terraform apply'
alias tfv='terraform validate'
alias tff='terraform fmt -recursive'

# gcloud のうち打つのが長いサブコマンドだけ。oh-my-zsh の git プラグインが gc* を
# ほぼ占有しているので gc 系は使わず g+語 で命名する。
alias gadc='gcloud auth application-default login'
alias gwho='gcloud auth list'
alias gconf='gcloud config list'
alias gconfs='gcloud config configurations list'
alias gconfa='gcloud config configurations activate'
alias gproj='gcloud config set project'

export PATH="$HOME/bin:$PATH"
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
export DOCKER_HOST="unix://${XDG_RUNTIME_DIR%/}/docker.sock"

# Git などが使う less で代替画面に切り替えず、短い出力はそのまま表示する。
export LESS='-FRX'

# シェル関数は zsh/functions/ に 1 関数 1 ファイルで置き、autoload で遅延読み込みする。
fpath=("$DOTFILES_DIR/zsh/functions" $fpath)
# gsw は oh-my-zsh の git プラグインが alias を定義しているので、関数で上書きする前に外す。
(( $+aliases[gsw] )) && unalias gsw
autoload -Uz help gbclean eofcheck gauth gconff gsw

# run-help (Alt-h) は既定で man のエイリアス。zsh 版に差し替えると
# `git commit` のようにサブコマンド単位で man を引けるようになる。
(( $+aliases[run-help] )) && unalias run-help
autoload -Uz run-help run-help-git run-help-ip run-help-openssl run-help-sudo

# help の引数を zsh/functions/ のファイル名と zshrc のエイリアス名で補完する
(( $+functions[compdef] )) && {
  _help_dotfiles() {
    local -a names
    local line
    names=("$DOTFILES_DIR"/zsh/functions/*(N.:t))
    for line in ${(f)"$(<"$DOTFILES_DIR/zshrc")"}; do
      [[ "$line" == 'alias '* ]] && names+=("${${line#alias }%%=*}")
    done
    _values 'function or alias' $names
  }
  compdef _help_dotfiles help
  compdef _git gsw=git-switch
}

# VS Code のシェル統合（コマンド横の ● とそのメニュー）。ターミナルを開いたときは VS Code が
# 自動で読み込むが、`exec zsh` で入れ直すと外れるので、その場合だけここで読み込み直す。
# 自動注入のときは VSCODE_SHELL_INTEGRATION が立っているので何もしない（二重読み込み防止）。
# VSCODE_INJECTION を外すのは、統合スクリプトにこの zshrc を再読み込みさせないため。
if [[ "$TERM_PROGRAM" == vscode && -z "$VSCODE_SHELL_INTEGRATION" ]] && (( $+commands[code] )); then
  unset VSCODE_INJECTION
  . "$(code --locate-shell-integration-path zsh)"
fi
