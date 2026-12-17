# WorkFlow 專案管理 — LINE LIFF 應用程式與建置 SOP

這是一個結合 **GitHub Pages（免費 HTTPS 靜態託管）**、**LINE Login / LIFF v2** 與 **LINE 官方帳號圖文選單（Rich Menu）** 的專案管理應用程式，同時完整記錄本次從零到正式上線的實作歷程與標準作業程序（SOP），方便日後開設新專案快速複製套用。

---

## 1. 系統架構與關係

```text
[LINE 官方帳號 聊天室圖文選單] ──點擊──▶ [LINE LIFF URL] ──開啟──▶ [GitHub Pages (index.html)]
     (LINE Official Account)            (liff.line.me/...)           (免費 HTTPS 靜態網站本體)
         聊天室常駐入口                    LINE 登入與權限驗證              雙頁籤 × 8 宮格完整 App
```

- **本體網站（GitHub Pages）**：https://fannchi.github.io/liff-pm-app/
- **GitHub Repository**：https://github.com/fannchi/liff-pm-app
- **LINE LIFF 正式入口**：https://liff.line.me/2013230151-RBIINdVk
- **綁定官方帳號**：`TIG助手`（`@240fkrul`）

### 內建深層連結（Deep Link）對照表

`index.html` 支援透過 `?view=` 與 `?tab=` 參數直接開啟指定功能頁，適合綁定在圖文選單或 Flex Message 按鈕：

| 功能畫面 | 深層連結（LIFF URL） |
|---|---|
| 專案主畫面（預設） | `https://liff.line.me/2013230151-RBIINdVk` |
| 專案看板 | `https://liff.line.me/2013230151-RBIINdVk?view=kanban` |
| 建立任務 | `https://liff.line.me/2013230151-RBIINdVk?view=new-task` |
| 工時回報 | `https://liff.line.me/2013230151-RBIINdVk?view=timelog` |
| 待審簽核 | `https://liff.line.me/2013230151-RBIINdVk?view=approvals` |
| 更多管理頁籤 | `https://liff.line.me/2013230151-RBIINdVk?tab=more` |

---

## 2. 本次作業歷程總結（2026-12-16）

| 階段 | 完成項目 | 結果與關鍵設定 |
|---|---|---|
| **1. 程式碼上雲** | 本機初始化 Git 並將 `index.html` 推上 GitHub `main` 分支 | Repo：`fannchi/liff-pm-app`（公開） |
| **2. 免費 HTTPS 上線** | 開啟 GitHub Pages（`main` / `/ (root)`） | 取得 `https://fannchi.github.io/liff-pm-app/` |
| **3. 建立 LIFF App** | 於 LINE Developers Console 建立 `liff-pm-app`，將 LIFF ID 回填至 `index.html` 的 `LIFF_CONFIG.liffId` 並推送 | LIFF ID：`2013230151-RBIINdVk` |
| **4. 調整 LIFF 與上線設定** | 尺寸由 `compact` 改為 `full`；Scopes 補勾 `profile`、`chat_message.write`；Channel 狀態由 `Developing` 切換為 `Published` | 全螢幕體驗、支援讀取頭像名稱與聊天室回傳、所有使用者皆可開啟 |
| **5. 綁定官方帳號** | 於 LINE Login Channel `Basic settings` → `Linked LINE Official Account` 綁定 `@240fkrul/TIG助手` | `userId` 統一，未加好友開啟 LIFF 時可引導加好友 |
| **6. 圖文選單設計與上架** | 產出 `2500×1686` 2×2 初版並升級為 **3×2 六宮格**底圖 `richmenu-tig-3x2.jpg`（463 KB，大字兩行副標題），發布至 TIG助手 後台 | 6 格分別對應專案總覽、公文起草、文件上傳、圖說查詢、技術標準、知識圖卡 |

### 圖文選單底圖預覽（最新版 3×2 六宮格）

![TIG助手 3×2 六宮格圖文選單](richmenu-tig-3x2.jpg)

---

## 3. 下次開新專案：標準作業程序（Reusable SOP）

### 階段一：準備 GitHub 靜態網站（約 2 分鐘）
1. 在 GitHub 建立一個新的 **Public** Repository（例如 `<your-org>/<new-liff-app>`）。
2. 在本機專案資料夾放入 `index.html` 並推送：
   ```bash
   git init -b main
   git add index.html
   git commit -m "Initial commit: LINE LIFF app"
   git remote add origin https://github.com/<username>/<repo-name>.git
   git push -u origin main
   ```
3. 前往 `https://github.com/<username>/<repo-name>/settings/pages`：
   - **Branch** 選擇 **`main`**、資料夾選 **`/ (root)`** → 點 **Save**。
   - 等待 30–60 秒確認 `https://<username>.github.io/<repo-name>/` 可正常開啟。

