# Lean 4：重做 Lambda Calculus（λ 演算）

## 1. 專案目的與 AI 使用說明

本專案以 Lean 4 自行實作無型別 Lambda Calculus（Untyped Lambda Calculus），不直接以 Lean 的原生函數代替 λ 演算語法樹。目標是理解語法、自由／綁定變數、α 等價、β 歸約、變數捕獲、正規順序求值、Church 編碼與形式化證明。

**AI 使用說明：**本專案的 Lean 原始碼、README、測試與參考驗證程式均使用 ChatGPT 輔助生成及整理。提交者應自行閱讀、執行並確認結果。

**驗證狀態：**本次產製環境沒有 Lean、Lake 或 elan，且無法連線下載工具鏈。因此沒有實際執行 `lake build`，也未經 Lean 核心檢查定理或 `#guard`。另外使用獨立 Python 參考模型讀取 `Church.lean` 中的常數定義並檢查語意，104 個案例通過；這只能提供演算法／編碼的交叉驗證，不能代替 Lean 編譯。請依下方命令完成本機驗證。

## 2. 專案目錄

```text
LeanLambdaCalculus/
├── lean-toolchain             # 固定 Lean 版本
├── lakefile.toml              # Lake 建置設定
├── .gitignore                 # 排除建置產物
├── Main.lean                  # 可執行示範程式
├── Playground.lean            # 可修改的互動範例
├── LambdaCalc.lean             # 函式庫入口
├── LambdaCalc/
│   ├── Core.lean              # 語法樹、轉換、替換、歸約、求值
│   ├── Church.lean            # 布林、自然數、組合子
│   ├── Proofs.lean            # 形式化歸約關係與證明
│   └── Tests.lean             # 39 個 #guard 檢查與 2 個具體定理
├── verification/
│   ├── reference_check.py     # 選用：獨立 Python 語意參考驗證
│   └── reference_results.txt # 本次參考測試實際輸出
└── README.md
```

## 3. 安裝與執行（Windows 11 / VS Code）

### 3.1 安裝環境

1. 安裝 Git（https://git-scm.com/downloads/win）。
2. 安裝 Visual Studio Code（https://code.visualstudio.com/）。
3. 在 VS Code 按 `Ctrl+Shift+X`，搜尋 `Lean 4`，安裝發行者為 `leanprover` 的官方擴充套件（ID：`leanprover.lean4`）。
4. 依照擴充套件的 Setup Guide 安裝 elan 和 Lean。官方安裝指南：https://lean-lang.org/install/。
5. 重新開啟 PowerShell，確認：

```powershell
elan --version
lean --version
lake --version
```

本專案在 `lean-toolchain` 指定 `leanprover/lean4:v4.36.0`，以固定可重現的工具鏈版本。此版本是本次製作時查到的穩定版本；未使用 Mathlib，不必額外下載 Mathlib 快取。若尚未安裝此版本，elan 會在專案內執行 Lean/Lake 時下載（需要網路）。

### 3.2 開啟專案

先解壓縮 ZIP。假設解壓縮到 `C:\LeanProjects`，在 PowerShell 輸入：

```powershell
cd C:\LeanProjects\LeanLambdaCalculus
code .
```

也可以在 VS Code 選擇「檔案 → 開啟資料夾」並選取 `LeanLambdaCalculus`，不要只開啟單一 `.lean` 檔案。使用實際解壓縮路徑，不一定是上述範例。

### 3.3 建置、測試及執行

在 VS Code 的 Terminal（`Ctrl+` 加反引號）或 PowerShell，於專案根目錄執行：

```powershell
lake build
lake exe lambda_calc
```

`lake build` 會建置函式庫與可執行檔，也會檢查 `Tests.lean` 中的 `#guard`、具體定理及 `Proofs.lean` 的定理證明。若失敗，請先看第一則錯誤，不要把後續連鎖錯誤當成獨立問題。

可單獨重跑互動範例和測試：

```powershell
lake env lean Playground.lean
lake env lean LambdaCalc/Tests.lean
```

在 `Playground.lean` 內也可以直接修改 `#eval` 的參數，於 Lean InfoView 查看結果；不需要每次都新增 Lake 專案。

選用的獨立參考驗證（非專案執行依賴，需要 Python 3.10 或以上）：

```powershell
python verification/reference_check.py
```

## 4. Lambda Calculus 的基本概念

三種數學語法：

| 語法 | 意義 | 範例 |
|---|---|---|
| x | 變數 | x、y |
| λx. M | 函數抽象（abstraction） | λx. x |
| M N | 函數應用（application） | (λx. x) y |

一般應用採左結合：`f x y = (f x) y`；`λx. x y` 表示 `λx. (x y)`。無型別 λ 演算不限制表示式之間的應用型別，因而能表示不終止的運算。

### 4.1 Lean 語法樹

