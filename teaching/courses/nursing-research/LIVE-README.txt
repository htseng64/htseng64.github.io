第一階段：Escape Room 即時競賽測試版。
1. 備份網站及資料庫。不要重跑舊 schema：舊政策允許公開讀取學生資料，應另行審查。
2. Supabase SQL Editor 執行 docs/live-competition.sql。新增 nr_live_* 表，不修改舊表。
3. Authentication 啟用匿名登入；建立教師 Email/password 帳號，從 Users 複製 UUID，在 SQL Editor 執行 insert into public.nr_live_teachers(uid) values ('教師UUID');
4. config/live-config.js 填入 project URL 與 publishable/anon key，絕不可填 service_role。
5. GitHub push，開 modules/games/live/index.html。教師登入建立房間，學生以另一瀏覽器或手機掃 QR，使用暱稱或組別；每組一台。教師按開始，學生闖關。教師結束並匯出 CSV。
6. 每三秒輪詢更新；不是 Realtime WebSocket。學生同瀏覽器可用原代碼恢復，清除瀏覽器資料後無法恢復。
限制：只支援自主闖關、Escape Room、本場匯出。正式標記尚未接學期累計；未做教師同步揭曉、其他遊戲、跨裝置恢復、實際 Supabase 測試。公開離線教材本身包含答案，不適合高風險正式考試。
