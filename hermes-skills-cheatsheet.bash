
    
  
#!/usr/bin/env bash
# Hermes Skills & Curator — مرجع سریع (به‌روزرسانی: 2026-12-13)
# همه دستورات کامنت هستند؛ اجرای این فایل هیچ تغییری ایجاد نمی‌کند.
# NAME, SOURCE, QUERY, SNAPSHOT_ID, ENTRY_ID نمونه‌اند؛ جایگزین شوند.
# منابع رسمی:
# https://hermesagent.com/docs/user-guide/features/curator
# https://hermesagent.com/docs/user-guide/features/skills
# https://hermesagent.com/docs/reference/cli-commands

# --- Skills: جستجو و نصب ---
# hermes skills list                              # فهرست Skillها
# hermes skills list --source hub                 # فقط نصب‌شده‌های Hub
# hermes skills browse                            # مرور مخازن
# hermes skills browse --source official          # Skillهای رسمی اختیاری
# hermes skills search QUERY                      # جستجو
# hermes skills search QUERY --source skills-sh   # جستجو در skills.sh
# hermes skills inspect SOURCE                    # بررسی قبل از نصب
# hermes skills install SOURCE                    # نصب
# hermes skills install SOURCE --force            # عبور از هشدار غیرخطرناک؛ نه dangerous
# hermes skills check                             # بررسی آپدیت Hub
# hermes skills update                            # به‌روزرسانی Skillهای Hub
# hermes skills update NAME                       # به‌روزرسانی یک Skill از Hub
# hermes skills audit                             # اسکن مجدد امنیت Skillهای Hub
# hermes skills uninstall NAME                    # حذف Skill نصب‌شده از Hub
# hermes skills config                            # فعال/غیرفعال‌سازی تعاملی

# --- Skills: مدیریت Bundled و مخازن ---
# hermes skills reset NAME                        # پاک کردن وضعیت user_modified
# hermes skills reset NAME --restore              # هشدار: جایگزینی نسخه محلی با نسخه داخلی
# hermes skills opt-out                           # جلوگیری از نصب خودکار Bundled؛ بدون حذف
# hermes skills opt-out --remove                  # حذف Bundledهای بدون تغییر محلی، با تأیید
# hermes skills opt-in --sync                     # فعال کردن مجدد و همگام‌سازی
# hermes skills snapshot export setup.json        # خروجی تنظیمات Skillها؛ نه بکاپ کامل محتوا
# hermes skills tap list                          # فهرست مخازن سفارشی
# hermes skills tap add OWNER/REPO                # افزودن مخزن
# hermes skills tap remove OWNER/REPO             # حذف مخزن از فهرست

# --- Curator: وضعیت و واگذاری مدیریت ---
# hermes curator status                           # وضعیت، آمار، Pin و Lock
# hermes curator list-unmanaged                   # موارد خارج از مدیریت خودکار
# hermes curator adopt NAME                       # واگذاری مدیریت Skill واجد شرایط
# hermes curator adopt NAME1 NAME2                # واگذاری چند Skill
# hermes curator adopt --all-unmanaged --dry-run  # پیش‌نمایش واگذاری گروهی
# hermes curator adopt --all-unmanaged            # واگذاری گروهی با تأیید
# hermes curator adopt --all-unmanaged --yes      # واگذاری گروهی بدون پرسش تأیید
# adopt ساعت عدم استفاده را ریست نمی‌کند؛ Skill قدیمی ممکن است سریع آرشیو شود.
# hermes curator usage                            # دستور قبلی؛ در مستند رسمی فعلی تأیید نشد؛ help را ببین

# --- Curator: اجرا ---
# hermes curator run --dry-run                    # پیش‌نمایش مطابق کانفیگ فعلی
# hermes curator run                              # اجرای واقعی؛ پیش‌فرض بدون LLM
# hermes curator run --consolidate --dry-run      # پیش‌نمایش ادغام با LLM
# hermes curator run --consolidate                # ادغام و اصلاح واقعی با LLM
# hermes curator run --background                # شروع اجرا در Thread پس‌زمینه طبق مستندات
# hermes curator pause                            # توقف اجراهای خودکار تا Resume
# hermes curator resume                           # ازسرگیری اجراهای Curator

# --- Curator: حفاظت ---
# hermes curator pin NAME                         # محافظت Skill ساخت Agent از آرشیو و حذف توسط Agent؛ ویرایش مجاز
# hermes curator unpin NAME                       # برداشتن Pin
# hermes curator lock NAME                        # جلوگیری از تغییر توسط Agent و آرشیو خودکار
# hermes curator unlock NAME                      # برداشتن Lock
# Lock جایگزین Sandbox یا مجوزهای فایل نیست؛ کاربر همچنان می‌تواند فایل را تغییر دهد.
# Skillهای ارجاع‌شده در Cron (حتی متوقف) از آرشیو خودکار محافظت می‌شوند.

# --- Curator: آرشیو و پاک‌سازی ---
# hermes curator list-archived                    # فهرست آرشیو
# hermes curator archive NAME                    # آرشیو دستی
# hermes curator restore NAME                    # بازگرداندن Skill از آرشیو
# hermes curator prune                           # آرشیو گروهی طبق archive_after_days
# hermes curator prune --days 60                 # آرشیو گروهی Skillهای واجد شرایط با ۶۰ روز عدم استفاده
# hermes curator purge --dry-run                 # پیش‌نمایش پاک‌سازی طبق TTL
# hermes curator purge --days 90 --dry-run       # پیش‌نمایش پاک‌سازی آرشیوهای قدیمی‌تر از ۹۰ روز
# hermes curator purge                           # هشدار: پاک‌سازی صریح آرشیو طبق TTL، با تأیید
# hermes curator purge --days 90                 # هشدار: پاک‌سازی با TTL سفارشی
# purge خودکار نیست؛ TTL پیش‌فرض ۰ است.

# --- Curator: Ledger و بازگشت ---
# hermes curator ledger                          # تاریخچه تغییرات
# hermes curator ledger --skill NAME --limit 50   # تاریخچه یک Skill
# hermes curator ledger --compact                # فشرده‌سازی و نگهداری Ledger
# hermes curator rollback ENTRY_ID               # بازگردانی فقط یک تغییر ثبت‌شده در Ledger
# hermes curator backup                          # Snapshot دستی
# hermes curator backup --reason "before-refactor" # Snapshot با توضیح
# hermes curator rollback --list                 # فهرست Snapshotها
# hermes curator rollback                        # بازیابی آخرین Snapshot، با تأیید
# hermes curator rollback --id SNAPSHOT_ID       # بازیابی Snapshot مشخص
# hermes curator rollback -y                     # هشدار: بازیابی آخرین Snapshot بدون تأیید
# بکاپ خودکار قبل از Consolidation است، نه اجرای پیش‌فرض Prune-only.
# Snapshot فقط درخت Skillهای فعال را پوشش می‌دهد، نه Archive، Ledger یا Hub.

# --- Configuration: مقادیر پیش‌فرض در config.yaml ---
# curator:                         # تنظیمات نگهداری خودکار Skillها
#   enabled: true                  # فعال بودن نگهداری خودکار Skillها
#   interval_hours: 168            # حداقل فاصله از آخرین اجرا: ۷ روز
#   min_idle_hours: 2               # حداقل ۲ ساعت عدم فعالیت Agent برای اجرای خودکار

