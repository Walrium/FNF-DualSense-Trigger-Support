# Friday Night Funkin' 0.8.6 – DualSense L2/R2 Trigger Support

An unofficial Windows source patch that adds analog PlayStation DualSense L2/R2 support to Friday Night Funkin' **v0.8.6**.

The project provides a patch and an installer script. It does **not** redistribute Friday Night Funkin', its game assets, artwork, music, or a prebuilt executable. The installer downloads the official source and its required Git submodules directly to the user's computer, applies the patch, and builds the game locally.

## Features

- Reads DualSense L2 and R2 as analog trigger inputs during gameplay.
- Allows L2/R2 to be assigned in the in-game Controls menu.
- Saves gamepad bindings so they remain after restarting the game.
- Builds the Windows version from the official v0.8.6 source.

## Before you begin

This installer is for **64-bit Windows 10 or Windows 11**. It automates the source download, patch application, Haxe dependency installation, and game build. It does not install system-level development tools for you.

Install these tools first:

1. **Git for Windows** – [Download Git](https://git-scm.com/downloads). Keep the option that makes Git available from the command line.
2. **Haxe** – [Official Haxe downloads](https://haxe.org/download/). Make sure `haxe` and `haxelib` are available in Command Prompt.
3. **HMM (Haxe Module Manager)** – after installing Haxe, open Command Prompt and run:

   ```cmd
   haxelib --global install hmm
   haxelib --global run hmm setup
   ```

   Close and reopen Command Prompt after setup. The `hmm` command must be available.
4. **Visual Studio 2022 or Visual Studio 2026 with the MSVC v143 toolset** – install the C++ build components. In Visual Studio Installer, select **Desktop development with C++**, or make sure these individual components are installed:
   - **MSVC v143 – VS 2022 C++ x64/x86 build tools (v14.44-17.14)**. In Visual Studio 2026, find this under **Individual components** by searching for `14.44`.
   - Windows 10 SDK or Windows 11 SDK.

   [Visual Studio downloads](https://visualstudio.microsoft.com/downloads/)

   The installer looks specifically for the v143 14.44 x64/x86 component. Visual Studio 2026 is supported when that component is installed; the latest v14.5x toolset alone is not a replacement.
5. **Lime setup** – open a new Command Prompt and run this once:

   ```cmd
   haxelib run lime setup
   ```

   Follow any setup prompts for the Windows target.

Also make sure you have a stable internet connection and several gigabytes of free disk space. The Assets and Art submodules are large. A DualSense controller is needed to test the feature, but it is not required just to compile the game.

For the upstream project's full compiling instructions, see the [official v0.8.6 compiling guide](https://github.com/FunkinCrew/Funkin/blob/v0.8.6/docs/COMPILING.md).

## Installation

1. Download this repository using **Code → Download ZIP**, or clone this repository with Git.
2. Extract the downloaded ZIP completely. Keep `README.md`, `Install-DualSense.bat`, and `DualSense-L2-R2.patch` together in the same folder.
3. Double-click `Install-DualSense.bat`. You do not normally need to run it as Administrator.
4. The installer will create a short folder named `FNF086DS` inside your Windows user `%LOCALAPPDATA%` directory (usually `C:\Users\<your-user>\AppData\Local\FNF086DS`). This intentionally keeps deeply nested Haxelib dependency paths short and avoids Windows path-length failures. It will download the official `v0.8.6` source, fetch the Assets and Art submodules at the revisions pinned by that tag, verify the source version, apply the three-file patch, adjust the `hxcpp` reference in the local dependency manifest, install the Haxe dependencies, compile the hxcpp tools, apply the Lime/OpenAL compatibility workaround, rebuild Lime's native library, and build the Windows game.
5. When the installer reports success, launch:

   ```text
   `%LOCALAPPDATA%\FNF086DS\export\release\windows\bin\Funkin.exe`
   ```

   **Keep the entire `bin` folder.** Do not copy or distribute only `Funkin.exe`; the game needs the companion files in that folder.

### Finding and opening the installed files

- Press **Windows + R**, enter `%LOCALAPPDATA%\\FNF086DS`, and press Enter. This opens the installation's main folder in File Explorer. You can also paste that path into File Explorer's address bar.
- The main folder contains the FNF source project, including the `source`, `assets`, and `art` folders, along with `project.hxp` and the local build dependencies.
- To launch the game, open `export\\release\\windows\\bin` and double-click `Funkin.exe`.
- To browse or edit the source code, open the main `FNF086DS` folder in File Explorer and then open the `source` folder. A code editor such as Visual Studio Code can be used to inspect the `.hx` files.

The exact download and disk usage vary with dependency versions and existing caches. The Assets checkout alone is about **1.2 GB** and Art is about **22 MB**; the main source and Haxe dependencies are additional. Reserve several gigabytes of free space.

The first build can take a long time because the native dependencies and game are being compiled. Keep the installer window open until it finishes.

## What the installer checks and changes

- Confirms that Git, Haxe, Haxelib, HMM, Windows PowerShell, and Visual Studio with the MSVC v143 14.44 x64 C++ tools and a Windows SDK are available.
- Clones the official `FunkinCrew/Funkin` repository at the exact `v0.8.6` tag. It does not use a GitHub source ZIP, because the submodules are required.
- Downloads the `assets` and `art` Git submodules at the commits recorded by the official tag.
- Checks that the included `DualSense-L2-R2.patch` contains changes for all three expected source files.
- Runs `git apply --check` before applying the patch.
- Saves copies of the original source files in `.dualsense-backup` before applying the patch.
- Replaces the unavailable `hxcpp` commit pin in the local `hmm.json` with the verified `FunkinCrew/hxcpp` commit `8937d1d0ce3758c73f5783b7c7bdcd04f83399f`, then runs `hmm install`.
- Compiles the hxcpp command-line tools with `haxe compile.hxml`.
- Applies a narrowly targeted compatibility workaround to Lime's OpenAL `alc.cpp`: it replaces the failing `std::ranges::for_each`/views block with equivalent range-based loops before `lime rebuild cpp`.
- Checks that Lime's Windows 64-bit `lime.ndll` and the final `Funkin.exe` were produced.
- Stops if the source tag is wrong, the patch does not match, the expected Lime code block is different, or a required tool is missing.

If the installer is run again, it reuses the source folder. It skips patch application when the complete patch is already present. If you have manually changed one of the patched source files, the installer may stop rather than overwrite your work.

## Files changed by the patch

The patch changes only these source files in the official v0.8.6 checkout:

- `source/funkin/input/PreciseInputManager.hx` – receives analog trigger-axis events and forwards trigger press/release events to gameplay.
- `source/funkin/ui/options/ControlsMenu.hx` – detects L2/R2 while rebinding gamepad controls.
- `source/funkin/save/Save.hx` – flushes saved control settings so gamepad bindings persist after the game closes.

## Troubleshooting

**The installer says Git, Haxe, HMM, or `cl.exe` is missing**

- Recheck the prerequisites above.
- Reopen Command Prompt after installing Git, Haxe, or HMM so that PATH changes are loaded.
- Open Visual Studio Installer and confirm that the VS 2022 v143 C++ tools and a Windows SDK are installed.

**The patch does not match the source**

- Do not apply it to another Funkin version or to an already modified source tree.
- The installer expects the official `v0.8.6` tag and stops if its patch check fails.
- Check that you downloaded the latest files from this repository.

**The Haxe dependency installation or build fails**

- The installer uses `%LOCALAPPDATA%\FNF086DS` as a deliberately short source path. If HMM reports that it cannot create a deeply nested package directory, check that your Windows user can write inside `%LOCALAPPDATA%` and keep the short installation path; do not extract the installer into a deeply nested folder and change the install path back.
- Read the first actual `ERROR` in the installer output; later messages may only be consequences of that error.
- Consult the [official compiling guide](https://github.com/FunkinCrew/Funkin/blob/v0.8.6/docs/COMPILING.md) and [official troubleshooting guide](https://github.com/FunkinCrew/Funkin/blob/v0.8.6/docs/TROUBLESHOOTING.md).
- Missing optional `.env` values for Discord or Newgrounds can produce warnings in a local build. They are not API credentials supplied by this project and are not required for the DualSense patch itself.

**The game builds, but L2/R2 do not respond**

- Connect the DualSense before starting the game.
- Open **Options → Controls**, select the Gamepad device, and assign L2/R2 to the desired note directions.
- Restart the game once after changing the bindings, then test in a song.

When reporting a problem, include the exact error text and your Windows, Haxe, and Visual Studio versions. Do not upload the game's `assets`, `art`, save data, or compiled `bin` folder to an issue.

## Licensing and project status

- The Friday Night Funkin' source code is licensed under **Apache License 2.0**. See the [official v0.8.6 license](https://github.com/FunkinCrew/Funkin/blob/v0.8.6/LICENSE.md).
- The game's Assets and Art repositories contain proprietary creative content. Their licenses state that the content may not be publicly redistributed by third parties. The installer fetches those submodules directly from the official repositories for local use; this project does not host or mirror them. See the [Assets license](https://github.com/FunkinCrew/funkin.assets/blob/9300719cb261d23f72344807055be6d109c9949c/LICENSE.md) and [Art license](https://github.com/FunkinCrew/funkin.art/blob/429ab728b19272dca834c83d97b1646455b22579/LICENSE.md).
- Do not upload or redistribute the downloaded source checkout, the `assets` or `art` folders, or the compiled game directory through this repository.
- This is an unofficial community modification. It is not affiliated with, endorsed by, or supported by The Funkin' Crew Inc. `Friday Night Funkin'` and its logo are trademarks of The Funkin' Crew Inc.

---

# Türkçe

Friday Night Funkin' **0.8.6** için PlayStation DualSense L2/R2 analog tetik desteği ekleyen, Windows odaklı ve resmî olmayan bir kaynak kodu yamasıdır.

Bu GitHub deposu oyunun kendisini, oyun dosyalarını, müzikleri, görselleri veya hazır EXE dosyasını barındırmaz. BAT dosyası resmî FNF kaynak kodunu ve gerekli alt depoları kullanıcının bilgisayarına indirir, yamayı uygular ve oyunu yerel olarak derler.

## Özellikler

- Oyun sırasında DualSense L2 ve R2 analog tetiklerini algılar.
- L2/R2 tuşlarının oyun içindeki Controls menüsünden atanmasını sağlar.
- Gamepad tuş atamalarını oyunu kapatıp açtıktan sonra da korur.
- Resmî v0.8.6 kaynak kodundan Windows sürümünü derler.

## Önceden kurulması gerekenler

Bu kurulum **64-bit Windows 10 veya Windows 11** içindir. BAT dosyası kaynak kodunu indirme, yamayı uygulama, Haxe bağımlılıklarını kurma ve derleme işlemlerini otomatikleştirir. Ancak Windows geliştirme araçlarını kendi başına kurmaz.

Önce aşağıdakileri kur:

1. **Git for Windows:** [İndir](https://git-scm.com/downloads). Git'in CMD üzerinden kullanılabilir olmasını sağlayan seçeneği etkin bırak.
2. **Haxe:** [Resmî indirme sayfası](https://haxe.org/download/). `haxe` ve `haxelib` komutları CMD'de çalışmalı.
3. **HMM:** Haxe kurulduktan sonra CMD'yi açıp şu komutları çalıştır:

   ```cmd
   haxelib --global install hmm
   haxelib --global run hmm setup
   ```

   Kurulumdan sonra CMD'yi kapatıp yeniden aç. `hmm` komutu tanınmalı.
4. **Visual Studio 2022 veya MSVC v143 araç setine sahip Visual Studio 2026:** C++ derleme bileşenlerini kur. Visual Studio Installer'da **C++ ile masaüstü geliştirme** iş yükünü seç veya şu bileşenlerin kurulu olduğundan emin ol:
   - **MSVC v143 – VS 2022 C++ x64/x86 derleme araçları (v14.44-17.14)**. Visual Studio 2026 kullanıyorsan **Bağımsız bileşenler** sekmesinde `14.44` arat.
   - Windows 10 SDK veya Windows 11 SDK.

   [Visual Studio indirmeleri](https://visualstudio.microsoft.com/downloads/)

   BAT dosyası özellikle v143 14.44 x64/x86 bileşenini arar. Visual Studio 2026, bu bileşen kuruluysa desteklenir; yalnızca en yeni v14.5x araç seti yeterli değildir.
5. **Lime kurulumu:** CMD'de bir kez şu komutu çalıştır:

   ```cmd
   haxelib run lime setup
   ```

   Windows hedefiyle ilgili kurulum sorularını tamamla.

Ayrıca internet bağlantısı ve birkaç GB boş disk alanı gerekir. Assets ve Art alt depoları büyüktür. Özelliği test etmek için DualSense gerekir; yalnızca derleme yapmak için kolun bağlı olması şart değildir.

Resmî derleme talimatları: [FNF v0.8.6 Compiling Guide](https://github.com/FunkinCrew/Funkin/blob/v0.8.6/docs/COMPILING.md).

## Kurulum

1. Bu depoyu **Code → Download ZIP** ile indir veya Git kullanarak klonla.
2. ZIP dosyasını tamamen ayıkla. `README.md`, `Install-DualSense.bat` ve `DualSense-L2-R2.patch` aynı klasörde kalmalı.
3. `Install-DualSense.bat` dosyasına çift tıkla. Normalde Yönetici olarak çalıştırman gerekmez.
4. BAT dosyası, Haxelib paketlerinin uzun dosya yolu sınırına takılmaması için Windows kullanıcı profilindeki `%LOCALAPPDATA%` klasöründe `FNF086DS` adlı kısa bir klasör oluşturur (genellikle `C:\Users\<kullanıcı>\AppData\Local\FNF086DS`). Resmî `v0.8.6` kaynak kodunu indirir, o sürümün belirlediği Assets ve Art alt depolarını çeker ve sürümü doğrular. Ardından üç dosyalı yamayı uygular, `hmm.json` içindeki sorunlu `hxcpp` commit referansını çalıştığı doğrulanmış `8937d1d0ce3758c73f5783b7c7bdcd04f83399f` commit'iyle değiştirir, Haxe bağımlılıklarını kurar, hxcpp araçlarını derler, Lime/OpenAL uyumluluk düzeltmesini uygular, Lime'ı yeniden derler ve Windows sürümünü oluşturur.
5. İşlem başarılı olduğunda oyunu şu konumdan açabilirsin:

   ```text
   `%LOCALAPPDATA%\FNF086DS\export\release\windows\bin\Funkin.exe`
   ```

   **`bin` klasörünün tamamını sakla.** Yalnızca `Funkin.exe` dosyasını kopyalama; oyun diğer yardımcı dosyalara da ihtiyaç duyar.

### İndirilen dosyaları bulma ve açma

- **Windows + R** tuşlarına bas, `%LOCALAPPDATA%\\FNF086DS` yaz ve Enter'a bas. Böylece kurulumun ana klasörü Dosya Gezgini'nde açılır. Aynı yolu Dosya Gezgini'nin adres çubuğuna da yapıştırabilirsin.
- Ana klasörde FNF kaynak projesi bulunur: `source`, `assets`, `art` klasörleri, `project.hxp` dosyası ve yerel derleme bağımlılıkları.
- Oyunu açmak için `export\\release\\windows\\bin` klasörüne girip `Funkin.exe` dosyasına çift tıkla.
- Kaynak kodlarını incelemek veya düzenlemek için ana `FNF086DS` klasörünü aç, ardından `source` klasörüne gir. `.hx` dosyalarını Visual Studio Code gibi bir kod düzenleyiciyle açabilirsin.

İndirilen toplam veri ve diskte kaplanan alan, bağımlılık sürümlerine ve önceden bulunan önbelleklere göre değişir. Yalnızca Assets klasörü yaklaşık **1,2 GB**, Art klasörü yaklaşık **22 MB** boyutundadır; ana kaynak kodu ve Haxe bağımlılıkları bunlara eklenir. Birkaç GB boş alan ayır.

İlk derleme uzun sürebilir. Derleme tamamlanana kadar BAT penceresini kapatma.

## Yamanın değiştirdiği dosyalar

- `source/funkin/input/PreciseInputManager.hx` – analog tetik eksenlerini dinler ve oyun girişlerine dönüştürür.
- `source/funkin/ui/options/ControlsMenu.hx` – gamepad tuş atama ekranında L2/R2 algılar.
- `source/funkin/save/Save.hx` – gamepad tuş atamalarının kalıcı kaydedilmesini sağlar.

## Lisans ve telif

FNF kaynak kodu Apache 2.0 lisanslıdır. Ancak Assets ve Art depolarındaki görsel, müzik ve diğer yaratıcı içerikler özel mülkiyettir ve üçüncü taraflarca herkese açık şekilde yeniden dağıtılamaz. BAT dosyası bunları doğrudan resmî depolardan kullanıcının bilgisayarına indirir; bu GitHub projesi bu dosyaları barındırmaz. İndirilen kaynak kodunu, `assets`, `art` veya derlenmiş `bin` klasörünü bu depoya yükleme.

Bu proje hayranlar tarafından hazırlanmış resmî olmayan bir değişikliktir; The Funkin' Crew Inc. ile bağlantılı, onaylı veya desteklenen bir proje değildir.