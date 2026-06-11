# 🧹 Dell Debloat

A **PowerShell-based Dell bloatware cleanup script** designed for both **enterprise (Intune)** and **manual admin use**.

This script removes unnecessary Dell telemetry and background components while preserving critical functionality.

---

## ✅ What This Script Does

### ❌ Removes (Dell Bloat)
- Dell Analytics  
- Dell Data Manager  
- Dell Instrumentation  
- Dell TechHub  
- DTP SubAgents (telemetry engine)  
- Notification Manager  
- SupportAssist components  

---

### ✅ Keeps (Safe / Required)
- Dell Command Update ✅  
- Dell Core Services ✅  
- Dell Peripheral Manager ✅  
- Firmware + Update Services ✅  

---

## 🧠 Key Design

This script uses a **safe filtering model**:

- ✅ Targets ONLY known Dell bloat patterns  
- ✅ Avoids breaking update functionality  
- ✅ Does NOT remove critical services  
- ✅ Cleans **DTP internal modules safely**  

---

## ⚙️ Requirements

- Windows 10 / Windows 11  
- **Administrator privileges (Required)**  

---

## ▶️ How to Run

### ✅ Manual Execution (Local)

```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force
.\DellDebloat.ps1