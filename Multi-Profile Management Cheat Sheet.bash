
    
  

# 8. API | Open WebUI
# Default: http://127.0.0.1:8642/v1
# Bob:     http://127.0.0.1:8642/p/bob/v1
# Standalone: پورت آزاد جداگانه در صورت فعال بودن API (مثلاً 8650).
# sudo ss -lntp 'sport = :8642'     # بررسی اشغال پورت

# 9. Docker | s6 و foreground/background
# docker compose up                 # Foreground: لاگ‌ها در ترمینال؛ Ctrl+C کانتینرها را متوقف می‌کند
# docker compose up -d              # Background: کانتینرها مستقل از ترمینال اجرا می‌شوند
# docker compose stop               # توقف کانتینرها بدون حذف
# docker compose restart gateway    # ری‌استارت کانتینر Gateway
# docker compose down               # توقف و حذف کانتینرهای Compose (نه داده bind mount)
# docker compose logs -f gateway    # لاگ زنده؛ Ctrl+C فقط نمایش لاگ را قطع می‌کند
# docker exec -it hermes bash       # ورود به کانتینر برای اجرای دستورات Hermes
# docker-compose.yml (دو حالت جایگزین برای command):
# command: ["gateway", "run"]                    # تحت نظارت s6؛ بازیابی خودکار پس از Crash
# command: ["gateway", "run", "--no-supervise"]  # اجرای مستقیم Gateway؛ بدون بازیابی توسط s6
# گزینه --no-supervise و رفتار آن هنوز روی نسخه فعلی ما تأیید نشده؛ قبل از استفاده بررسی شود.
# در صورت پشتیبانی از حالت دوم، خروج Gateway اصلی می‌تواند باعث خروج کانتینر شود؛ restart policy داکر مستقل است.
# -d مربوط به اتصال ترمینال Docker است؛ --no-supervise مربوط به نظارت s6 بر Gateway است.
# Dashboard: Volume مشترک + pid: "service:gateway" برای تشخیص وضعیت Gateway (آزمایش‌شده).

# 10. s6 Supervisor | بررسی سرویس‌ها در Docker
# ls -la /run/hermes-service/           # مشاهده Service Slotهای ثبت‌شده
# ps aux | grep '[s]6'                  # مشاهده پردازش‌های Supervisor
# cat /run/hermes-service/gateway-bob/run # مشاهده دستور واقعی سرویس (مثلاً run --replace)
# Service Slot: تعریف سرویس؛ وجود آن به معنی اجرای Gateway مستقل نیست.
# Service Process: پردازش واقعی Gateway در حال اجرا.
# در Docker ساخت پروفایل می‌تواند Slot را خودکار ثبت کند؛ در Multiplexer فقط Host باید Gateway فعال داشته باشد.
# مسیر /command/s6-svstat هنوز در کانتینر فعلی تأیید نشده است.
# command -v s6-svstat || ls -l /command/s6-svstat # بررسی محل ابزار
# for svc in /run/hermes-service/gateway-*; do
#     echo "=== $(basename "$svc") ==="
#     /command/s6-svstat "$svc"
# done
# بررسی وضعیت Up/Down همه Slotها؛ در صورت تفاوت مسیر، دستور ابزار را اصلاح کن.
# /run/hermes-service/gateway-bob/down  # جلوگیری از شروع خودکار Gateway مستقل توسط s6
# down با gateway.parked فرق دارد: اولی مربوط به Supervisor، دومی مربوط به سرویس‌دهی Multiplexer است.

# 11. Troubleshooting | عیب‌یابی Gateway
# hermes doctor                        # بررسی سلامت و مشکلات Hermes
# hermes --version                     # مشاهده نسخه نصب‌شده
# ps -eo pid,ppid,user,stat,args | grep '[g]ateway run' # پردازش‌های واقعی Gateway و والد آن‌ها
# jq . /opt/data/gateway_state.json   # وضعیت Runtime مربوط به Multiplexer
# jq '.served_profiles' /opt/data/gateway_state.json # پروفایل‌های تحت سرویس Gateway مرکزی
# tail -n 100 /opt/data/logs/gateways/default/current # لاگ سرویس مرکزی s6، در صورت وجود
# tail -n 100 /opt/data/logs/gateways/bob/current # لاگ سرویس مستقل Bob، در صورت وجود
# gateway_replace_ownership_unproven: مالکیت پردازش موردنظر برای Replace اثبات نشده است.

# 12. Cron | بررسی Scheduler هر پروفایل
# hermes -p bob cron status            # وضعیت Scheduler، Host PID و Heartbeat
# hermes -p bob cron list              # وظایف زمان‌بندی‌شده Bob
# Running بودن Gateway لزوماً به معنی سالم بودن Cron نیست.

# 13. Shared API | احراز هویت مستقل (مسیرهای API در بخش 8)
# /opt/data/.env                       # API_SERVER_KEY پروفایل default
# /opt/data/profiles/bob/.env          # API_SERVER_KEY پروفایل Bob
# HTTP Listener مشترک است؛ API Key هر پروفایل مستقل است.
# نبود API Key در پروفایل فرعی باعث رد درخواست می‌شود (Fail-Closed).
# API Server مستقل را برای پروفایل Multiplexed فعال نکن.
# read -rsp 'Bob API key: ' BOB_API_KEY; echo # دریافت کلید بدون نمایش در ترمینال
# curl -sS -w '\nHTTP %{http_code}\n' http://127.0.0.1:8642/p/bob/v1/models \
#     -H "Authorization: Bearer ${BOB_API_KEY}"
# آزمایش API پروفایل Bob با کلید اختصاصی آن
# unset BOB_API_KEY                    # حذف متغیر موقت از Shell
# curl -s 'http://127.0.0.1:9119/api/status?profile=bob' \
#     | jq '.gateway_shared_with'
# مشاهده پروفایل‌های دارای Gateway مشترک از طریق Dashboard

# 14. Webhooks | مسیریابی در Multiplexer
# hermes webhook ls                    # مشاهده Webhook Subscriptionها
# hermes webhook subscribe NAME --route-profile bob # ثبت Webhook برای Bob در Gateway مرکزی
# http://host:8642/p/bob/webhooks/NAME
# از --route-profile استفاده کن، نه -p bob.

# 15. Streaming | تنظیمات مستقل پاسخ
# hermes -p bob config set streaming.enabled true # فعال‌سازی Streaming اختصاصی Bob
# تنظیمات Streaming هنگام شروع Gateway بارگذاری می‌شوند.

# 16. Docker | نتایج آزمایش‌های عملی
# Multiplexer                          : OK
# Automatic s6 Service Slot            : OK
# Migration --multiplex                : OK (ادغام پنج پروفایل با PID مشترک)
# install --force (independent gateway): FAILED (پردازش مستقل ایجاد نشد)
# start --force alongside Multiplexer  : FAILED (Host از سرویس خارج شد)
# run --force alongside Multiplexer    : NOT VERIFIED (اجرای پایدار تأیید نشد)
# run --replace without disruption     : FAILED (سرویس سایر پروفایل‌ها قطع شد)
# start --all (all independent gateways): NOT SUPPORTED (فقط مدیریت Host)
# این نتایج محدود به نسخه Docker آزمایش‌شده هستند؛ موارد تأییدنشده را ناممکن فرض نکن.
# در صورت خرابی معماری مشترک، Migration بخش 3 را بررسی کن.
# Migration ممکن است Gatewayهای مستقل را متوقف و Host را ری‌استارت کند؛ قبل از تأیید، Plan را بخوان.

