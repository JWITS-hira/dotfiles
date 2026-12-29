# 今後やりたいこと

- `.bashrc`をこのリポジトリで管理する
  - リポジトリ直下に`bashrc`を配置し、`$HOME/.bashrc`へシンボリックリンクする
  - `.bin/setup`内で`.bashrc`に直接`echo >>`している処理（brew shellenv, zoxide initなど）を、リポジトリ管理下の`bashrc`を編集する形に変更する
- zshのプラグイン管理をoh-my-zshからantidoteに乗り換えるか検討する
  - 起動が速くなる（静的バンドル方式）が、現状プラグイン数が少なく体感差は小さいかも
  - oh-my-zshの lib（エイリアス・補完等）がなくなるので移行コストはそれなり
  - まずはp10k→Starship移行を先に片付けてから検討する