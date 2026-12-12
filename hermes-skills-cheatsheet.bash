
    
  
#!/usr/bin/env bash
# Hermes Skills & Curator — مرجع سریع (دستورات کامنت شده‌اند)

# --- Skills ---
# hermes skills list                         # فهرست
# hermes skills search QUERY                 # جستجو
# hermes skills inspect SOURCE               # بررسی قبل از نصب
# hermes skills install SOURCE               # نصب
# hermes skills check                        # بررسی آپدیت
# hermes skills update                       # به‌روزرسانی
# hermes skills audit                        # بررسی امنیت
# hermes skills uninstall NAME               # حذف Skill نصب‌شده

# --- Curator ---
# hermes curator status                      # وضعیت
# hermes curator usage                       # آمار و منشأ Skillها
# hermes curator list-unmanaged              # خارج از مدیریت
# hermes curator adopt NAME                  # واگذاری یک Skill
# hermes curator adopt --all-unmanaged       # واگذاری همه موارد واجد شرایط
# hermes curator run --consolidate --dry-run  # پیش‌نمایش LLM
# hermes curator run --consolidate           # مرتب‌سازی واقعی با LLM
# hermes curator pin NAME                    # محافظت
# hermes curator unpin NAME                  # رفع محافظت
# hermes curator ledger                      # تاریخچه تغییرات
# hermes curator backup                      # بکاپ دستی
# hermes curator rollback --list              # فهرست Snapshotها
# hermes curator rollback                    # بازیابی آخرین Snapshot

# --- Paths (پیش‌فرض) ---
# ~/.hermes/config.yaml                      # تنظیمات و مدل‌ها
# ~/.hermes/skills/                          # کتابخانه و فایل‌های SKILL.md
# ~/.hermes/skills/.usage.json                # منشأ مدیریتی و آمار (نه نام LLM)
# ~/.hermes/skills/.bundled_manifest          # متادیتای Skillهای داخلی
# ~/.hermes/skills/.curator_ledger.jsonl       # تاریخچه تغییرات
# ~/.hermes/skills/.curator_backups/           # Snapshotها
# ~/.hermes/.curator_backups/blobs/            # نسخه محتوای فایل‌ها
# ~/.hermes/skills/.archive/                  # آرشیو
# ~/.hermes/logs/curator/                     # REPORT.md و run.json

# --- بررسی سریع ---
# jq . ~/.hermes/skills/.usage.json
# ls -lt ~/.hermes/skills/.curator_backups/
# cat "$(ls -td ~/.hermes/logs/curator/*/ | head -n 1)REPORT.md"
# hermes curator --help                      # بررسی سازگاری نسخه نصب‌شده


https://hermes-agent.lzw.me/docs/en/user-guide/features/curator
https://hermes-agent.lzw.me/docs/en/user-guide/features/skills
