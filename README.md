サイトをビルドして、チェックする際は以下のコマンドを実行する。

```
./build.sh
```

英語・日本語ページを含む単一のQuartoプロジェクトを全体ビルドしたうえで、`quarto preview` のローカルサーバーでブラウザに開く。
編集すると自動で再ビルド・再読み込みされる。終了は `Ctrl+C`。

## 発表・講演の追加

`data/presentations.yml` の末尾にエントリを1件書き足すだけでよい（書き方はファイル冒頭のコメントを参照）。
Home の英語版（`index.qmd`）・日本語版（`ja/index.qmd`）の両方に、日付の新しい順で自動表示される。
会期の最終日（`date_end`、なければ `date`）が閲覧日以降のものには「Upcoming／予定」のラベルが付く（ページ内のスクリプトで判定するので再ビルドは不要）。
表示の書式は `_templates/presentations-en.ejs` / `_templates/presentations-ja.ejs` で決めている。

## CV（日英 PDF）

`data/` の YAML（`cv.yml`・`education.yml`・`awards.yml`・`fellowships.yml`・`wip.yml`・`teaching.yml`・`experience.yml`、学会発表は `presentations.yml`）から、`cv/cv.typ`（Typst）で `cv/cv-ja.pdf`・`cv/cv-en.pdf` を生成する。

```
bash scripts/build-cv.sh
```

`./build.sh` と GitHub Actions のビルドでは自動で先に実行される。生成した PDF は Git に入れず（`.gitignore`）、`_quarto.yml` の `resources` でサイトの `/cv/` にコピーされる。
`quarto preview` 中に YAML を直しても CV は再生成されないので、そのときは上のコマンドを手で実行する。
国内学会・国際学会の分類は `presentations.yml` の `language: ja` の有無で決めている。

## 正規URLとサイトマップ

各ページに canonical タグが付く（`_quarto.yml` の `canonical-url: true`。トップは `index.qmd`・`ja/index.qmd` でそれぞれ `/`・`/ja/` を指定）。
ビルド後に `scripts/fix-sitemap.ts` がサイトマップの `…/index.html` を末尾スラッシュの URL に書き換え、canonical タグとそろえる。
サイト内のリンクも `index.html` 付きにせず、`/`・`/ja/`・`/notes/`・`/blog/` を使う。

## Notes（勉強会資料・解説）の追加

`notes/index.qmd` に箇条書きで直接書き足す。資料が増えてきたら、勉強会ごとに `##` の節に分ける。
PDF は `assets/notes/` に置き、`notes/index.qmd` から `/assets/notes/…` でリンクする（リンクした PDF はビルド時に自動でコピーされる）。
差し替えるときは同じファイル名で上書きすると URL が変わらない。過去の版は Git の履歴に残る。

## ブログ記事の追加

```
./new-post.sh "タイトル"
```

`posts/<日付>/index.qmd` を生成し、title・author・date・lang を埋める（同じ日付のフォルダがあれば `-2`, `-3`… を付ける）。2つ目の引数でフォルダ名を指定することもできる。
