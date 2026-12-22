---
title: "My Terminal"
sub_title: "dotfiles + presenterm"
theme:
  name: terminal-dark
---

いつもの環境を、どのPCでも
==========================

- WezTerm：ターミナル
- tmux：作業画面の管理
- Neovim：編集
- Atuin：履歴検索

<!-- pause -->

**このスライドも、Markdownだけで作っています。**

<!-- end_slide -->

起動はコマンドひとつ
====================

```bash
presenterm docs/example.md
```

- 矢印キー：次へ／前へ
- `q`：終了
- ファイルを保存：表示を自動更新

<!-- speaker_note: 最初のスライドでは段階表示も試してみましょう。 -->

<!-- end_slide -->

コードと説明を並べる
====================

<!-- column_layout: [1, 1] -->
<!-- column: 0 -->

### コマンド

```bash
# リポジトリへ移動
cd ~/ghq/github.com/namtoki/dotfiles

# パッケージを復元
devbox global install
```

<!-- column: 1 -->

### ポイント

- 設定はGitで管理
- ツールはDevboxで管理
- ロックファイルでバージョンを記録

<!-- reset_layout -->

<!-- end_slide -->

お気に入りの見た目
==================

| 項目 | 設定 |
| --- | --- |
| 配色 | Kanagawa Wave |
| フォント | FiraCode Nerd Font |
| 不透明度 | 0.9 |
| tmuxのプレフィックス | Ctrl + Space |

<!-- pause -->

見た目だけでなく、**操作感も再現する**。

<!-- end_slide -->

画像を表示する
==============

![image:width:80%](wave-preview.png)

画像のパスは、このMarkdownファイルからの相対パスです。

```markdown
![image:width:80%](wave-preview.png)
```

<!-- speaker_note: 画像は既存の配色プレビューをPNG化したものです。WindowsのWezTermとWSLで表示されない場合は --image-protocol iterm2 を指定します。 -->

<!-- end_slide -->

次は自分の発表に
================

1. このファイルをコピーする
2. 見出し・文章・コードを書き換える
3. `<!-- end_slide -->` でスライドを追加する

### HTMLとして配布

書き出す場合は、冒頭のテーマを `terminal-dark` から `dark` に変更します。

```bash
presenterm --export-html docs/example.md
```

出力先：`docs/example.html`
