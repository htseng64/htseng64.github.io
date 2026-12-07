# RC2 班級競賽鎖定
先在獨立測試 Supabase 執行 RC1 所需 SQL（stage1–5），再執行 docs/live-v3-rc2-lock.sql。不要重跑 V1/V2 初始化。RC2 會停用舊版建立競賽 RPC，故不可在仍需 V2 的正式資料庫先執行。

遷移前查詢：
```sql
select code,class_id,unit,state from public.nr_live_rooms where state in ('waiting','running') order by class_id,created;
```
若有未結束舊場次或同班重複場次，SQL 整筆回滾；請教師確認並正式結束不需要的場次，不自動刪除或合併。

驗收：同班兩個教師瀏覽器同時建立，CODE 必須一致；重新整理登入後恢復原 CODE；另一班可建立不同 CODE；兩位學生使用不同測試學號及 Safari/Chrome 加入同組；開始、答題、結束、匯出；結束後才建立新 CODE。舊版建立按鈕應被拒絕。

限制：未連線 Supabase 或實機測試。班級以資料庫 class_id 為準，不是班名文字；同班不可重複建班。學號名冊核對不等於身分驗證。保留原有題庫及歷史紀錄。
