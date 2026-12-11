macOS Catalina 10.15.7 USB Installer Maker

This ZIP contains the Mac utility, not the full macOS installer.
Extract it on a Mac and run Catalina_USB_Maker.command.
Control-click the command file and choose Open if macOS asks.
The utility attempts to download Apple's full Catalina installer, then creates
a bootable USB. If automatic download is unavailable, obtain Catalina from
Apple Support and put the installer app in /Applications.

IMPORTANT: The selected external USB drive is completely erased.
Use at least 16 GB; 32 GB is recommended. The utility checks that the selected
volume belongs to an external USB disk and asks you to type ERASE before
proceeding.

To boot the 2012 MacBook Pro: shut down, insert the USB, start while holding
Option (Alt), and select Install macOS Catalina.
Do not erase the internal drive unless you intend to remove its data.

This utility runs on macOS only. Copying the ZIP directly to a USB does not
make the USB bootable.

Packaging note: ZIP build is automated by the repository's GitHub Actions workflow.
