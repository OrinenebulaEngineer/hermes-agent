#!/usr/bin/env bash
# Hermes Gateway | دستورات ضروری (همه کامنت هستند؛ فقط دستور لازم را کپی کن)

# 1. Profiles
# hermes profile create alice       # ساخت پروفایل
# hermes profile list               # وضعیت پروفایل‌ها
# hermes -p alice chat              # چت مستقیم، بدون Gateway

# 2. Host Gateway (default)
# hermes gateway install            # نصب سرویس مدیریت‌شده
# hermes gateway start              # شروع Gateway مرکزی توسط Supervisor
# hermes gateway stop               # توقف Gateway مرکزی (سرویس همچنان نصب است)
# hermes gateway uninstall          # حذف سرویس systemd، نه خود Hermes و پروفایل‌ها
# hermes gateway restart            # ری‌استارت Gateway مرکزی و قطع موقت پروفایل‌های مشترک
# hermes gateway status             # وضعیت، PID و آدرس API
# hermes gateway list               # نمایش Gatewayها و پروفایل‌ها
# hermes gateway run                # نصب مستقیم: اجرای دستی در foreground؛ ابتدا سرویس را stop کن
# Ctrl+C                            # توقف اجرای دستی؛ ترمینال در اختیار Gateway است
# --all فقط Host را مدیریت می‌کند، نه Gatewayهای مستقل.
# start: درخواست شروع سرویس از Supervisor یا Unpark کردن پروفایل.
# run: درخواست اجرای مستقیم Gateway؛ ممکن است تحت s6 به Supervisor هدایت شود.

# 3. Multiplexer | یک Gateway برای چند پروفایل
# ~/.hermes/config.yaml (default؛ در Docker: /opt/data/config.yaml):
# gateway:
#   multiplex_profiles: true
# unset: فعال‌سازی مشروط به Preflight؛ true صریح: عبور از Preflight.
# false منسوخ است؛ standalone همچنان استثناست.
# hermes gateway migrate --multiplex  # ادغام Gatewayهای مستقل واجد شرایط در Host

# 4. Parking | کنترل یک پروفایل تحت Multiplexer
# hermes -p bob gateway stop        # Park؛ ساخت gateway.parked
# hermes -p bob gateway start       # Unpark؛ حذف marker
# hermes -p bob gateway restart     # خواندن مجدد config؛ اگر Parked باشد، Unpark می‌شود
# ~/.hermes/profiles/bob/gateway.parked  # marker بعد از Restart کل Host باقی می‌ماند
# Docker: /opt/data/profiles/bob/gateway.parked
# Host هر 30 ثانیه بررسی می‌کند؛ default قابل Park نیست.

# 5. Standalone | Gateway اختصاصی (راهکار موقت)
# ~/.hermes/profiles/alice/config.yaml (در Docker: /opt/data/profiles/alice/config.yaml):
# gateway:
#   standalone: true
# ابتدا بررسی کن Host دیگر به Alice سرویس ندهد: hermes gateway list
# hermes -p alice gateway install   # نصب سرویس مستقل در صورت نیاز
# hermes -p alice gateway start     # اجرای Gateway مستقل
# hermes -p alice gateway stop      # توقف Gateway مستقل، بدون Park
# بازگشت: توقف Gateway مستقل، حذف standalone: true، سپس migrate --multiplex در صورت نیاز.

# 6. replace / force | فقط برای شرایط خاص
# hermes -p bob gateway run --replace
# replace: جایگزینی کل پردازش سرویس‌دهنده Bob؛ اگر مشترک باشد، بقیه هم قطع می‌شوند.
# hermes -p bob gateway run --force
# force: تلاش برای اجرای پردازش جدا، بدون هماهنگی با Host و بدون Host Lock.
# هیچ‌کدام تضمین اجرا نیستند؛ systemd، PID تکراری یا تداخل پورت ممکن است مانع شوند.
# برای ری‌استارت معمول Bob در Multiplexer از دستور restart اختصاصی بخش 4 استفاده کن.

# 7. systemd | نصب مستقیم (s6 نقش مشابه در Docker دارد)
# systemctl --user start hermes-gateway    # اجرای سرویس در background
# systemctl --user stop hermes-gateway     # توقف سرویس
# systemctl --user restart hermes-gateway # ری‌استارت سرویس
# systemctl --user status hermes-gateway --no-pager # وضعیت سرویس
# systemctl --user enable hermes-gateway   # اجرای خودکار هنگام بوت (با linger)
# systemctl --user disable --now hermes-gateway # توقف و لغو اجرای خودکار؛ نه حذف سرویس
# journalctl --user -u hermes-gateway -f  # لاگ زنده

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

