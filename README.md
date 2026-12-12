# ywp_mod.dylib + メニューUI

## UIの考え方

ゲーム上に **丸い「M」ボタン** を出し、タップでパネルを開く。  
各機能は **UISwitch** で ON/OFF。

```
[M] ──► パネル
          ├ 3倍速          [switch]
          ├ ワンパン        [switch]
          ├ 無敵           [switch]
          ├ ...
```

- パッチ本体: `src/patch.cpp`（HTMLと同じオフセット）
- メニュー: `src/menu.mm`（UIKit）

## ビルド（GitHub Actions）

Actions → **build-dylib** → Artifact から `ywp_mod.dylib`

## 機能一覧（スイッチ）

| key | 表示 |
|-----|------|
| speed3 | 3倍速 |
| onepan | ワンパン |
| invincible | 無敵 |
| skill | 即技 |
| fever | 即フィーバー |
| bonus | ボーナス玉 |
| nodrop | 妖怪ドロップ無効 |
| straight | ステージ直線 |
| result_skip | リザルトスキップ |
| levelup_skip | レベルアップ画面スキップ |
| clear_time10 | クリアタイム約10秒 |

ON 時に元バイトをバックアップし、OFF で復元を試みます。

## 制限

- 遅延の可変・ダメージ段階・同じぷに1〜5は未移植（HTMLの方が向く）
- メニューが他UIの裏に入ることがある → 再表示はアプリ再起動
- iOSバージョンや注入方法で UIWindow 取得に失敗することがある

## 入れ方

いつも通り IPA に dylib をロード。起動数秒後に「M」が出る。
