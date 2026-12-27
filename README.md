# ソロ会議 (SoloMeet)

朝のひとり会議のための、端末完結の習慣アプリです。

## コンセプト

- 起動後すぐに今日のゴールを表示する
- カップをタップして進捗を記録する
- 進捗をコーヒーカップの液体で可視化する
- タスク達成でコーヒー豆知識を解放する

## プロジェクト構造

```
soloMeet/
├── project.yml
├── AppStore_Metadata.md
├── SUBMISSION.md
└── SoloMeet/
    ├── SoloMeetApp.swift
    ├── Info.plist
    ├── PrivacyInfo.xcprivacy
    ├── Models/
    ├── Views/
    ├── Theme/
    ├── Utils/
    └── Assets.xcassets/
```

## 必要環境

- iOS 17.0 以上
- Xcode 15 以上
- XcodeGen（`project.yml` から `.xcodeproj` を生成）

## セットアップ

```bash
brew install xcodegen
xcodegen generate
open SoloMeet.xcodeproj
```

Bundle ID: `com.fumiakiMogi777.SoloMeet`

## 主な機能

- ホームでのゴール表示とコーヒーカップ進捗
- タスクの追加・削除
- 朝7時 / 夜6時のローカル通知
- コーヒー豆知識 100件
- プロフィールでの完了記録
- サポート / プライバシーポリシーへのリンク

データは SwiftData で端末内に保存します。アカウント、広告、解析、App 内課金（1.0）はありません。

## 申請

手順とメタデータは `SUBMISSION.md` と `AppStore_Metadata.md` を参照してください。

- サポート: https://www.givetex.org/apps/solomeet/support/
- プライバシー: https://www.givetex.org/apps/solomeet/privacy/
