# ソロ会議 (SoloMeet) — 申請前チェック

状態: 申請直前の準備まで（2026-12-24, Claude）。**このブランチはまだXcodeでビルドしていません。**

## このブランチで直したこと
- データモデル名 `Task` を `HabitTask` に変更（Swiftの `Task {}` とぶつかってビルドが通らない原因だった）
- `@Published` を struct に付けていた `MockStoreKitManager` を削除（コンパイルエラーの原因）
- ホームの「📢 広告スペース」の仮表示を削除（審査2.1で未完成とみなされるため）
- 押しても何も起きないボタンを整理：「通知設定」→設定画面を開く、「ヘルプ」→サポートページを開く、「データをエクスポート」は削除
- 初回のサンプルデータの連続日数・豆を0から始まるように（作り物の実績を見せない）
- Info.plist を作り直し（存在しない SceneDelegate 指定・armv7・ローカルネットワーク権限を削除、暗号化申告 NO、縦固定）
- XcodeGen の `project.yml`、仮アプリアイコン（1024px）、`PrivacyInfo.xcprivacy` を追加
- 課金（投げ銭）画面のコードは残したが 1.0 では画面に出していない。App Store Connect で課金を作る作業は不要

## Xcodeでのビルド手順
1. `git clone https://github.com/Ben-Kei-create/soloMeet.git && cd soloMeet && git checkout claude/submission-prep`
2. `brew install xcodegen`（未導入なら）→ `xcodegen generate`
3. `open SoloMeet.xcodeproj` → 実機かシミュレータで起動確認
4. 確認点：初回起動で通知許可、タスク追加、カップをタップして完了、豆知識タブ、プロフィール→通知設定／ヘルプ
5. Product > Archive → Distribute（バージョン 1.0.0 / ビルド 1、Bundle ID `com.fumiakiMogi777.SoloMeet`）

## 本人の作業として残っているもの
- App Store Connect でアプリ登録（Bundle ID 上記）
- サポートURL・プライバシーポリシーURL：`https://www.givetex.org/apps/solomeet/support/` と `/privacy/`（GiveTeX側のページ案は別ブランチで用意、公開は確認後）
- スクリーンショット（6.9インチ）
- アイコンは仮（絵文字ベース）。差し替える場合は `SoloMeet/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png`
- App のプライバシー：データ収集なし（端末内のみ保存）
- メタデータ文面は `AppStore_Metadata.md`
