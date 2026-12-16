<div align="center">

<img src="assets/banner.png" alt="RedLinePanel — 3X-UI reseller management" width="100%" />

# 🔴 RedLinePanel

**3X-UI Reseller Management | نصب و مدیریت پنل نمایندگی سنایی**

![Linux](https://img.shields.io/badge/Linux-22.04%20%2F%2024.04-E95420?style=for-the-badge&logo=ubuntu&logoColor=white)
![Architecture](https://img.shields.io/badge/Architecture-AMD64%20%7C%20ARM64-30363d?style=for-the-badge)
![Core](https://img.shields.io/badge/Core-2.13.0-e53935?style=for-the-badge)
![Status](https://img.shields.io/badge/Status-Testing-eab308?style=for-the-badge)

[![Telegram](https://img.shields.io/badge/Telegram-%40RedLineVpn-229ED9?style=for-the-badge&logo=telegram&logoColor=white)](https://t.me/RedLineVpn)
[![Support](https://img.shields.io/badge/Support-GitHub%20Issues-e53935?style=for-the-badge&logo=github&logoColor=white)](https://github.com/CeoRedLine/RedLinePanel/issues/new)
[![GitHub](https://img.shields.io/badge/Project-GitHub-181717?style=for-the-badge&logo=github&logoColor=white)](https://github.com/CeoRedLine/RedLinePanel)

[نصب سریع](#installation) • [مدیریت](#management) • [حذف](#uninstall) • [پشتیبانی](#support) • [راهنمای کامل فارسی](README-fa.md)

</div>

---

## ✨ معرفی و امکانات

RedLinePanel یک نصب‌کننده و منوی مدیریتی سفارشی برای هسته پنل نمایندگی 3X-UI است. هدف پروژه، نصب و مدیریت ساده‌تر در سرور لینوکس با ترمینال رنگی و برند اختصاصی است؛ هسته اجرایی اصلی بدون تغییر باقی مانده است.

| قابلیت | توضیحات |
| --- | --- |
| 🎨 ترمینال اختصاصی | بنر RedLinePanel، مراحل نصب رنگی و منوی تعاملی |
| 🔌 اتصال به 3X-UI | تنظیم اتصال از طریق توکن API پنل اصلی |
| 🌐 دامنه اختصاصی | تنظیم دامنه پنل نمایندگی و ساب‌اسکریپشن |
| 🔐 SSL | دریافت اختیاری گواهی Let's Encrypt یا استفاده از گواهی موجود |
| ⚙️ مدیریت سرویس | بررسی اتصال، تنظیمات، ری‌استارت، وضعیت و لاگ‌ها |
| 🗑️ حذف پنل | حذف تعاملی با امکان نگهداری اطلاعات (در نسخه دارای Uninstall) |
| 🖥️ معماری | پشتیبانی از AMD64 و ARM64 |

طبق مستندات هسته، امکانات نمایندگی، مدیریت اعتبار، ربات‌های فروش تلگرام و API سازگار با سنایی نیز وجود دارند. این امکانات به‌صورت مستقل تست نشده‌اند؛ جزئیات در [راهنمای کامل فارسی](README-fa.md) آمده است.

<a name="installation"></a>

## 🚀 نصب سریع روی سرور

### پیش‌نیازها

- Ubuntu 22.04 یا 24.04 با systemd، دسترسی root و معماری AMD64 یا ARM64
- `curl`، `tar`، `python3`، `iproute2`، `coreutils`؛ برای SSL خودکار `socat` نیز لازم است.
- پنل 3X-UI فعال و توکن API معتبر (Settings → Security → API Token)
- دامنه پنل نمایندگی و دامنه اشتراک، با رکورد DNS صحیح

اگر ابزارهای پایه نصب نیستند، روی Ubuntu با دسترسی root اجرا کنید:

```bash
apt-get update && apt-get install -y curl tar python3 iproute2 coreutils socat
```

### نصب مستقیم از GitHub

پس از آپلود کامل پروژه در شاخه `main` مخزن عمومی، وارد SSH سرور شوید و با کاربر root دستور زیر را اجرا کنید:

```bash
curl -fsSL https://github.com/CeoRedLine/RedLinePanel/archive/refs/heads/main.tar.gz -o RedLinePanel.tar.gz && tar xzf RedLinePanel.tar.gz && cd RedLinePanel-main && bash install.sh
```

<details>
<summary>روش جایگزین با Git</summary>

```bash
git clone https://github.com/CeoRedLine/RedLinePanel.git && cd RedLinePanel && sudo bash install.sh
```

</details>

> قبل از اجرا، محتوای اسکریپت و فایل‌های اجرایی را بررسی کنید. روی سرور آزمایشی شروع کنید و پیش از ارتقا از اطلاعات موجود نسخه پشتیبان بگیرید. دانلود تنها `install.sh` کافی نیست؛ فایل‌های اجرایی و `SHA256SUMS` هم لازم‌اند.

<img src="assets/install-workflow.png" alt="Illustrated seven installation stages from install.sh" width="100%" />

*تصویر راهنمای مراحل نصب، بر اساس اسکریپت واقعی؛ نه اسکرین‌شات نصب موفق روی سرور.*

## 🌐 تنظیم دامنه و SSL

<img src="assets/domains.png" alt="Diagram of panel and subscription domains connecting to RedLinePanel and existing 3X-UI" width="100%" />

در Cloudflare یا سرویس DNS خود، رکوردهای A زیر را بسازید و IP سرور RedLinePanel را وارد کنید. دامنه‌ها صرفاً نمونه هستند.

| نوع | نام نمونه | مقصد | Proxy |
| --- | --- | --- | --- |
| A | `panel.example.com` | IP سرور نمایندگی | DNS only |
| A | `sub.example.com` | IP سرور نمایندگی | DNS only |

برای دریافت SSL خودکار، پورت 80 باید آزاد و قابل دسترسی باشد. در صورت داشتن گواهی، مسیر واقعی fullchain و private key مربوط به دامنه‌های جدید را وارد کنید. در غیر این صورت، فیلدهای گواهی را خالی بگذارید و در مرحله دریافت Let's Encrypt پاسخ `y` بدهید. گواهی باید نام‌های مورد استفاده را پوشش دهد.

آدرس نمونه پنل پس از نصب موفق: `https://panel.example.com:9443`

> اگر HTTPS فعال نشده، اطلاعات ورود را از طریق HTTP وارد نکنید و پنل را در اینترنت منتشر نکنید.

<a name="management"></a>

## 🖥️ منوی مدیریت و دستورات

```bash
redlinepanel
```

<img src="assets/terminal-menu.png" alt="Captured management menu output including option 6 Uninstall" width="100%" />

*پیش‌نمایش بازسازی‌شده از خروجی واقعی اسکریپت منوی جدید؛ گزینه ۶ نیازمند نسخه دارای Uninstall است.*

| دستور | کاربرد |
| --- | --- |
| `redlinepanel` | باز کردن منوی مدیریت |
| `redlinepanel check` | تست اتصال به 3X-UI |
| `redlinepanel setup` | ویرایش تنظیمات؛ سپس restart |
| `redlinepanel restart` | راه‌اندازی مجدد سرویس |
| `redlinepanel status` | وضعیت سرویس |
| `redlinepanel logs` | مشاهده لاگ‌های زنده |
| `redlinepanel reset-2fa` | بازنشانی ورود دومرحله‌ای مدیر |
| `redlinepanel uninstall` | حذف پنل در نسخه دارای این گزینه |

برای غیرفعال کردن رنگ ترمینال: `NO_COLOR=1 redlinepanel`

<a name="uninstall"></a>

## 🗑️ حذف RedLinePanel

اگر فایل مدیریتی جدید را نصب کرده‌اید، گزینه **6** منو یا دستور زیر را اجرا کنید:

```bash
redlinepanel uninstall
```

برای شروع حذف باید `UNINSTALL` را وارد کنید. تنظیمات، داده‌ها و گواهی‌های محلی به‌صورت پیش‌فرض حفظ می‌شوند. اگر نگهداری داده را رد کنید، حذف دائمی نیازمند تأیید جداگانه با `DELETE-DATA` است. این عملیات برای سرویس نمایندگی `rpanel.service` طراحی شده است، نه سرویس اصلی 3X-UI. گواهی‌های خارج از مسیر نصب و قوانین فایروال تغییر نمی‌کنند. قبل از حذف، پشتیبان بگیرید؛ حذف واقعی روی سرور هنوز مستقلاً تست نشده است.

## 🔧 رفع مشکلات متداول

| مشکل | اقدام پیشنهادی |
| --- | --- |
| پنل باز نمی‌شود | `redlinepanel status` و `redlinepanel logs`؛ بررسی DNS و پورت |
| خطای اتصال به 3X-UI | `redlinepanel check`؛ بررسی آدرس و توکن API |
| خطای SSL | بررسی DNS only، دسترسی پورت 80 و دامنه‌های گواهی |
| تغییر تنظیمات اعمال نشده | `redlinepanel restart` |
| گزینه حذف دیده نمی‌شود | فایل مدیریتی دارای Uninstall را در مخزن و سرور به‌روز کنید |

<a name="support"></a>

## 💬 پشتیبانی، سؤال و گزارش خطا

<div align="center">

[![Ask a question](https://img.shields.io/badge/ASK%20A%20QUESTION-GitHub%20Issues-e53935?style=for-the-badge&logo=github&logoColor=white)](https://github.com/CeoRedLine/RedLinePanel/issues/new)
[![Telegram channel](https://img.shields.io/badge/TELEGRAM-RedLineVpn-229ED9?style=for-the-badge&logo=telegram&logoColor=white)](https://t.me/RedLineVpn)

</div>

- [ثبت سؤال، گزارش خطا یا پیشنهاد قابلیت](https://github.com/mani1234mk/RedLinePanel/issues/new)
- [مشاهده سؤال‌ها و گزارش‌های قبلی](https://github.com/mani1234mk/RedLinePanel/issues)
- [کانال رسمی تلگرام @RedLineVpn](https://t.me/RedLineVpn)

در گزارش خطا، نسخه Ubuntu، معماری سرور، مرحله‌ای که خطا رخ داده و متن خطای بدون اطلاعات محرمانه را بنویسید. **رمز عبور، توکن API، کلید SSL و اطلاعات مشتریان را منتشر نکنید.**

## 🇬🇧 English quick overview

RedLinePanel provides a branded Bash installer and management wrapper for the supplied 3X-UI reseller binaries. It supports Linux AMD64/ARM64, configurable panel and subscription domains, optional TLS, systemd management and an interactive uninstall option in the updated wrapper. Follow the installation command above and run `redlinepanel` to open the menu. For questions, use [GitHub Issues](https://github.com/mani1234mk/RedLinePanel/issues/new).

## ⚠️ شفافیت و وضعیت پروژه

- هسته اجرایی اصلی دست‌نخورده است و سورس آن در بسته ارائه نشده؛ ظاهر داخلی پنل وب و متن بعضی سؤالات ممکن است نام قبلی را حفظ کنند.
- `SHA256SUMS` برای تشخیص خرابی فایل است، نه تضمین امنیت یا اصالت آن. هسته مستقلاً ممیزی امنیتی نشده است.
- نام سرویس داخلی `rpanel.service` و مسیر `/usr/local/rpanel` برای سازگاری حفظ شده‌اند.
- این پروژه در مرحله تست است. انتشار عمومی فایل‌های اجرایی منوط به داشتن مجوز بازنشر است. هیچ وابستگی رسمی به پروژه اصلی 3X-UI ادعا نمی‌شود.

<div align="center">

---

**REDLINEPANEL · @RedLineVpn**

[GitHub](https://github.com/CeoRedLine/RedLinePanel) · [Telegram](https://t.me/RedLineVpn) · [Support](https://github.com/CeoRedLine/RedLinePanel/issues)

</div>
