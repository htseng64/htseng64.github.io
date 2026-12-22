# ETHICS GALAXY 成果競賽展示資料夾

## 建議 GitHub Pages 上架位置
將整個 `ethics-galaxy-showcase/` 新資料夾上傳至既有 repository 的：
`teaching/courses/healthcare-ethics-law/modules/ethics-galaxy-showcase/`
若 repository 本身已對應 `teaching/`，則自 `courses/...` 開始。請依既有 repository 目錄為準，不要重複建立 teaching。不要刪除既有 module-01、module-02 或 module-05。

上架後預期入口（尚未部署）：  
https://htseng64.github.io/teaching/courses/healthcare-ethics-law/modules/ethics-galaxy-showcase/index.html

- `index.html`：競賽首頁，舊版／新版兩條路徑、六個課程資源入口（四個原始作品＋RPG／電車難題）、新版六星球。
- `outcomes.html`：成果競賽報告，六個星球主題及實際案例可點選；既有成效與新版作品分列。
- `presentation.html`：公開分享版，主簡報可點擊 RPG、六星球、M1–M5、案例與原始作品，備用頁亦有資源入口；無講稿。
- `outcome-summary.pdf`：學員成果摘要，六個課程資源連結（四個原始作品＋RPG／電車難題）。
- `star-decision.html`, `star-mission.html`：舊版原始作品，同一新資料夾。Star Mission 修復原縮圖網址占位符。
- `legacy/`：舊版 Student Hub、原 Unit 2、原 Tarasoff，供比較與原始證據展示。
- `new/`：新版六星球五階段教學、設計說明、五階段入口、Tarasoff 四影片。公開展示以本機模式為預設，不帶您的 Supabase 預設設定。
- `cases/`：五個臨床案例及其既有媒體。案例四包含原影片；其他案例尚未備齊的分段圖片由原文字情境／觀察提示補位。

## 操作
1. 完整解壓縮，不可從 ZIP 直接預覽；開啟 index.html。
2. 為確保媒體與本機進度可用，建議使用 GitHub Pages HTTPS；本機亦可使用 Python HTTP server：在解壓後的父資料夾執行 `python -m http.server 8000`，瀏覽 `http://localhost:8000/ethics-galaxy-showcase/`。
3. 測試舊版兩個星辰作品、Unit 2、Tarasoff、新版六星球五階段及五案例、公開簡報。YouTube、原舊版第三方圖片／下載認證需要網路及權限；圖片載入失敗時有替代示意或原文字。Tarasoff 線上資料庫模式未啟用。
4. 公開版 ZIP 不含教師逐頁講稿、教師控制台或學生名單，請勿另行上傳教師講稿版。原始教材照片公開前請確認使用授權及學生肖像同意。
5. 所有新網址須待 GitHub Pages 上傳與建置完成才有效，並以實際 repository 路徑為準。

## V6 最終整合
- 前導診斷 RPG：`rpg-test.html`（原四情境與加分規則保留，移除失效外部圖片依賴，可離線產生屬性卡）。
- QR：`rpg-qr.png`，指向下列預期 GitHub Pages URL，請先上傳整個資料夾並以手機試掃、確認可完成四題。
- 第一部分：`foundation/index.html` 原始基礎知識授課、微教學、互動知識與四象限。
- 第二部分：`new/index.html` 六星球 M1–M5，五案與 Tarasoff。
- `new/design.html` 完整課程設計（含數位技術、MV 規劃、徽章與學習證據）。
- `student-slides.pdf` 18 頁無講稿，主簡報不附 QR 或連結，只有備用 3/3 六個可點擊課程資源。
- QR 預期網址：https://htseng64.github.io/teaching/courses/healthcare-ethics-law/modules/ethics-galaxy-showcase/rpg-test.html
- 原 RPG 備援：https://htseng64.github.io/teaching/courses/healthcare-ethics-law/modules/module-01/rpg-test.html
- 新資料夾尚未部署；原外部影音可用性需現場網路測試。

## 最終定稿｜第一堂課的前導作業與開場
- 第一堂課前：`foundation/trolley-problem.html`（AI 漫畫新版電車難題，兩情境作答、倫理比較與反思）。原版另存 `legacy/trolley-problem-original.html`。
- 第一堂課開始、三理論之前：`rpg-test.html` 屬性檢測；沿用已附的四題 RPG 和同一 QR 網址。原版另存 `legacy/rpg-test-original.html`。
- 第一部分：基礎知識微教學／翻轉教室，接續義務論、效益論、德行論與後續基礎知識。
- 第二部分：M1–M5 五階段倫理思辨。保留原 15 張主簡報與 3 張備用頁、原成果數據與課程資源。
- 公開 PDF 的第 1–17 頁仍不放連結或 QR；教師版講稿獨立交付。

末頁資源：Star Decision、Star Mission、Unit 2、Tarasoff、RPG、Trolley Problem。交付 PDF 的主簡報仍不附任何超連結。

若既有 GitHub 已有同名 ethics-galaxy-showcase 資料夾，請進入該資料夾並上傳本壓縮包解壓後同名資料夾內的所有內容，覆蓋同名檔案（不要再套一層同名資料夾）。網站內的教材入口採相對路徑；PDF 與 QR 則需待 GitHub Pages 建置完成後才可使用。

## 第 3/15 頁雙 QR（展演版）
- 原版 RPG：https://htseng64.github.io/teaching/courses/healthcare-ethics-law/modules/module-01/rpg-test.html，QR 檔案 rpg-original-qr.png。備援頁 legacy/rpg-test-original.html。
- 新版課前電車難題：https://htseng64.github.io/teaching/courses/healthcare-ethics-law/modules/ethics-galaxy-showcase/foundation/trolley-problem.html，QR 檔案 trolley-qr.png。
- 學員 PDF 保留原版設定，主簡報不增加 QR 或超連結；末頁仍保留六個課程入口。
- 請上架後分別使用手機試掃兩個 QR。原版 RPG 的外部圖檔需連網，可能失效。

## 遊戲融入教學／M1–M5
- presentation.html 第5、8、14頁更新。第3頁雙QR保留。
- new/unlock.html：Unit 1 M1–M5 原簡報結尾實圖及獨立教師示範器、Unit1–5 原任務對照。
- new/unit-01～06：每關選擇並完成反思後，循序解鎖下一關；進度儲存在瀏覽器，JSON 匯出供教師核對。U1 原碼 DUTY-1785；其他單元不另造代碼。
- 原簡報為教師引導的進度畫面，網頁為新版功能；未串接 TronClass API。

- 原始導入教材《Ethics-Galaxy-星際倫理航行者.pptx》的 2095 年世界觀、三賢者議會、任務與徽章階級、Kolb 與翻轉教學策略：new/design.html#voyager；第 4 張成果投影片已補入。原始 PPT 圖像摘錄存於 new/assets/。