### 階段二：建立與設定 LINE LIFF（約 3 分鐘）
1. 前往 [LINE Developers Console](https://developers.line.biz/console/)，選擇與目標 LINE 官方帳號**同一個 Provider**。
2. 建立（或選用既有的）**LINE Login Channel**，進入 **LIFF** 分頁 → **Add**：
   - **LIFF app name**：自訂名稱
   - **Size**：建議選 **`Full`（全螢幕）**（專案管理、表單類 App 體驗最佳）
   - **Endpoint URL**：貼上 GitHub Pages 網址 `https://<username>.github.io/<repo-name>/`
   - **Scopes**：勾選 `openid`、`profile`、`chat_message.write`（若需從 LIFF 回傳訊息到聊天室）
   - **Bot link feature**：選 `On (Normal)`
3. 複製產生出來的 **LIFF ID**，貼進 `index.html` 的 `LIFF_CONFIG.liffId` 後重新 `git commit` & `git push`。
4. 回到該 LINE Login Channel：
   - **Basic settings → Linked LINE Official Account**：綁定要搭配的 LINE 官方帳號。
   - 點擊上方狀態標籤將 **`Developing`** 切換為 **`Published`**（否則只有管理員本人打得開）。

### 階段三：製作並上架官方帳號圖文選單（約 3 分鐘）
1. 確認 LINE 圖文選單規格：
   - **大型（Large）**：`2500 × 1686` px（適合 2×2 四格、3×2 六格）
   - **小型（Compact）**：`2500 × 843` px（適合 1 大格、2 格、3 格）
   - **格式與容量**：JPEG 或 PNG，檔案大小須 **≤ 1 MB**
2. 如需快速重製底圖，可直接修改 [`scripts/generate-richmenu-3x2.ps1`](scripts/generate-richmenu-3x2.ps1)（六宮格）或 [`scripts/generate-richmenu.ps1`](scripts/generate-richmenu.ps1)（四宮格）中的文字、配色與標題後執行（Windows PowerShell）：
   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\generate-richmenu-3x2.ps1
   ```
3. 前往 [LINE Official Account Manager](https://manager.line.biz/) → 選目標官方帳號 → **圖文選單（Rich menus）→ 建立**：
   - 設定標題、顯示期間、選單列文字、預設顯示狀態（建議選「顯示」）。
   - 選擇對應版型並上傳底圖。
   - 各區塊動作設為 **「連結（Link）」**，填入對應的 `https://liff.line.me/<LIFF_ID>?view=...`。
   - 儲存發布後，用手機 LINE 打開官方帳號聊天室實測。

---

## 4. 實戰常見踩坑與排解

| 問題現象 | 原因 | 解法 |
|---|---|---|
| 打開 `/settings/pages` 顯示 **404** | 該瀏覽器分頁尚未登入 GitHub，或登入的不是 Repo 擁有者帳號 | 在已登入正確 GitHub 帳號的瀏覽器開啟，或先點右上角 Sign in |
| LIFF 初始化失敗 / 找不到 App | LIFF ID 的大寫 `I` 與小寫 `l` 辨識錯誤 | 務必使用 LINE Console 旁的「複製按鈕」直接貼上，避免手打 |
| 團隊成員點 LIFF 無法進入 | LINE Login Channel 仍處於 `Developing` 狀態 | 將 Channel 狀態切換為 `Published` |
| 無法在 LINE Login 綁定官方帳號 | LINE Login Channel 與官方帳號不在同一個 Provider 下，或尚未開 Messaging API | 確認兩者隸屬同一 Provider |
| 送出表單沒有回傳訊息到聊天室 | 未勾選 `chat_message.write`，或在電腦外部瀏覽器開啟 | 確認 Scopes 已勾 `chat_message.write`，且從手機 LINE 聊天室點開連結 |

---

## 5. 檔案結構與後續擴充方向

```text
.
├── index.html                      # LINE LIFF 單檔專案管理前端（含雙頁籤 16 功能與深層連結）
├── richmenu-tig-3x2.jpg            # 2500×1686 3×2 六宮格圖文選單底圖（最新版，463 KB）
├── richmenu-tig-workflow.jpg       # 2500×1686 2×2 四宮格圖文選單底圖（初版備份）
├── scripts/
│   ├── generate-richmenu-3x2.ps1   # 3×2 六宮格圖文選單產圖腳本（Windows GDI+）
│   └── generate-richmenu.ps1       # 2×2 四宮格圖文選單產圖腳本（Windows GDI+）
└── README.md                       # 本文件（建置歷程總結與新專案 SOP）
```

### 後續擴充建議
- **LINE Bot 接續處理聊天室回報**：目前 LIFF 在建立任務、登記工時、簽核時會發送 `[新增任務]`、`[工時回報]`、`[簽核結果]` 到聊天室，可直接由 n8n / GAS Webhook 監聽關鍵字並寫入 Google Sheets 或資料庫。
- **多人即時同步**：目前資料暫存於各裝置的 `localStorage`，未來可將 `persistData()` 改為 `fetch()` 串接 n8n Webhook、Google Apps Script 或 Supabase API。
