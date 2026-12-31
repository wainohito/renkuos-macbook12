# RenkuOS for MacBook 12"

12 インチ MacBook（2015〜2017）向けの、64 ビット版 [RenkuOS](https://github.com/RenkuOS/Source) の ISO です。USB メモリからそのまま使えます。日本語入力（shunti IME）と Firefox が最初から入っています。

通常の RenkuOS では使えない、12 インチ MacBook の画面の解像度、キーボード、トラックパッド、スピーカー、Wi-Fi、Bluetooth、内蔵 SSD に対応するドライバを加えてあります。個人が作っている非公式の版で、RenkuOS プロジェクトの配布物ではありません。

## 対応している機種

| 機種 | 状態 |
|---|---|
| MacBook8,1（2015） | 実機で確認 |
| MacBook9,1（2016） | **未確認**（持っていません） |
| MacBook10,1（2017） | 実機で確認（内蔵 SSD は未確認） |

| 機能 | 2015 | 2017 |
|---|---|---|
| 画面（拡大表示）、明るさ | ○ | ○ |
| キーボード、トラックパッド、ファンクションキー | ○ | ○ |
| スピーカー、イヤホン（抜き差しでの切り替え） | ○ | ○ |
| Wi-Fi（WPA2、2.4 GHz） | ○ | ○ |
| Bluetooth LE マウス | ○ | ○ |
| ふたを閉じると画面が消え、開くと戻る | ○ | 未確認 |
| 内蔵 SSD の読み書き | ○ | 未確認 |

使えない、または確かめていないもの:
- **WPA3 の Wi-Fi にはつながりません。** WPA2 を使ってください。5 GHz は一覧には出ますが、接続は確かめていません。
- 従来型（LE でない）Bluetooth 機器、内蔵カメラ、スリープは確かめていません。

## ダウンロードと書き込み
[Releases](https://github.com/wainohito/renkuos-macbook12/releases) から `renkuos-macbook12-20270101.zip`（約 690 MB）をダウンロードします。展開すると約 4.2 GB の ISO になります。8 GB 以上の USB メモリに書き込んでください。**USB メモリの中身は消えます。**

Linux の場合（`/dev/sdX` は USB メモリに置き換えてください。間違えると、別のディスクの中身が消えます）:

    unzip renkuos-macbook12-20270101.zip
    sha256sum -c renkuos-macbook12-20270101.iso.sha256
    sudo dd if=renkuos-macbook12-20270101.iso of=/dev/sdX bs=4M conv=fsync

## すでに使っている人の更新
20261231 版を使っている人は、内蔵 SSD でも USB メモリでも、設定やファイルを残したまま更新できます。
1. 大切なデータのバックアップを取ります。
2. [Releases](https://github.com/wainohito/renkuos-macbook12/releases) から `renkuos-macbook12-update-20270101.zip` を RenkuOS の中でダウンロードし、すべて展開します。
3. `install` をダブルクリックし、終わったら再起動します。

更新では Firefox は入りません。使う場合は HaikuDepot から入れてください。

## 起動
1. USB メモリを MacBook に挿します（USB-C の変換アダプタが必要なことがあります）。
2. option キーを押しながら電源を入れ、「EFI Boot」を選びます。
3. 最初の画面で「日本語」を選び、「試してみる」を押します。

設定やファイルは USB メモリに保存されるので、そのまま持ち歩いて使えます。

## 日本語入力
[shunti IME](https://github.com/wainohito/shunti-ime-renkuos)（テスト版）が入っています。Alt+Space で切り替え、緑色の「あ」が出ているときに日本語を入力できます。

カーソル位置での変換は、標準の入力欄と WebPositive で使えます。Firefox と、あとから入れた R Chromium でも使えることを確かめました。Falkon などの Qt アプリでは、アプリを入れたあとに、デスクトップの `Qt-Japanese-Input` フォルダの `install` をダブルクリックしてください。

## 内蔵 SSD
**はじめは、内蔵 SSD は読み込みだけができます。** 大切なデータを誤って壊さないためです。

書き込みは、2015 年モデルの 1 台（コントローラー 106b:2001）で、読み書きの照合と、実際の使用まで確かめました。2017 年モデル（106b:2003）では確かめていません。それでも書き込む場合は、**必ず先にバックアップを取ってから**、`/boot/home/config/settings/kernel/drivers/nvme_disk` の最後の行の先頭の `#` を消して保存し、再起動してください。

付属のインストーラーで内蔵 SSD に入れる手順は、まだ確かめていません。確かめたのは、2015 年モデルの空いた区画に手作業でコピーし、Linux の GRUB から起動する方法です。macOS やほかの OS が入っている場合は、特に注意してください。

## 注意
- **`pkgman update` や HaikuDepot での「システムの更新」はしないでください。** MacBook 用の修正が、通常の RenkuOS で上書きされて消えることがあります。アプリを追加するのは問題ありません。
- SSH サーバーは止めてあります。
- 無保証です。大切なデータの入ったパソコンでは、先にバックアップを取ってください。

## 変更点
RenkuOS main（[`76ed459aa5`](https://github.com/RenkuOS/Source/commit/76ed459aa5)）からの変更は、すべて [`patches/renkuos-macbook12.diff`](patches/renkuos-macbook12.diff) に入っています。もとになったコミットと作者の一覧は [`patches/COMMITS.txt`](patches/COMMITS.txt) です。

- **画面**（intel_extreme）: ファームウェアが設定したパネルのタイミングのまま拡大表示する
- **キーボードとトラックパッド**（apple_spi、pch_spi）: Drake3d さんの RenkuOS の PR [#2513](https://github.com/RenkuOS/Source/pull/2513) をもとに、2015 年モデルにも対応
- **音**（hda）: 2015 年と 2017 年のスピーカーアンプに対応。イヤホンとの切り替え
- **Wi-Fi**（broadcomfmac）: BCM4350 用のドライバを移植
- **Bluetooth**（h4bcm、bluetooth_server、設定画面）: MacBook の BCM4350C0 に対応。UART のドライバと LE（PR [#2005](https://github.com/RenkuOS/Source/pull/2005)）は DruSatori さんのもので、設定画面は作り直し
- **内蔵 SSD**（nvme_disk、ブートローダー）: Apple のコントローラーと 4096 バイトブロックのディスクに対応。電源を切る前にコントローラーへ知らせる
- **WebPositive**: ページの中の入力欄でもカーソル位置で変換できる
- **HaikuDepot**: 最初の更新に失敗したリポジトリだけ、次の起動でやり直す

## ビルド
Linux（amd64）で、空のディレクトリにこのリポジトリを置いて `renkuos-macbook12/build.sh` を実行します。このスクリプトは公開用にまとめたもので、最初から最後まで通して動かすテストはまだしていません（パッチが当たること、できるソースが ISO のものと同じことは確かめました）。

## ライセンス
- RenkuOS は MIT です（Haiku 由来の部分や、ほかから移植した部分は、それぞれのライセンス）。
- Wi-Fi ドライバは [narqo/freebsd-brcmfmac](https://github.com/narqo/freebsd-brcmfmac)（ISC）の移植です。
- Wi-Fi のファームウェアは linux-firmware のもので、変更していません（[licenses/broadcom-firmware.txt](licenses/broadcom-firmware.txt)）。
- shunti IME のライセンスは、[配布元](https://github.com/wainohito/shunti-ime-renkuos)を見てください。
- `Qt-Japanese-Input` の qt6_base は LGPL v3 / GPL v3、qthaikuplugins は LGPL v2.1 / v3 で、変更点のパッチはそれぞれのパッケージに入っています。ソースは [HaikuPorts](https://github.com/haikuports/haikuports) と [wainohito/mozc](https://github.com/wainohito/mozc/tree/renkuos/src/haiku) にあります。
- Firefox とその部品は [HaikuPorts](https://github.com/haikuports/haikuports) のパッケージをそのまま入れたもので、変更していません。Firefox は MPL 2.0 で、HaikuPorts が Haiku 用に移植した非公式の版です。Firefox は Mozilla Foundation の商標で、このイメージは Mozilla とは関係ありません。
- このリポジトリの README とスクリプトは MIT です。

## AI について
このイメージとパッチは、人が Claude と一緒に作りました。**Haiku プロジェクトは AI を使った貢献を受け付けていないので、ここの変更を Haiku 本家に送らないでください。**
