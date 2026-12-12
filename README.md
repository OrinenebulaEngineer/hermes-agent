# Hermes Agent — Gateway Management Cheat Sheet

## 1. Gateway Management

```bash
# نصب سرویس
hermes gateway install

# توقف سرویس
hermes gateway stop

# حذف سرویس
hermes gateway uninstall
```

## 2. Multiplexing

```bash
# مهاجرت به Gateway مشترک
hermes gateway migrate --multiplex
```

## 3. Standalone Gateway

```yaml
gateway:
  standalone: true
```