# 17. Hot-serving | مدیریت پروفایل‌ها بدون Restart

# hermes profile rename alice research  # تغییر نام پروفایل
# hermes profile delete research        # حذف پروفایل و اطلاعات آن (مخرب)

# ساخت، حذف و تغییر نام پروفایل بدون Restart کل Multiplexer انجام می‌شود.
# Control Socket: اطلاع‌رسانی فوری تغییرات به Gateway.
# Rescan: بررسی مجدد profiles/ هر 30 ثانیه به‌عنوان مکانیزم پشتیبان.
# Tombstone: جلوگیری از ایجاد مجدد پروفایل حذف‌شده توسط Cron یا Adapter.
# gateway.lock: رزرو پروفایل جدید توسط Multiplexer.
# اگر state.db قابل باز شدن نباشد، پروفایل سرویس‌دهی نمی‌شود.
# gateway.multiplex_profile_allowlist منسوخ شده است.


# 18. Profile Routes | مسیریابی چند Agent با یک Bot مشترک

# Multiplexer: یک Gateway Process برای چند Agent.
# Profile Routes: یک Bot مشترک برای چند Agent.
# Hot-serving: اضافه و حذف Agent بدون Restart.
#
# سه روش انتخاب Agent:
# 1. Credential-based: براساس Bot Token اختصاصی.
# 2. URL-based: براساس /p/<profile>/v1
# 3. Profile Routes: براساس شناسه کاربر، گروه، کانال یا Thread.
#
# تنظیمات در config.yaml پروفایل default:
# Native: ~/.hermes/config.yaml
# Docker: /opt/data/config.yaml

# gateway:
#   multiplex_profiles: true
#   profile_routes:
#
#     - name: grafana-admin
#       platform: telegram
#       user_id: "111"
#       profile: grafana-custom
#
#     - name: grafana-docs-group
#       platform: telegram
#       chat_id: "-100123"
#       profile: grafana-doc
#
#     - name: fallback
#       platform: telegram
#       profile: bob

# user_id: شناسه فرستنده پیام.
# chat_id: شناسه گروه، کانال یا مکالمه.
# thread_id: شناسه Thread یا Topic.
# guild_id: شناسه سرور یا Workspace (مثلاً Discord).
# platform: پلتفرم ارتباطی.
# profile: Agent مقصد.
# bot_profile: پروفایل مالک Bot دریافت‌کننده پیام.
#
# شناسه کاربران و گروه‌ها توسط پلتفرم ارتباطی ایجاد می‌شوند، نه Hermes.
# اعداد مثال بالا فرضی هستند.


# 18.1. Routing Priority | اولویت مسیریابی

# Specificity Score:
# user_id   = 16
# thread_id = 8
# chat_id   = 4
# guild_id  = 2
# platform  = 0

# مثال:
# user_id + chat_id             = 20
# user_id                       = 16
# thread_id + chat_id + guild_id = 14
# chat_id + guild_id            = 6
# chat_id                       = 4
# platform                      = 0 (Catch-all)

# تمام شرط‌های یک Route باید برقرار باشند (AND).
# مجموع امتیاز بالاتر = اولویت بیشتر.
# امتیاز برابر = انتخاب اولین Route در YAML.
# مسیریابی براساس Metadata پیام است، نه تحلیل محتوای پیام توسط LLM.
# بدون Route مطابق: انتخاب default یا Agent فعال.
# Route مطابق با Agent ناموجود: رد درخواست، بدون بازگشت به default.
# user_id خالی یا null: Route نامعتبر.
# بدون Multiplexer، profile_routes نادیده گرفته می‌شود.


# 18.2. bot_profile | مسیریابی Bot اختصاصی یک پروفایل

# به‌صورت پیش‌فرض Routeها روی Bot متعلق به default اعمال می‌شوند.
# با bot_profile می‌توان پیام Bot یک Agent دیگر را مسیریابی کرد.

# gateway:
#   profile_routes:
#     - name: bob-private-chat
#       platform: telegram
#       bot_profile: bob
#       user_id: "111"
#       profile: grafana-custom

# Bot دریافت‌کننده: bob
# Agent اجراکننده: grafana-custom


# 18.3. Authentication / Authorization / Routing

# Authentication: تشخیص هویت کاربر.
# Authorization: بررسی مجاز بودن کاربر.
# Routing: انتخاب Agent مقصد.
#
# Profile Routes جایگزین Authorization نیست.
# Allowlist توسط Agent مالک Bot دریافت‌کننده بررسی می‌شود.
# Agent مقصد نیازی به تکرار Allowlist مربوط به Shared Bot ندارد.
# Catch-all: هدایت کاربران مجاز باقی‌مانده به Agent محدودتر.
# user_id فقط در صورت احراز هویت فرستنده توسط Adapter قابل اعتماد است.
# برای شناسه‌های محلی مانند Slack، user_id را با guild_id ترکیب کن.


