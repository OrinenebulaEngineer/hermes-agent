
    
  
#!/usr/bin/env bash
# Hermes Gateway | دستورات ضروری (همه کامنت هستند؛ فقط دستور لازم را کپی کن)

# 1. Profiles
# hermes profile create alice       # ساخت پروفایل
# hermes profile list               # وضعیت پروفایل‌ها
# hermes -p alice chat              # چت مستقیم، بدون Gateway

# 2. Host Gateway (default)
# hermes gateway install            # نصب سرویس مدیریت‌شده
# hermes gateway start              # شروع Gateway مرکزی
# hermes gateway stop               # توقف Gateway مرکزی (سرویس همچنان نصب است)
# hermes gateway uninstall          # حذف سرویس systemd، نه خود Hermes و پروفایل‌ها
# hermes gateway restart            # ری‌استارت Gateway مرکزی و قطع موقت پروفایل‌های مشترک
# hermes gateway status             # وضعیت، PID و آدرس API
# hermes gateway list               # نمایش Gatewayها و پروفایل‌ها
# hermes gateway run                # نصب مستقیم: اجرای دستی در foreground؛ ابتدا سرویس را stop کن
# Ctrl+C                            # توقف اجرای دستی؛ ترمینال در اختیار Gateway است
# --all فقط Host را مدیریت می‌کند، نه Gatewayهای مستقل.

# 3. Multiplexer | یک Gateway برای چند پروفایل
# ~/.hermes/config.yaml (default):
# gateway:
#   multiplex_profiles: true
# unset: فعال‌سازی مشروط به Preflight؛ true صریح: عبور از Preflight.
# false منسوخ است؛ standalone همچنان استثناست.
# hermes gateway migrate --multiplex  # ادغام Gatewayهای مستقل در Host

# 4. Parking | کنترل یک پروفایل تحت Multiplexer
# hermes -p bob gateway stop        # Park؛ ساخت gateway.parked
# hermes -p bob gateway start       # Unpark؛ حذف marker
# hermes -p bob gateway restart     # خواندن مجدد config؛ اگر Parked باشد، Unpark می‌شود
# ~/.hermes/profiles/bob/gateway.parked  # marker بعد از Restart کل Host باقی می‌ماند
# Host هر 30 ثانیه بررسی می‌کند؛ default قابل Park نیست.

# 5. Standalone | Gateway اختصاصی (راهکار موقت)
# ~/.hermes/profiles/alice/config.yaml:
# gateway:
#   standalone: true
# ابتدا بررسی کن Host دیگر به Alice سرویس ندهد: hermes gateway list
# hermes -p alice gateway install   # نصب سرویس مستقل در صورت نیاز
# hermes -p alice gateway start     # اجرای Gateway مستقل
# hermes -p alice gateway stop      # توقف Gateway مستقل، بدون Park
# بازگشت: توقف Gateway مستقل، حذف standalone:true، سپس migrate --multiplex.

# 6. replace / force | فقط برای شرایط خاص
# hermes -p bob gateway run --replace
# replace: جایگزینی کل پردازش سرویس‌دهنده Bob؛ اگر مشترک باشد، بقیه هم قطع می‌شوند.
# hermes -p bob gateway run --force
# force: تلاش برای اجرای پردازش جدا، بدون هماهنگی با Host و بدون Host Lock.
# هیچ‌کدام تضمین اجرا نیستند؛ systemd، PID تکراری یا تداخل پورت ممکن است مانع شوند.
# برای ری‌استارت معمول Bob در Multiplexer: hermes -p bob gateway restart

# 7. systemd | نصب مستقیم (s6 نقش مشابه در Docker دارد)
# systemctl --user start hermes-gateway    # اجرای سرویس در background
# systemctl --user stop hermes-gateway     # توقف سرویس
# systemctl --user restart hermes-gateway
# systemctl --user status hermes-gateway --no-pager
# systemctl --user enable hermes-gateway   # اجرای خودکار هنگام بوت (با linger)
# systemctl --user disable --now hermes-gateway # توقف و لغو اجرای خودکار؛ نه حذف سرویس
# journalctl --user -u hermes-gateway -f  # لاگ زنده

# 8. API | Open WebUI
# Multiplexer: http://127.0.0.1:8642/p/bob/v1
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
# در حالت دوم، خروج Gateway باعث خروج کانتینر می‌شود؛ restart policy داکر مستقل است.
# -d مربوط به اتصال ترمینال Docker است؛ --no-supervise مربوط به نظارت s6 بر Gateway است.
# Dashboard: Volume مشترک + pid: "service:gateway" برای تشخیص وضعیت Gateway.