在 `Core.lean` 中：

```lean
inductive Term where
  | bvar : Nat → Term
  | fvar : String → Term
  | lam : Term → Term
  | app : Term → Term → Term
  deriving Repr, BEq, DecidableEq
```

`bvar` 代表被 λ 綁定的變數，`fvar` 保存自由變數名稱，`lam` 是抽象，`app` 是應用。使用 `inductive` 可以讓 Lean 以結構遞迴實作運算，也能用歸納法證明性質。

### 4.2 有名稱的表示式與 De Bruijn index

`Named` 是方便撰寫的語法樹，`Named.toTerm` 會轉換成內部表示。索引從 0 開始，距離最近的 λ 為 #0，次近為 #1。`$y` 表示自由變數 y。

| 有名稱語法 | 內部顯示 |
|---|---|
| λx. x | (λ. #0) |
| λx. λy. x | (λ. (λ. #1)) |
| λx. λy. y | (λ. (λ. #0)) |
| λx. y | (λ. $y) |
| λx. λx. x | (λ. (λ. #0)) |

因綁定名稱被消除，`λx. x` 與 `λy. y` 轉換結果完全相同。`alphaEq` 比較其結構；這是 α 等價，不是 β 等價，也不是任意函數行為等價。

`freeVars` 列出自由變數的每次出現（可能重複）；`wellScoped 0` 檢查沒有懸空的綁定索引；`isClosed` 同時要求沒有自由變數。若手動建立 `Term`，應自行確認索引合法；透過 `Named.toTerm` 建立則不必手算索引。

## 5. β 歸約與避免變數捕獲

β 歸約規則：

```text
(λx. M) N  →  M[x := N]
```

例：`(λx. x) a → a`。

若直接用字串替換，`(λx. λy. x) y` 可能被錯誤改成 `λy. y`，導致原本自由的 y 被捕獲。正確結果為 `λz. y`（z 可換成其他新鮮的名稱），內部表示為 `(λ. $y)`。

本專案的 `shift` 會對指定 cutoff 以上的索引增加位移；`subst` 移除目標 binder 時，遵循以下規則：

- 索引等於目標 k：以替換項取代。
- 索引大於 k：因移除一層 binder，索引減 1。
- 索引小於 k：維持不變。
- 進入另一層 λ：k 增 1，替換項的外部索引向上位移 1，避免被新 binder 捕獲。

`instantiate body arg` 呼叫 `subst 0 arg body`，完成一次 λ 應用。第二個例子 `λa. ((λx. λy. x) a)` 歸約為 `λa. λy. a`，以 `(λ. (λ. #1))` 表示，驗證外部索引也必須正確位移。

## 6. 正規順序與求值器

`step` 每次至多進行一次最左、最外層 β 歸約，會走進 λ 主體求完整 β 正規形：

```text
輸入 Term
  ├─ 變數：沒有下一步
  ├─ 抽象：嘗試歸約主體
  └─ 應用 f a
      ├─ f 是 λ：直接替換（根 redex）
      ├─ 否則 f 可以歸約：先歸約 f
      └─ 否則：嘗試歸約 a
```

`normalize fuel term` 重複呼叫 `step`，直到沒有下一步或達到 `fuel` 步。回傳 `Result`：

- `term`：最後表示式。
- `steps`：實際執行的 β 歸約次數。
- `status`：`normal`（已達正規形）或 `exhausted`（步數耗盡且仍有下一步）。

`fuel = 0` 時也會檢查表示式是否本來就是正規形。`reductionTrace` 則提供初始表示式和每一步的結果。

### 不終止的表示式 Ω

```text
Ω = (λx. x x) (λx. x x)
  → Ω → Ω → ...
```

因此不能以「前後相同」作為求值結束的判斷。`normalize 10 omega` 會回傳 `exhausted` 和 10 步。一般表示式耗盡 fuel 不代表已證明它不終止；可能只是需要更多步數。fuel 也不是記憶體或執行時間的硬限制。

正常順序能略過不必要的引數，例如 `(λx. λy. x) a Ω → a`；若強制先求 Ω，就無法結束。

## 7. Church 編碼

### 7.1 布林值

| 定義 | λ 表示式 |
|---|---|
| TRUE | λt. λf. t |
| FALSE | λt. λf. f |
| IF | λb. λt. λf. b t f |
| NOT | λp. p FALSE TRUE |
| AND | λp. λq. p q p |
| OR | λp. λq. p p q |

`TRUE a b → a`；`FALSE a b → b`，所以布林可以透過「選擇引數」實現，不需要以 Lean 原生 Bool 執行 Church 運算。`decodeBool` 只是對已求出的標準布林語法樹進行顯示／解碼。

### 7.2 自然數

Church numeral n 定義為 `λf. λx. f^n x`，其中 f^n 表示重複套用 f 共 n 次：

```text
0 = λf. λx. x
1 = λf. λx. f x
2 = λf. λx. f (f x)
3 = λf. λx. f (f (f x))
```

三種運算：

```text
SUCC = λn. λf. λx. f (n f x)
ADD  = λm. λn. λf. λx. m f (n f x)
MUL  = λm. λn. λf. λx. m (n f) x
```

`church n` 建立表示 n 的語法樹，`decodeChurch` 辨認已歸約的標準 Church 數字。加法及乘法是由 β 歸約得到，不是直接呼叫 Lean 的 `Nat.add` 或 `Nat.mul`。

### 7.3 I、K、S 組合子

```text
I = λx. x
K = λx. λy. x
S = λx. λy. λz. x z (y z)
```

`S K K →* I`，可使用求值器驗證。

## 8. Lean 形式化證明

`Proofs.lean` 定義命題 `Step t u`，表示 t 可以合法地 β 歸約為 u；規則允許在根、λ 主體、應用的左側與右側歸約。`MultiStep` 表示零次或多次合法歸約（反身遞移閉包）。

| 定理 | 內容 |
|---|---|
| `contract_sound` | 根 contraction 成功時，是合法 β 步驟 |
| `step_sound` | 求值器的每個成功步驟都屬於 `Step` |
| `normalize_sound` | 求值結果可由原表示式經零次或多次合法 β 步驟得到 |
| `normal_status` | 回傳 normal 時，求值器找不到下一步 |
| `identity_beta` | I 套用任意表示式會得到該表示式 |
| `omega_step` | Ω 一次歸約後仍為 Ω |
| `church_one_plus_one` | 1 + 1 的語法樹等於 Church 2 |
| `church_two_times_two` | 2 × 2 的語法樹等於 Church 4 |

程式使用 `cases`、`induction`、`simp`、`rfl` 等 Lean 證明方式，未使用 `sorry` 或自行宣告公理。例如：

```lean
theorem identity_beta (t : Term) : step (.app identity t) = some t := by
  rfl
```

本專案的聲稱範圍是相對於自訂 `instantiate` 和 `Step` 的求值器健全性（soundness）。沒有形式化證明替換演算法與傳統命名語法的對應、Church-Rosser 合流性、一般 Church 算術定理或正規順序完備性；也不聲稱所有 λ 表示式都會終止。定理本次尚未由 Lean 編譯器驗證。

## 9. 自行修改測試

開啟 `Playground.lean`，可新增：

```lean
import LambdaCalc
open LambdaCalc

#eval decodeChurch ((normalize 100 (app2 churchAdd (church 4) (church 5))).term)
-- 預期：some 9

#eval pretty ((normalize 10 (Named.toTerm
  (.app (.lam "x" (.lam "y" (.var "x"))) (.var "y")))).term)
-- 預期：(λ. $y)
```

`Named.var`、`Named.lam`、`Named.app` 可以組合任意有名稱的 λ 語法樹。現有執行檔是示範程式，不提供直接輸入 `λx.x` 字串的互動 parser；`Playground.lean` 是本版本的自訂表示式入口。

## 10. 預期展示結果與測試紀錄

下表的語意及步數由獨立參考程式實際核對，並非 Lean 執行紀錄：

| 測試 | 預期結果 | β 步數 |
|---|---|---:|
| I a | $a | 1 |
| (λx. λy. x) y | (λ. $y) | 1 |
| S K K | (λ. #0) | 4 |
| SUCC 2 | 3 | 3 |
| ADD 2 3 | 5 | 6 |
| MUL 2 3 | 6 | 8 |
| Ω（fuel=10） | exhausted | 10 |

Lean 的 `Tests.lean` 有 39 個 `#guard` 檢查，涵蓋 α 等價、變數遮蔽、自由變數、索引位移、布林真值表、Church 數字、算術和步數邊界。另有兩個具體定理；完整本機驗證請執行 `lake build`。

獨立參考測試實際結果：`PASS: 104 independent semantic checks; Lean compilation NOT tested.` 原始輸出見 `verification/reference_results.txt`。

## 11. 結論及可延伸項目

此專案把 λ 演算的語法、β 歸約、布林及自然數運算建模成 Lean 的資料型別與函數，並提供形式化定理來描述運算過程。可延伸 η 歸約、文字語法 parser、Simply Typed Lambda Calculus、型別檢查器、Church predecessor 與更完整的替換和合流性證明。

## 12. 參考資料

- Lean 官方安裝：https://lean-lang.org/install/
- Lean 官方入門：https://lean-lang.org/getting-started/
- Lake 說明：https://github.com/leanprover/lean4/tree/master/src/lake
- Lean 版本：https://github.com/leanprover/lean4/releases
- Lambda Calculus：https://plato.stanford.edu/entries/lambda-calculus/