# 19. Shared Bot | محدودیت Cron و ارسال پیام

# Route Type          | Inbound | Cron Delivery
# ------------------------------------------------
# chat_id             | YES     | YES
# thread_id           | YES     | YES
# guild_id + chat_id  | YES     | YES
# guild_id            | YES     | NO
# user_id             | YES     | NO
# user_id Telegram DM | YES     | YES (استثنا)
# Unrouted target     | Default | NO (برای Agent فرعی)

# Cron فرستنده احرازشده ندارد؛ بنابراین user_id معمولاً کافی نیست.
# ارسال Cron از Shared Bot فقط به مقصد اختصاص‌یافته به Agent مجاز است.
# send_message در جریان Turn می‌تواند به مکالمه ورودی همان Turn پاسخ دهد.
# ارسال به سایر Chatها و Threadها تابع Routeهای تعریف‌شده است.
# Webhook Delivery استثنای مکالمه جاری را ندارد.
# Agent فرعی بدون Bot اختصاصی می‌تواند از Shared Bot استفاده کند.
# Bot Token مشترک را در .env چند پروفایل تکرار نکن.
# Token تکراری باعث duplicate_credential و غیرفعال شدن Adapter می‌شود.
#
# WhatsApp: شماره تلفن، JID و LID پس از نگاشت هویت معادل هستند.
# Discord: از Routeهای متناقض بین Thread و Parent Channel اجتناب کن.
#
# وضعیت آزمایش در Docker:
# Hot-serving / Profile Routes / Shared Bot: NOT VERIFIED
# مطالب این بخش براساس مستندات رسمی Hermes هستند.

# 20. Profile Alias | میانبر دستورات پروفایل

# bob gateway status                 # معادل hermes -p bob gateway status
# bob gateway start                  # معادل hermes -p bob gateway start
# command -v bob                     # بررسی وجود Alias در PATH
#
# Alias رفتار Gateway را تغییر نمی‌دهد.
# اگر Alias در PATH نبود، از hermes -p bob استفاده کن.
# برای default از hermes gateway <action> استفاده کن.


# 21. Service Files | محل ثبت سرویس‌ها

# Linux / systemd:
# ~/.config/systemd/user/hermes-gateway.service
# ~/.config/systemd/user/hermes-gateway-bob.service

# macOS / launchd:
# ~/Library/LaunchAgents/ai.hermes.gateway.plist
# ~/Library/LaunchAgents/ai.hermes.gateway-bob.plist

# Docker / s6:
# /run/hermes-service/gateway-default/
# /run/hermes-service/gateway-bob/

# وجود Service File یا Service Slot به معنی اجرای Gateway نیست.


# 22. Bulk Gateway Management | مدیریت دسته‌جمعی

# hermes-gateways: یک Shell Wrapper پیشنهادی در مستندات است.
# دستور داخلی Hermes نیست و باید توسط کاربر ساخته شود.
# مسیر پیشنهادی: ~/.local/bin/hermes-gateways
# فقط برای معماری Gatewayهای مستقل کاربرد دارد.
# فهرست پروفایل‌ها در Wrapper به‌صورت دستی تعریف می‌شود.
# در Multiplexer نیازی به Wrapper و حلقه روی پروفایل‌ها نیست.
# Gateway مرکزی را با start / stop / restart مدیریت کن.

# 23. Viewing Logs | مشاهده لاگ‌های مستقل پروفایل‌ها

# hermes logs -f                       # مشاهده زنده لاگ Default
# hermes -p bob logs -f                # مشاهده زنده لاگ Bob
# hermes logs --help                   # فیلترها، Levelها و خروجی JSON

# Native | نصب مستقیم:
# tail -f ~/.hermes/logs/gateway.log
# tail -f ~/.hermes/logs/gateway.error.log
# tail -f ~/.hermes/profiles/bob/logs/gateway.log
# tail -f ~/.hermes/profiles/bob/logs/gateway.error.log

# Docker:
# tail -f /opt/data/logs/gateway.log
# tail -f /opt/data/logs/gateway.error.log
# tail -f /opt/data/profiles/bob/logs/gateway.log
# tail -f /opt/data/profiles/bob/logs/gateway.error.log

# مشاهده هم‌زمان لاگ تمام پروفایل‌ها:
# tail -f /opt/data/logs/gateway.log /opt/data/profiles/*/logs/gateway.log

