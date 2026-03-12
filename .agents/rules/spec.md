---
trigger: always_on
---

{
  "project_context": {
    "name": "JKC8 | Tokyo Trip Planner App",
    "description": "日本關東自由行 8天7夜 多人協作旅遊 App",
    "target_dates": "2026-07-24 to 2026-07-31",
    "platform": "Flutter (iOS & Android)",
    "backend": "Firebase (Auth, Firestore, Storage)",
    "architecture_strategy": "Client-Server, Realtime Sync, Offline-First"
  },
  "default_test_users": [
    { "uid": "Jenny", "email": "jenny@tokyo.app", "role": "admin", "name": "User J" },
    { "uid": "Kiki", "email": "kiki@tokyo.app", "role": "member", "name": "User K" },
    { "uid": "Cindy", "email": "cindy@tokyo.app", "role": "member", "name": "User C" }
  ],
  "data_models": {
    "User": ["id", "name", "avatarUrl"],
    "Trip": ["id", "title", "startDate", "endDate", "members"],
    "DailyItinerary": ["id", "tripId", "date", "dayNumber", "events(TravelEvent)"],
    "Expense": ["id", "tripId", "payerId", "amount", "currency", "exchangeRateAtCreation", "type", "splitAmongIds", "createdAt"],
    "Bookmark": ["id", "tripId", "addedById", "placeName", "googlePlaceId", "category"],
    "Checklist": ["id", "tripId", "title", "type", "assigneeId", "isCompleted"],
    "Voucher": ["id", "tripId", "title", "fileType", "localStoragePath", "cloudUrl"]
  },
  "modules_and_ac": {
    "Module_A_Auth": {
      "feature": "使用者登入與身分驗證",
      "ac": [
        "Email/Password 登入介面，含密碼顯示切換",
        "通訊時按鈕轉為 Loading 狀態並鎖定輸入",
        "錯誤提示 (如密碼錯誤) 與登入狀態本地保留"
      ]
    },
    "Module_B_Itinerary": {
      "feature": "首頁手風琴行程表",
      "ac": [
        "預設展開當前日期面板，支援點擊展開當日時間軸",
        "支援多人即時拖曳排序，Firestore 1秒內同步更新"
      ]
    },
    "Module_C_Expense": {
      "feature": "記帳分帳與快速匯率鍵盤",
      "ac": [
        "自訂數字鍵盤輸入，上方實時預覽日幣轉台幣匯率",
        "區分個人與共同帳目",
        "結算時自動計算多筆代墊抵銷，輸出最少筆數轉帳建議"
      ]
    },
    "Module_D_Bookmark": {
      "feature": "口袋店家與共同收藏",
      "ac": [
        "列表顯示店名與加入者 Avatar",
        "頂部 Filter 可篩選特定成員加入的清單"
      ]
    },
    "Module_E_Checklist": {
      "feature": "行李清單與備忘錄",
      "ac": [
        "區分「我的行李」與「共同清單」",
        "共同清單可指派負責人，完成時顯示刪除線"
      ]
    },
    "Module_F_Voucher": {
      "feature": "重要憑證集中區",
      "ac": [
        "上傳檔案同步儲存於 Local 與 Firebase Storage",
        "無網路狀態需 100% 正常開啟並顯示檔案 (Offline-First)",
        "開啟憑證時自動調高螢幕亮度以利掃描"
      ]
    }
  },
  "frontend_directives": {
    "state_management": "Riverpod or Provider",
    "local_database": "sqflite or hive",
    "ui_components": "Extract Accordion, Custom NumPad, Avatar Group as StatelessWidget"
  }
}