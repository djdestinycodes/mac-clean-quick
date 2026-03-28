# ⚡ Mac Quick Clean

<div align="center">

![macOS](https://img.shields.io/badge/macOS-13.0+-000000?style=for-the-badge&logo=apple&logoColor=white)
![Shell Script](https://img.shields.io/badge/Shell_Script-Bash-4EAA25?style=for-the-badge&logo=gnu-bash&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green.svg?style=for-the-badge)
![Version](https://img.shields.io/badge/Version-1.0-blue.svg?style=for-the-badge)

*A fast, safe daily cache cleaner for macOS — clears what matters, never touches your passwords or sessions*

[Features](#-features) • [Usage](#-usage) • [What It Cleans](#-what-it-cleans) • [Safety](#-safety) • [Customisation](#-customisation)

</div>

---

## ✨ Features

- 🗂️ **App Cache Clearing**: Clears all app caches in `~/Library/Caches` safely
- 🖥️ **System Cache Clearing**: Clears system-level caches with graceful SIP handling
- 🌐 **DNS Flush**: Flushes DNS cache and restarts mDNSResponder
- 🗑️ **Temp File Cleanup**: Wipes `/private/tmp` and macOS var folder cache tier
- 📦 **npm Cache**: Cleans npm cache if installed
- 🐍 **pip Cache**: Purges pip/pip3 cache if installed
- 🍺 **Homebrew Cache**: Runs `brew cleanup` without triggering auto-updates
- 💾 **Disk Space Report**: Shows before and after available disk space
- 🎨 **Colour Coded Output**: Green for success, yellow for warnings, red for errors
- 🔒 **Safe by Design**: Never touches passwords, cookies, sessions or app data

---

## 🚀 Usage

```bash
# Clone the repo
git clone https://github.com/djdestinycodes/mac-quick-clean.git
cd mac-quick-clean

# Make executable
chmod +x quick_clean.sh

# Run
./quick_clean.sh
```

You'll see a confirmation prompt before anything is deleted. Type `y` to proceed.

---

## 🧹 What It Cleans

| Target | Path | Notes |
|--------|------|-------|
| App Caches | `~/Library/Caches/*` | Per-app cache folders |
| System Caches | `/Library/Caches/*` | System-wide caches |
| Temp Files | `/private/tmp/*` | macOS temp directory |
| Var Cache | `/private/var/folders/*/*/C/*` | macOS per-app temp cache tier |
| DNS Cache | `dscacheutil + mDNSResponder` | Fixes stale DNS lookups |
| npm Cache | `~/.npm` | Node package manager cache |
| pip Cache | `~/Library/Caches/pip` | Python package cache |
| Homebrew Cache | `~/Library/Caches/Homebrew` | Old formula downloads |

---

## 🔒 Safety

This script **never** touches:

| Protected | Path | Why |
|-----------|------|-----|
| 🔑 Keychains | `~/Library/Keychains` | All your saved passwords |
| 🍪 Cookies | Browser profile directories | Login sessions |
| ⚙️ Preferences | `~/Library/Preferences` | App settings |
| 💾 App Support | `~/Library/Application Support` | App data & auth tokens |

### How It Clears Safely
Instead of `find -exec rm`, this script loops each cache directory individually:
```bash
for dir in "$APP_CACHE"/*/; do
  rm -rf "${dir}"* 2>/dev/null
done
```
This clears the **contents** of each folder without deleting the folder itself — so apps don't crash looking for a missing directory.

---

## 📁 Project Structure

```
mac-quick-clean/
├── quick_clean.sh    # Main cleanup script
└── README.md         # This file
```

---

## 🎨 Customisation

**Skip a specific section** — comment out the relevant section in the script:
```bash
# section "5/6  npm Cache"   ← add a # to skip
```

**Add your own cleanup step** — follow the same pattern:
```bash
section "7/6  My Custom Step"
info "Cleaning something..."
rm -rf ~/path/to/clean/* 2>/dev/null \
  && ok "Cleaned!" \
  || warn "Could not clean"
```

---

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## 📝 License

This project is open source, PLEASE HAVE FUN!!!

---

## 👨‍💻 Author

- **Dj Destiny** — [GitHub](https://github.com/djdestinycodes)

---

<div align="center">

**Made with ❤️ by [djdestinycodes](https://github.com/djdestinycodes)**

[⭐ Star this repo](https://github.com/djdestinycodes/mac-quick-clean) • [🐛 Report issues](https://github.com/djdestinycodes/mac-quick-clean/issues) • [💡 Request features](https://github.com/djdestinycodes/mac-quick-clean/issues)

</div>
