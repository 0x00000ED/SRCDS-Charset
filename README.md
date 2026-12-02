# SRCDS Charset

A lightweight Windows batch utility to quickly enable or disable **UTF-8 encoding (`65001`)** and the **Consolas** font for Source Dedicated Server (`srcds.exe` / `srcds_win64.exe`) consoles via the Windows Registry.

Fixes broken Cyrillic and other non-ASCII characters (mojibake) in the SRCDS console window without needing third-party wrappers.

## Features
- **Auto-detection:** Automatically detects `srcds.exe` (32-bit), `srcds_win64.exe` (64-bit), or both in the current directory.
- **Bilingual UI:** Automatically switches between **English** and **Russian** based on your Windows display language.
- **Clean Revert:** Completely removes the custom registry entry (`HKCU\Console\...`) when disabled, restoring Windows defaults.
- **Zero Dependencies:** Pure native Windows Batch script.

## Usage
1. Download `srcds-charset.bat`.
2. Place it into your server root folder (next to `srcds.exe` or `srcds_win64.exe`).
3. Run `SRCDS-Charset.bat` and choose an option:
   - **1:** Enable UTF-8 and Consolas font.
   - **2:** Disable UTF-8 and delete the registry entry.
4. Restart your server for changes to take effect.

## How It Works
Windows stores per-executable console settings under `HKEY_CURRENT_USER\Console\`. The script creates a subkey matching the full path of your server executable (replacing `\` with `_`) and sets:
- `CodePage` (`REG_DWORD`) = `65001` (UTF-8)
- `FaceName` (`REG_SZ`) = `Consolas`
