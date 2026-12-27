# ソロ会議 (SoloMeet) — App Store 申請キット

状態: 本番アイコン差し替え、審査向けコード監査、メタデータ整備まで完了。**この Linux 環境では Xcode ビルドはしていません。** Mac で以下を実施してください。

## このブランチで直したこと
- 本番アプリアイコン `AppIcon-1024.png`（1024×1024、不透明 RGB、アルファなし）に差し替え
- `SettingRowView` の二重定義、タスク一覧 `ForEach` の Hashable 要件など、コンパイルを止める問題を修正
- 使われていない広告プレースホルダー、リモート通知登録、1.0 で出さない投げ銭 / StoreKit コードをターゲットから除外
- 通知許可・設定トグル・プライバシーポリシー / サポートリンクを実際に動く状態にした
- カップの進捗を「時刻」ではなく当日のタスク完了率に変更し、プロフィール数値が 0 のまま残る問題を修正
- `project.yml` の Bundle ID `com.fumiakiMogi777.SoloMeet`、バージョン 1.0.0 (1)、iOS 17、アイコン / AccentColor を整理
- `PrivacyInfo.xcprivacy` を「トラッキングなし・データ収集なし・Required Reason API の直接利用なし」に合わせた
- `AppStore_Metadata.md` を実機能と公開 URL に合わせて更新

## Mac / Xcode での残作業
1. リポジトリを取得する  
   `git clone https://github.com/Ben-Kei-create/soloMeet.git && cd soloMeet && git checkout cursor/app-store-release-26d1`
2. XcodeGen がなければ入れる  
   `brew install xcodegen`
3. プロジェクトを生成する  
   `xcodegen generate`
4. `open SoloMeet.xcodeproj`
5. Signing & Capabilities で Team を確認し、実機またはシミュレータで起動する
6. 確認点
   - 初回起動で通知許可ダイアログが出る
   - タスク追加、カップをタップして完了、豆知識が1件解放される
   - プロフィール → 通知設定 / ヘルプ / プライバシーポリシー が開く
   - ホームに広告枠や課金導線が出ない
7. 6.9インチ（iPhone 16 Pro Max など）でスクリーンショットを5枚撮る
8. Product > Archive → Distribute App → App Store Connect へアップロード  
   バージョン 1.0.0 / ビルド 1 / Bundle ID `com.fumiakiMogi777.SoloMeet`
9. App Store Connect に `AppStore_Metadata.md` の文面、サポート URL、プライバシー URL、Data Not Collected、審査メモを入れて提出する

## 申請時の固定値
- サポート: https://www.givetex.org/apps/solomeet/support/
- プライバシー: https://www.givetex.org/apps/solomeet/privacy/
- App のプライバシー: データ収集なし（端末内のみ保存）
- 暗号化: 独自暗号化なし（`ITSAppUsesNonExemptEncryption` = NO）
- 1.0 では App 内課金なし。`PremiumView.swift` と `StoreKitManager.swift` はリポジトリに残しているが、Xcode ターゲットには含めていない
