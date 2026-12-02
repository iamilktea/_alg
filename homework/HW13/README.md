# 結合 AI 與 `minilib` 學習 Lean 數學證明

---

## 📑 目錄
- [1. 學習目標與核心概念](#1-學習目標與核心概念)
- [2. 核心參考資源導讀](#2-核心參考資源導讀)
- [3. Lean 4 開發環境建置詳解](#3-lean-4-開發環境建置詳解)
- [4. 核心理論：用 Lean 學數學（Curry-Howard 同構）](#4-核心理論用-lean-學數學curry-howard-同構)
- [5. Lean 4 常用證明策略（Tactics）速查表](#5-lean-4-常用證明策略tactics速查表)
- [6. `minilib` 電子書舊版語法 vs. Lean 4 新版語法對照](#6-minilib-電子書舊版語法-vs-lean-4-新版語法對照)
- [7. AI 輔助數學證明工作流與 Prompt 模板](#7-ai-輔助數學證明工作流與-prompt-模板)
- [8. 實戰練習範例（命題邏輯與基礎數學）](#8-實戰練習範例命題邏輯與基礎數學)

---

## 1. 學習目標與核心概念

本週課程與習題旨在探索**形式化數學（Formalized Mathematics）**與**人機協作定理證明（AI-Assisted Theorem Proving）**的結合。透過互動式定理證明器 **Lean 4** 與輕量化數學庫 **`minilib`**，我們將學習：

1. **從「直覺推導」轉向「機械可驗證證明」**：理解數學證明如何被拆解為嚴謹的邏輯推理步驟，並由編譯器自動驗證其 100% 正確性（杜絕人類在紙筆推導中常見的跳躍或隱含假設錯誤）。
2. **輕量化學習路徑**：避開龐大且編譯耗時的標準數學庫 `Mathlib`，透過 `minilib` 從零建構邏輯與基礎代數概念。
3. **AI 作為形式化副駕駛（Copilot）**：學習如何利用大型語言模型（LLM）跨越 Lean 的陡峭學習曲線——包含將舊版語法升級為 Lean 4、解讀 `Infoview` 狀態、以及將自然語言證明翻譯為 Tactics 程式碼。

---

## 2. 核心參考資源導讀

1. **minilib 官方儲存庫**
   * **連結**：[ccc-lean/lean-minilib](https://github.com/ccc-lean/lean-minilib/)
   * **定位與特色**：由陳鍾誠老師（ccc）維護的輕量級 Lean 數學庫。適合教學與初學者快速掌握「定理如何定義」、「公理如何運作」，專案體積小、建置（`lake build`）速度極快。
2. **minilib 電子書（邏輯篇）**
   * **連結**：[Lean Minilib Books - Logic](https://ccc-lean.github.io/lean-minilib-books/book/html/Logic.html)
   * **內容涵蓋**：真值表、命題邏輯（且、或、非、蘊含）、一階述詞邏輯（全稱量詞 $\forall$、存在量詞 $\exists$）等形式化推導。
   * ⚠️ **版本注意事項**：電子書內的部分範例採用較早期的 Lean 語法（例如 Lean 3 風格或早期 Lean 4 語法）。在最新版本的 Lean 4 執行時，**務必搭配 AI 進行語法轉換與排錯**，這也是本週訓練 AI 協作的重要一環。
3. **Lean 4 官方安裝手冊**
   * **連結**：[Lean Language Installation Manual](https://lean-lang.org/install/manual/)
   * **內容涵蓋**：跨平台（Windows / macOS / Linux）安裝 `elan` 工具鏈與 VS Code 開發環境的標準流程。
4. **延伸專題方向**
   * **用 Lean 學 AI 數學證明**：探討現今 AI 數學模型（如 DeepSeek-Prover、AlphaProof）如何利用 Lean 的即時回饋機制（驗證通過或報錯）進行強化學習，避免 LLM 產生「數學幻覺」。
   * **用 Lean 學數學**：將傳統微積分、線性代數、離散數學的課本定理轉化為電腦可執行的程式結構。

---

## 3. Lean 4 開發環境建置詳解

### 步驟一：安裝工具鏈與編輯器
1. **安裝 `elan`**：前往 [Lean 官方安裝手冊](https://lean-lang.org/install/manual/) 執行對應作業系統的安裝腳本。`elan` 類似於 Rust 的 `rustup` 或 Python 的 `pyenv`，負責自動管理不同專案所需的 Lean 編譯器版本。
2. **設定 VS Code**：
   * 安裝 [Visual Studio Code](https://code.visualstudio.com/)。
   * 在擴充套件（Extensions）搜尋並安裝 **`lean4`**（發布者為 `leanprover`）。
   * *提示*：在 Lean 中輸入數學符號（如 `→`, `∧`, `∨`, `¬`, `∀`, `∃`, `⟨`, `⟩`）可使用反斜線指令，例如輸入 `\to` 後按空白鍵或 Tab 鍵即可自動轉換為 `→`。

### 步驟二：取得並建置 `minilib` 專案
開啟終端機（Terminal），依序執行以下指令：

```bash
# 1. 下載 minilib 專案到本地端
git clone https://github.com/ccc-lean/lean-minilib.git

# 2. 進入專案資料夾
cd lean-minilib

# 3. 使用 Lean 的建置工具 Lake 編譯專案
lake build
```

### 步驟三：認識 Lean Infoview
使用 VS Code 開啟 `lean-minilib` 資料夾，點選任一 `.lean` 檔案：
* 編輯器右側會自動開啟 **Lean Infoview** 視窗（若未開啟，可按快捷鍵 `Ctrl + Shift + Enter` 或點擊右上角 $\forall$ 圖示）。
* **核心閱讀方式**：
  * `⊢`（Turnstile 符號）**上方**：目前已知的前提（Hypotheses）與變數型別。
  * `⊢` **右側**：目前尚待證明的目標（Goal）。當所有目標都消除時，Infoview 會顯示 **`No goals`**，代表定理證明完成！

---

## 4. 核心理論：用 Lean 學數學（Curry-Howard 同構）

在傳統數學中，我們把「邏輯命題」與「程式設計」視為兩回事；但在 Lean 4 這類基於**依賴型別理論（Dependent Type Theory）**的語言中，兩者透過 **Curry-Howard 同構（Curry-Howard Correspondence）** 緊密相連：

| 數學與邏輯概念 | Lean 4 程式語言對應概念 | 實際範例 |
| :--- | :--- | :--- |
| **命題（Proposition）** | **型別（Type）** | `P : Prop`（$P$ 是一個命題型別） |
| **證明（Proof）** | **該型別的實例 / 數值（Term / Value）** | `hp : P`（`hp` 是命題 $P$ 成立的一個證明） |
| **蘊含（$P \to Q$）** | **函數型別（Function Type）** | 給定一個 $P$ 的證明，回傳一個 $Q$ 的證明 |
| **合取 / 且（$P \land Q$）** | **積型別 / 序對（Product Type / Pair）** | 同時包含 $P$ 的證明與 $Q$ 的證明：`⟨hp, hq⟩` |
| **析取 / 或（$P \lor Q$）** | **和型別（Sum Type / Either）** | 左側為 $P$ 的證明（`Or.inl hp`）或右側為 $Q$ 的證明（`Or.inr hq`） |
| **否定（$\neg P$）** | **導向矛盾的函數（$P \to \text{False}$）** | 若假設 $P$ 成立，則能推導出荒謬（`False`） |
| **全稱量詞（$\forall x : \alpha, P(x)$）** | **依賴函數型別（Dependent Function）** | 對於任意輸入 $x$，都能回傳對應的證明 $P(x)$ |
| **存在量詞（$\exists x : \alpha, P(x)$）** | **依賴序對型別（Dependent Pair）** | 提供一個具體見證者 $w$（Witness）以及 $P(w)$ 的證明 |

> **學習洞見**：在 Lean 裡「證明一個定理」，本質上就是「寫出一個符合該定理型別的程式」。如果型別檢查（Type Checking）通過，就代表邏輯推演絕對無誤。

---

## 5. Lean 4 常用證明策略（Tactics）速查表

在 Lean 4 中，我們通常在 `by` 關鍵字後方進入 **Tactic 模式**，像下棋一樣一步步拆解目標：

### 基礎目標處理
* `intro h`（或 `intros h1 h2`）：當目標是蘊含（`P → Q`）或全稱量詞（`∀ x, ...`）時，將假設 `P` 或變數 `x` 移到前提區，並命名為 `h`。
* `exact e`：當前提中的 `e` 與目前的目標**完全一致**時，直接完成該目標。
* `apply thm`：若定理 `thm` 的結論與目前目標相符，則將目前目標替換為 `thm` 所需的前提（向後推理）。

### 邏輯連接詞拆解與建構
* `constructor`：當目標是合取（`P ∧ Q`）或雙向蘊含（`P ↔ Q`）時，將目標拆分成兩個獨立的子目標。
* `left` / `right`：當目標是析取（`P ∨ Q`）時，選擇證明左邊（`P`）或右邊（`Q`）。
* `cases h with | inl hp => ... | inr hq => ...`：對前提 `h` 進行分情況討論（常用於拆解 `P ∨ Q` 或 `P ∧ Q`）。
* `exists w`（或 `use w`）：當目標是存在量詞（`∃ x, P x`）時，指定具體數值 `w` 作為證據。
* `exfalso`：將任意目標轉換為 `False`（常用於反證法，當前提中已出現矛盾時）。

### 等式代換與化簡
* `rw [h]`（Rewrite）：利用等式或雙向蘊含前提 `h : a = b`，將目標中的 `a` 替換為 `b`（反向替換使用 `rw [← h]`）。
* `rfl`（Reflexivity）：當目標兩邊在定義上完全相等（例如 `a = a` 或 `2 + 2 = 4`）時，直接完成證明。
* `simp`（Simplifier）：自動呼叫內建化簡規則庫，化簡複雜的邏輯或代數表達式。
* `induction n with | zero => ... | succ n ih => ...`：對自然數或歸納型別進行數學歸納法證明。

---

## 6. `minilib` 電子書舊版語法 vs. Lean 4 新版語法對照

閱讀 [minilib 電子書](https://ccc-lean.github.io/lean-minilib-books/book/html/Logic.html) 時，若遇到編譯器畫紅線報錯，可參考以下常見版本差異：

| 舊版語法（Lean 3 / 早期風格） | Lean 4 標準語法 | 差異說明 |
| :--- | :--- | :--- |
| `begin ... end` | `by ...` | Lean 4 統一使用 `by` 進入 Tactic 區塊，且依靠縮排（Indentation）區分層級，不再需要逗號 `,` 分隔每行策略。 |
| `split` | `constructor` | 拆分 `∧`（且）與 `↔`（若且唯若）目標時，新版核心庫改用 `constructor`。 |
| `cases h with hp hq` | `cases h with \| intro hp hq =>` 或 `obtain ⟨hp, hq⟩ := h` | Lean 4 的 `cases` 採用結構化的模式比對（Pattern Matching）語法，需標明建構子名稱與 `=>`。 |
| `assume h : P,` | `intro h` 或 `have h : P := ...` | Tactic 模式下統一使用 `intro` 引入假設。 |
| `lemma foo ...` | `theorem foo ...` | Lean 4 核心預設提供 `theorem`（`lemma` 需載入 `Mathlib` 才有定義）。 |
| `p /\ q` 或 `p \/ q` | `p ∧ q` 或 `p ∨ q` | 建議統一使用 Unicode 邏輯符號（輸入 `\and`、`\or`）。 |

---

## 7. AI 輔助數學證明工作流與 Prompt 模板

與 AI（如 Gemini、ChatGPT、Claude）協作學習 Lean 時，**切忌直接要求「幫我寫出答案」**，而應將 AI 視為「語法翻譯機」與「蘇格拉底式導師」。

### 情境 A：將 `minilib` 電子書舊程式碼升級為 Lean 4
> **Prompt 模板**：
> 「我正在學習 Lean 4，並閱讀一份舊版的 Lean 教學電子書。以下這段程式碼在最新的 Lean 4 環境中報錯，請幫我轉換為純粹的 Lean 4 核心語法（不要依賴 Mathlib），並逐行解釋修改了哪些語法規則：
> ```lean
> [貼上電子書中的舊版程式碼]
> ```」

### 情境 B：卡關時請 AI 解讀 `Infoview` 狀態（不直接破題）
> **Prompt 模板**：
> 「我在證明這個 Lean 4 定理時卡住了。以下是我的程式碼，以及右側 Lean Infoview 目前顯示的狀態與錯誤訊息。請不要直接給我完整解答，請告訴我目前卡住的原因，並提示我接下來可以嘗試哪 1~2 個 Tactics：
> - **程式碼**：`[貼上程式碼]`
> - **Infoview 狀態**：`[貼上 Goal 與 Error 訊息]`」

### 情境 C：將自然語言數學證明轉化為形式化框架
> **Prompt 模板**：
> 「我想用 Lean 4 證明以下命題：`[寫下數學命題]`。
> 我在紙筆上的證明思路是：`[用中文寫下你的推理步驟]`。
> 請幫我把這個思路轉換成 Lean 4 的 `theorem` 宣告，並用 `sorry` 佔位符幫我搭好主要分枝結構（`have` 或 `cases`），讓我自己填入細節證明。」

---

## 8. 實戰練習範例（命題邏輯與基礎數學）

以下提供三個涵蓋不同邏輯技巧的 Lean 4 範例，可直接複製到 `lean-minilib` 專案中測試與觀察 `Infoview` 變化：

### 範例 1：合取交換律（Conjunction Commutativity）
* **數學意義**：若 $P$ 且 $Q$ 成立，則 $Q$ 且 $P$ 亦成立。
* **訓練重點**：`intro`、`cases` 解構序對、匿名建構子 `⟨ , ⟩`。

```lean
theorem and_comm_example (p q : Prop) : p ∧ q → q ∧ p := by
  intro h                -- 引入假設 h : p ∧ q
  cases h with           -- 將合取前提拆解為兩個獨立前提
  | intro hp hq =>       -- 得到 hp : p 與 hq : q
    exact ⟨hq, hp⟩       -- 利用匿名建構子組合出 q ∧ p 的證明
```

### 範例 2：析取分配律（Disjunction Distribution）
* **數學意義**：$P \land (Q \lor R) \to (P \land Q) \lor (P \land R)$。
* **訓練重點**：多層結構拆解、`left` / `right` 選擇目標分支。

```lean
theorem and_or_distrib (p q r : Prop) : p ∧ (q ∨ r) → (p ∧ q) ∨ (p ∧ r) := by
  intro h
  cases h with
  | intro hp hqr =>
    cases hqr with       -- 對 q ∨ r 進行分情況討論
    | inl hq =>          -- 情況一：假設 q 成立
      left               -- 選擇證明目標的左側 (p ∧ q)
      exact ⟨hp, hq⟩
    | inr hr =>          -- 情況二：假設 r 成立
      right              -- 選擇證明目標的右側 (p ∧ r)
      exact ⟨hp, hr⟩
```

### 範例 3：反證法與雙重否定引入（Double Negation Introduction）
* **數學意義**：若 $P$ 成立，則「並非（非 $P$）」成立，即 $P \to \neg \neg P$。
* **訓練重點**：理解在直覺主義邏輯（Constructive Logic）中，$\neg P$ 定義為 $P \to \text{False}$。

```lean
theorem double_neg_intro (p : Prop) : p → ¬¬p := by
  intro hp               -- 引入 hp : p，目標變為 ¬¬p（即 (p → False) → False）
  intro hnp              -- 引入 hnp : ¬p（即 p → False），目標變為 False
  exact hnp hp           -- 將 hp 餵給函數 hnp，直接產生 False 的證明
```

## 🔗 參考文獻與快速連結
* **minilib GitHub 專案**：<https://github.com/ccc-lean/lean-minilib/>
* **minilib 邏輯電子書**：<https://ccc-lean.github.io/lean-minilib-books/book/html/Logic.html>
* **Lean 4 官方安裝指南**：<https://lean-lang.org/install/manual/>
* **Lean 4 官方文件（Theorem Proving in Lean 4）**：<https://lean-lang.org/theorem_proving_in_lean4/>