# Gateway Process مشترک است؛ Logهای Agentها مستقل هستند.
# Logهای داخلی Hermes با Logهای Supervisor نوع s6 تفاوت دارند.
# Ctrl+C فقط نمایش زنده Log را متوقف می‌کند، نه Gateway.


# 24. Service Discovery | شناسایی سرویس‌های ثبت‌شده

# systemctl --user list-units 'hermes-gateway*'
# Linux: مشاهده Unitهای بارگذاری‌شده Hermes

# systemctl --user list-unit-files 'hermes-gateway*'
# Linux: مشاهده فایل سرویس‌های نصب‌شده

# launchctl list | grep hermes
# macOS: مشاهده PID و Label سرویس‌ها


# 25. Profile Configuration | تنظیمات مستقل Agent

# Native Default: ~/.hermes/
# Native Named:   ~/.hermes/profiles/bob/
# Docker Default: /opt/data/
# Docker Named:   /opt/data/profiles/bob/

# .env         : API Keys، Bot Tokens و Environment
# config.yaml  : Model، Provider، Toolsets و Gateway
# SOUL.md      : Personality و System Prompt

# hermes config                     # مشاهده تنظیمات Default
# hermes -p bob config              # مشاهده تنظیمات Bob
# hermes -p bob config --help       # راهنمای دستورات تنظیمات

# chmod 600 /opt/data/profiles/bob/.env
# محدود کردن دسترسی فایل اعتبارنامه‌ها به مالک فایل

# طبق مستندات ارسالی:
# hermes config set model.model anthropic/claude-sonnet-4
# bob config set model.model openai/gpt-5

# در آزمایش قبلی ما برای مدل vLLM:
# hermes -p bob config set model.default qwen

# نام کلید Model را متناسب با نسخه و ساختار کانفیگ بررسی کن.
# پس از تغییر .env یا config.yaml، Gateway مربوطه را Restart کن.
# فایل‌های .env و اعتبارنامه‌ها را در GitHub قرار نده.

# 26. Host Awake | جلوگیری از Sleep و توقف سرویس پس از Logout

# Linux:
# systemd-inhibit --what=idle:sleep --who=hermes \
#   --why="gateways running" sleep infinity &
# جلوگیری از Sleep تا زمانی که پردازش نگهدارنده فعال است.

# systemd-inhibit --list               # مشاهده Inhibitorهای فعال

# sudo loginctl enable-linger "$USER"  # فعال‌سازی User Manager بدون Login
# loginctl show-user "$USER" -p Linger # بررسی وضعیت Linger
# sudo loginctl disable-linger "$USER" # غیرفعال‌سازی Linger

# Linger مانع Sleep نمی‌شود.
# برای اجرای Gateway پس از Reboot، سرویس باید Enable باشد.

# macOS:
# caffeinate -dis                     # جلوگیری از Sleep
# caffeinate -dis -t 28800            # جلوگیری از Sleep به مدت 8 ساعت
# caffeinate -i -w $(cat ~/.hermes/gateway.pid) &
# جلوگیری از Idle Sleep تا زمان خروج PID مربوطه

# nohup caffeinate -dis >/dev/null 2>&1 &
# disown                              # اجرای مستقل از ترمینال

# pmset -g assertions                 # بررسی Sleep Inhibitorها
# pkill caffeinate                     # توقف تمام پردازش‌های caffeinate

# Docker:
# Sleep سیستم توسط Host OS مدیریت می‌شود.
# s6: بازیابی Gateway پس از Crash.
# Docker Restart Policy: بازیابی کانتینر.
# Detached Mode: ادامه اجرا پس از خروج از ترمینال.


# 27. Token-conflict Safety | جلوگیری از تداخل Bot Token

# هر Adapter مستقل باید اعتبارنامه اختصاصی داشته باشد.
# Standalone: Token تکراری مانع اجرای Gateway دوم می‌شود.
# Multiplexer: فقط Adapter تکراری غیرفعال می‌شود.
# Runtime Error: duplicate_credential
# Shared Bot: فقط یک Token + profile_routes برای چند Agent.

# بررسی محل تعریف Tokenها بدون نمایش مقدار محرمانه:
# grep -H -oE '^(TELEGRAM_BOT_TOKEN|DISCORD_BOT_TOKEN)=' \
#   /opt/data/.env /opt/data/profiles/*/.env

# دستور بالا فقط محل تعریف Token را نشان می‌دهد.
# برای تشخیص تکراری بودن، مقادیر باید به‌صورت امن مقایسه شوند.
# از انتشار Tokenها در Terminal Log یا GitHub خودداری کن.


