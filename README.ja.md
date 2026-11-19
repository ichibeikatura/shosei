# shosei

[English](README.md)

日本語の資料から本を書くための作業台です。AI エージェントと一緒に使います。

`shosei init` が本のフォルダを作ります。資料とノートの置き場が決まっていて、エージェントに作法を伝える `CLAUDE.md` が入っています。資料はユーザーとエージェントがその置き場に入れ、`shosei find` が全部をまとめて引きます。本を書くのはユーザーで、エージェントは探す・引用する・確かめる係です。

日本語の資料（国立国会図書館デジタルコレクションの本、OCR のテキスト、Web の記事）を扱う人のための道具です。日本語が母語でない人も使えるよう、フォルダ・ファイル・コマンドの名前は英語にしてあります。他言語の資料は範囲に入れていません。

## インストール

Python 3.11 以上。標準ライブラリだけで動きます。

```sh
git clone <このリポジトリ>
ln -s "$PWD/shosei/shosei" ~/.local/bin/shosei   # PATH の通った場所ならどこでも
```

## 使い方

```sh
shosei init mybook --lang ja --title "仮題" --subject "山本滝之助" "千年村"
cd mybook
```

`--lang ja` でひな型と文言が日本語になります（既定は英語）。

```
mybook/
  CLAUDE.md        エージェントの作法（事実は書かない）
  shosei.toml      仮題、主題、原稿の種類、言語
  manuscript.md    原稿（ユーザーが書く）
  library/
    full/          ユーザーが集めた丸ごとの本。<key>.txt、書き換えない
    survey/        エージェントが広く浅く集めたもの
    clippings.txt  ユーザーが貼る短い抜き書き
  notes/
    SOURCES.md     資料台帳
    TIMELINE.md    年譜（1行1件・出典つき）
    MITATE.md      見立て
    VERIFIED.md    原稿の記述を確かめた記録
    QUESTIONS.md   保留・わからないこと
    lookups/       頼まれたときだけ作る調べもの
```

このフォルダを AI エージェントで開き（たとえば Claude Code を Emacs の [zellij-send](https://github.com/ichibeikatura/zellij-send.el) から）、やりとりしながら進めます。本を渡して入れてもらう、質問する、見立てを言う、原稿に `@` 印を置いて埋めてもらう、の往復です。

```sh
shosei list                    # 資料と key の一覧
shosei find 語句 語句2          # 全資料から、語が近くに揃う箇所
shosei find -z 語句            # あいまい検索（OCR の崩れ・旧仮名）
shosei find @genko:270         # 原文の行（引用はここから取る）
shosei find @1909-798787:f154  # 部分で取った本のコマ 154 から
```

検索は旧字と新字、カタカナとひらがな、改行の違いを無視します。当たりごとに、その資料を丸ごと持っているか、部分か、抜粋だけかが出ます。「当たらない」の意味が範囲で変わるからです。

## Emacs から（おまけ）

`shosei.el` の `M-x shosei-init` は、フォルダ・言語・仮題・主題を順に聞いて `shosei init` を走らせ、できたフォルダを dired で開きます。主題は1つずつ入れ、空のまま RET で終わります。本体の `shosei` が PATH にあることが前提です。

```elisp
(use-package shosei
  :ensure (shosei :url "https://github.com/ichibeikatura/shosei")
  :commands (shosei-init)
  :custom (shosei-default-directory "~/Documents/"))  ; フォルダを聞くときの起点
```

## 見立て（MITATE）

名前は英語にしましたが、`MITATE` だけは日本語のまま用語として残しています。見立ては、書き手が資料を読んだうえで会話の中で示した見方で、本の主張の候補です。エージェントは考える前に `notes/MITATE.md` を読み、消さずに、資料がどう言っているかを各行の下に書き添えます。どうするかは書き手が決めます。

## 範囲

shosei は原稿までです。出版（EPUB・表紙）は別の道具でやります。収集はエージェントのスキルと `triple_ocr.py` の OCR がやり（課金があるので、エージェントはユーザーの OK を得てから回します）、shosei はその出力に置き場とひとつの検索を用意するだけです。

設計の記録と、この道具ができた経緯は `docs/report.md` にあります。
