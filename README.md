# Friday Night Funkin' 0.8.6 – DualSense L2/R2 Support

This project adds support for the PlayStation DualSense controller's L2 and R2 triggers to Friday Night Funkin' version 0.8.6.

The patch modifies the game's source code and does not modify the controller's firmware.

## Requirements

- **Windows 10 or Windows 11**
- **[Git for Windows](https://git-scm.com/download/win)**
- **[Haxe](https://haxe.org/download/)**
- **[HMM (Haxe Module Manager)](https://github.com/andywhite37/hmm)**
- **[Visual Studio 2022 or 2026](https://visualstudio.microsoft.com/downloads/)**
  - MSVC v143 C++ x64/x86 Build Tools (14.44)
  - **[Windows 10/11 SDK](https://learn.microsoft.com/en-us/windows/apps/windows-sdk/downloads)**

  *Make sure to select the required MSVC and Windows SDK components in the Visual Studio Installer. In Visual Studio 2026, you may need to find MSVC v143 (14.44) under Individual Components.*

- Several GB of free disk space for installation and compilation.

### HMM and Lime Setup

Open Command Prompt (CMD) and run the following commands:

```bat
haxelib --global install hmm
haxelib --global run hmm setup
haxelib run lime setup
```

You can find more information about [HMM](https://github.com/andywhite37/hmm) and [Lime](https://lime.openfl.org/docs/home/).

## Installation

1. Download the project from GitHub using **Code → Download ZIP**.
2. Extract the ZIP file.
3. Make sure `README.md`, `Install-DualSense.bat`, and `DualSense-L2-R2.patch` are in the same folder.
4. Double-click `Install-DualSense.bat` to start the installation.
5. Do not close the command window until the installation and compilation are complete.

**Installation directory:**

```text
%LOCALAPPDATA%\\FNF086DS
```

**Compiled game location:**

```text
%LOCALAPPDATA%\\FNF086DS\\export\\release\\windows\\bin\\Funkin.exe
```

**Important:** If you move the game to another location, move the entire `bin` folder, not just `Funkin.exe`.

## Using the L2/R2 Triggers

1. Connect your DualSense controller to your PC.
2. Launch the game and open **Options → Controls**.
3. Assign L2 and R2 to the controls you want under the Gamepad bindings.
4. Restart the game and test the triggers.

If your key bindings have been saved successfully, you're ready to play FNF with your controller!

## Troubleshooting

- If an error occurs, check the first actual `ERROR` line in the BAT window.
- If Git, Haxe, or HMM was recently installed, close and reopen any open CMD windows.
- Avoid using long or deeply nested installation paths.
- This patch is designed specifically for a clean **FNF v0.8.6** source code.

## License and Disclaimer

This is an unofficial community-made patch and is not affiliated with the Funkin' Crew.

This repository does not include the full FNF source code, game assets, music, artwork, or precompiled game files.

The game's source code and assets remain subject to their respective license terms.