# 28. Migration | گزینه‌های تکمیلی مهاجرت

# hermes gateway migrate --multiplex --dry-run
# نمایش برنامه مهاجرت و موانع، بدون تغییر سیستم.

# hermes gateway migrate --multiplex -y
# اجرای مهاجرت بدون تأیید تعاملی.

# hermes update
# به‌روزرسانی Hermes و تلاش برای مهاجرت خودکار طبق مستندات.

# Half-migrated: Flag فعال است ولی Gateway مستقل باقی مانده.
# اجرای مجدد Migration می‌تواند مهاجرت ناقص را تکمیل کند.
# gateway.standalone: true توسط Migration محترم شمرده می‌شود.
# دستور معکوس migrate --standalone وجود ندارد.

# 29. Automatic Migration | کنترل مهاجرت خودکار

# hermes config set gateway.auto_multiplex_migration false
# غیرفعال کردن مهاجرت خودکار هنگام Update یا اضافه شدن Agent دوم.

# hermes config set gateway.auto_multiplex_migration true
# فعال‌سازی مجدد مهاجرت خودکار؛ بررسی در Rescan بعدی (حدود 30 ثانیه).

# gateway.multiplex_profiles       : فعال بودن Multiplexer
# gateway.auto_multiplex_migration: اجازه مهاجرت خودکار
# gateway.standalone              : خروج یک پروفایل از Multiplexer

# auto_multiplex_migration:false یک Multiplexer فعال را خاموش نمی‌کند.
# Migration دستی همچنان قابل اجراست.
# /etc/hermes/config.yaml نسبت به کانفیگ Agent اولویت دارد.

# شرایط Automatic Migration هنگام hermes update:
# - حداقل دو Agent
# - وجود Gateway یا سرویس مستقل فرعی
# - Multiplexing غیرفعال
# - مجاز بودن مهاجرت خودکار
# - نبود Blocker یا Boundary


# 30. Migration Boundaries | مرزهای مهاجرت خودکار

# Different UNIX User       : مهاجرت خودکار انجام نمی‌شود.
# Different Service Manager : مهاجرت خودکار انجام نمی‌شود.
# Different Service Scope   : user/system systemd
# Multiple Installed Units  : چند سرویس برای یک Agent
# Unknown Service Owner     : مالک سرویس نامشخص
# External HERMES_HOME      : خارج از profiles/ اصلی

# Boundary: نیازمند تصمیم اپراتور برای Migration دستی.
# Blocker : مانع فنی که باید قبل از Migration برطرف شود.
# Duplicate Bot Token و HTTP Adapter ناسازگار از Blockerها هستند.
# Migration ممکن است OS-level Isolation را با In-process Isolation
# جایگزین کند؛ این تصمیم باید آگاهانه باشد.


# 31. Docker Migration | رفتار s6

# Named Service Slot در Boot کانتینر در حالت Down ثبت می‌شود.
# autostart پروفایل‌های فرعی به Root Slot منتقل می‌شود.
# Slot ثبت‌شده ولی Down مانع Migration نیست.
# Slot فعال فرعی هنگام Migration متوقف می‌شود.

# عملیات داخلی Hermes هنگام Migration:
# s6-svc -d /run/hermes-service/gateway-bob
# ایجاد فایل down برای جلوگیری از اجرای مجدد سرویس مستقل.
# Restart سرویس مرکزی gateway-default.

# دستورات داخلی بالا را برای Migration معمولی دستی اجرا نکن.
# از دستور رسمی hermes gateway migrate --multiplex استفاده کن.
# نبود Root Slot: نیازمند Restart کانتینر.
# Migration معمولی داخل Docker نیازمند Restart کانتینر نیست.


# 32. Migration State | بررسی وضعیت مهاجرت

# jq . /opt/data/gateway_migration.json
# مشاهده اطلاعات وضعیت قبلی Migration در Docker.

# jq . ~/.hermes/gateway_migration.json
# مشاهده اطلاعات Migration در نصب Native.

# gateway_migration.json برای ثبت وضعیت قبلی و بازیابی مهاجرت است.
# served_profiles معیار تأیید سرویس‌دهی موفق Multiplexer است.

# تغییر API پس از Migration:
# Before: http://host:8650/v1
# After:  http://host:8642/p/bob/v1
# API Key بدون تغییر؛ Base URL کلاینت باید اصلاح شود.

# Profile Clone:
# Clone معمولی Bot Token و Allowlist مبدا را کپی نمی‌کند.
# این رفتار از تداخل اعتبارنامه‌ها هنگام Migration جلوگیری می‌کند.
