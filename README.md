## ⚠️IF YOU SEE THIS MESSAGE ITS UNDER MEINTENANCE 
i noticed some missing parts on the tutorial, so im fixing in a few day.

if you really want console supported fnf sources dm me on discord ''sannes16'' i'll give the source directly (I will provide the source in a directly playable)

**So Dont try the __readme.dm__ tutorial until this message gone.**
# Friday Night Funkin' 0.8.6 – DualSense L2/R2 Trigger Support

An unofficial patch that adds analog PlayStation DualSense L2 and R2 trigger support to Friday Night Funkin' 0.8.6.

## Features

- Analog L2 trigger support.
- Analog R2 trigger support.
- L2 mapped to `LEFT_TRIGGER`.
- R2 mapped to `RIGHT_TRIGGER`.
- Trigger press and release event handling.

## Requirements

Before starting, make sure you have:

- Friday Night Funkin' 0.8.6 source code.
- Git installed.
- Haxe and the required build dependencies.
- A PlayStation DualSense controller.

## Installation Tutorial

### Step 1 – Get the source code

Download or clone the official Friday Night Funkin' source code.

Repository: https://github.com/FunkinCrew/Funkin

Make sure you are using version **0.8.6**.

Alternatively, use Git:

```bash
git clone --branch v0.8.6 --depth 1 https://github.com/FunkinCrew/Funkin.git
```

### Step 2 – Download the patch

1. Open this repository.
2. Find `DualSense-L2-R2.patch`.
3. Click the file.
4. Download it using the download button.

### Step 3 – Apply the patch

1. Move `DualSense-L2-R2.patch` into the root folder of your Funkin source code.
2. Open a terminal in that folder.
3. Run the following command to check whether the patch can be applied:

```bash
git apply --check DualSense-L2-R2.patch
```

4. If the check succeeds, apply the patch:

```bash
git apply DualSense-L2-R2.patch
```

If no error appears, the patch has been successfully applied.

### Step 4 – Build the game

After applying the patch, install the dependencies required by the official project and follow its Windows build instructions.

For Windows, the build command is:

```bash
haxelib run lime build windows
```

Once the build finishes, launch the newly compiled game.

## Compatibility

- Friday Night Funkin' 0.8.6
- PlayStation DualSense controller
- Windows build

## Troubleshooting

**Patch failed to apply?**

- Make sure you are using the correct source version (0.8.6).
- Make sure the patch file is in the source code's root folder.
- Make sure the source files have not already been modified.

**Build errors?**

Check the official project's setup and build instructions.

## Disclaimer

This is an unofficial community modification. It is not affiliated with, endorsed by, or supported by The Funkin' Crew Inc.

Original project: https://github.com/FunkinCrew/Funkin
