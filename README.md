# Flax編み物（Androidアプリ）

Tin Can Knits の Flax セーター（worsted、サイズL）を一目ずつタップしながら編める、
オフライン対応の Android アプリです。

## 中身

- **編んでる棚**: 練習編（作り目20目 → 表編み10段 → 裏編み10段 → ゲージ確認）と
  Flax セーター本体（作り目90目 → ヨーク284目 → 胴188目 → 袖68目から42目へ減らし目）
- **編みたい棚**: Birdseye Crew（Flaxの次）、King Salmon / Halibut
- 一目ずつタップで進むガイド、「次は○目 表編み」の大きな表示、
  増し目・減し目・ガーターの位置表示
- 進捗％、累計タイマー、準備チェック、メモは端末内（localStorage）に保存。
  練習編とFlaxは別々に再開位置を保持
- **自分の編み図を登録**（v1.1）: 本棚の「＋ 編み図を登録」から、名前と
  「編み方・目数・繰り返し段数」のまとまりを順に登録できる。
  「表編み 40目 30段」のような1行1まとまりの貼り付け読み込みにも対応。
  登録した編み図は編んでる棚に並び、Flaxと同じ一目ずつタップで進める。
  編集・削除も可能で、進み具合は編み図ごとに別々に保存される
- 用語カード（作り目・増し目・ゲージなど）
- 通信なしで全部動きます。編んでいる間は画面が消えません

段数は目安の簡略化モデルです。胴や袖の長さは試着しながら調整してください。

## 構成

- `app/src/main/assets/index.html` … アプリ本体（HTML/CSS/JS 1ファイル、外部素材なし）
- `app/src/main/java/com/yoshino78/flaxknitting/MainActivity.java` … WebViewラッパー
- `build-apk.sh` … GradleなしでSDKツールだけでAPKをビルドするスクリプト
- `.github/workflows/build.yml` … push のたびにAPKをビルドして成果物に保存

## ビルド

GitHub Actions が自動でビルドします。リポジトリの **Actions** タブ →
 最新の実行 → **Artifacts** の `FlaxKnitting-apk` をダウンロードしてください。

手元でビルドする場合（JDK 17 と Android SDK が必要）:

```sh
export JAVA_HOME=/path/to/jdk-17
export ANDROID_HOME=/path/to/android-sdk
bash build-apk.sh dist/FlaxKnitting.apk
```

## スマホへの入れ方

1. APKファイルをスマホにダウンロードする
2. ファイルを開くと「提供元不明のアプリ」の許可を求められるので、
   使ったブラウザ／ファイルアプリにインストールを許可する
3. インストールして、ホーム画面の「Flax編み物」アイコンから開く
