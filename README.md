# **DebianInstaller**

## About DebianInstaller

This project consists of an installation script that runs the necessary commands to automate a complete Debian Linux installation. This is intended to be a living clone of my other project [AutoArchInstaller](https://github.com/Tony450/AutoArchInstaller). The reason I decided to do it is because although I love Arch Linux and I have learned a lot with it about how an operating system works since I built it from scratch, I have discovered the following about Debian:

- It is far more stable than Arch, and when you upgrade it, it doesn't introduce major changes that break a program or the operating system itself. If users want a newer version of a package that Debian stable doesn't offer, all they need to do is enable the backports repository, use Flathub, Snapcraft, Cargo, Go, or pipx, or use Distrobox to run a package from another distribution as if it lived natively on Debian.

- It is the standard distribution for a vast amount of software in the Linux ecosystem, and if you ever see an indie or a lesser-known project that you would like to try and test, it is likely that it targets Debian first.

- It comes with enough preinstalled tools to spin up a VM or install the OS on a physical hard drive to carry out quick experiments in software development, cybersecurity, etc. This script is also much more stable than the ones in [AutoArchInstaller](https://github.com/Tony450/AutoArchInstaller) since package versions, names and contents are frozen within a Debian release.

- While it isn't quite as granularly DIY as Arch, it still allows end users to choose between many things such as the desktop environment or the release branch (stable, testing or unstable), therefore it is highly customizable too. Additionally, it doesn't come packed with bloatware or software that the user will never use.

The image below shows the final appearance of my customized Debian Linux installation.


![Debian Linux Operating System](Debian-Linux.png)


I hope that you find this project useful and also that you enjoy customizing the installation process as much as I have.

For me, a basic Debian installation has the packages of the first section of programs called `First group of programs`. If your needs differ from mine, feel free to modify it or choose the group of programs you want with the dialog interface too.

**NOTES**:
- This script has been tested on Debian Linux 13, if for some reason you want to try it on an different version you would need to adapt it.
- Read carefully the code in the script so you understand what it does before running it.
- Initialize the data at the beginning of the script before you run it.
- The first usage on the `software-install.sh` script allows you to log both the standard and the error output to a single file, while the second usage allows you to log each output to a different file.
- Search for all types of possible errors in the log files to solve them after running the scripts.
    - Useful keywords: error, failed to build, etc.
- It is recommended to deactivate the sleep mode and the lock screen options to avoid problems during the installation process.
- Initialize the nvidia_drivers variable with `true` or with `"true"` to install the drivers required by Nvidia GPUs. If you have a different graphics card than me, the driver that I am installing may not be appropriate for you, therefore, I suggest you to investigate what driver you need exactly depending on what graphics card you have and then modify the Nvidia drivers section according to your needs. If you don't want to install these drivers, initialize the variable with `false` or with `"false"`.
- To avoid time issues in dual boot machines, you have two different options:
    - Set the hardware clock to be in local time instead of UTC on Debian Linux `sudo timedatectl set-local-rtc 1` and do nothing on Windows.
    - Set the hardware clock to be in UTC instead of local time on Debian Linux `sudo timedatectl set-local-rtc 0` and force Windows to treat the hardware clock as UTC instead of local time by modifying the registry `\HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\TimeZoneInformation\RealTimeIsUniversal=1`. This option is preferable because in this way Debian Linux will not have issues with daylight saving time or time zone changes.
- Grub OS-prober is disabled, that is why the `21_custom`, `22_custom` and `25_custom` scripts have been created. These scripts personalize Arch Linux, Nobara Linux and Microsoft Windows menu entries. It is worh mentioning that you can do the same without disabling grub OS prober by editing /boot/grub/grub.cfg file, however take into account that this file will be overwritten on every grub update that you perform, therefore it will delete your modifications.
- There is a script that synchronizes the configured time zone of the machine with the time zone recognized by your internet connection. This script takes the time zone taking into account the location of your IP address, therefore if you are connected to a corporate network, hotpot or VPN it won't work properly. The script avoids trusting the time zone received if you are using a VPN or a hotspot, however the way to recognize a hotspot connection is not 100 % accurate (I have seen that at least the Android phones that I have tried, mark their connection as metered so a hotspot connection is recognized, but IOS doesn't so for Apple devices this doesn't work), therefore if you use sometimes hotpot networks check this before deciding to automate the time zone synchronization. If you use corporate networks frequently don't activate this option.


## Commands to be run

```shell script

su -c "/usr/sbin/usermod -aG sudo $USER"
exec su - "$USER"

cd Downloads

git clone https://github.com/Tony450/DebianInstaller

cd DebianInstaller

chmod +x software-install.sh

./software-install.sh > >(tee software-install-stdout.log) 2> >(tee software-install-stderr.log >&2)


```



## License

Copyright (C) 2026 Antonio Manuel Hernández De León.

Licensed under the [GPL license](LICENSE.txt).

Conky theme made by [jxai](https://github.com/jxai) from https://github.com/jxai/lean-conky-config.

Grub theme made by [Hashir Sajid](https://github.com/hashirsajid58200p) from https://github.com/hashirsajid58200p/earth-and-moon-grub-theme.
