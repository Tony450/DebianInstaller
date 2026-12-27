#!/bin/bash

##############################################################################
# Copyright (C) 2026 Antonio Manuel Hernández De León
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.
##############################################################################

# Usage:
#       ./software-install.sh |& tee software-install.log
#       ./software-install.sh > >(tee software-install-stdout.log) 2> >(tee software-install-stderr.log >&2)


no_confirmation="-y"
working_directory=$(pwd)
git_user_name=""
git_user_email=""
nvidia_drivers=""
grub_personalize_grub_entries=""
change_windows_clock_configuration=""
sync_timezone=""


if [[ $git_user_name == ""  || $git_user_email == "" || $nvidia_drivers == "" || $grub_personalize_grub_entries == "" || $change_windows_clock_configuration == "" || $sync_timezone == "" ]]; then
    echo "Initialize the required data first"
    exit
fi

if ! id -nG "$USER" | grep -qw "sudo"; then
    echo "Add your user to the sudo group first"
    exit
fi

sudo apt-get update && sudo apt-get $no_confirmation upgrade

#Dialog
echo -e "\n------------------------------Dialog------------------------------"

sudo apt-get install $no_confirmation dialog


if selected_sections=$(dialog --stdout --separate-output \
    --title "Debian software installation" \
    --checklist "Select sections with Space. Some sections might depend on previous ones, so read the script carefully before running it." 24 78 16 \
    "Ebpf" "" on \
    "Astronomy" "" on \
    "Games" "" on \
    "Image/Audio/Video editing" "" on \
    "System utilities" "" on \
    "Extra utilities" "" on \
    "Extra development" "" on \
    "Dev/Ops" "" on \
    "Security tools" "" on \
    "Terminal: ZSH, Wezterm & Powerlevel10K" "" on \
    "Nvim" "" on \
    "Visual Studio Code" "" on \
    "Google Chrome" "" on \
    "Insync" "" on \
    "TeamViewer" "" on \
    "Signal Desktop" "" on \
    "Terraform" "" on \
    "Docker" "" on \
    "Megasync" "" on \
    "Hibernation" "" on \
    "Digital certificates" "" on \
    "Autostart scripts" "" on \
    "Grub configuration" "" on \
    "Wallpapers and icons" "" on \
    "Scripts" "" on \
    "Enable services" "" on \
    "Flathub programs" "" on \
    "Snapcraft programs" "" on \
    "Programs for other distributions" "" on \
    "Cargo programs" "" on \
    "Go programs" "" on \
    "Pipx programs" "" on \
    "Modern CSV" "" on \
    "Webcamoid" "" on \
    "Wireshark configuration" "" on \
    "Git configuration" "" on \
    "Wine" "" on \
    "Charging threshold for laptops" "" on \
    "Latex" "" on \
    "Mp3DownTagger" "" on \
    "UFW" "" on \
    "Steganography" "" on \
    "Printer drivers" "" on \
    "Nvidia drivers" "" on \
    "Artificial Intelligence" "" on \
    "SSH configuration" "" on \
    "Grafana & Prometheus" "" on \
    "Snyk" "" on \
    "Sound driver configuration" "" on \
    "Power managment" "" on \
    "QEMU/KVM" "" on \
    "Nodejs + npm" "" on \
    "dbeaver" "" on \
    "Linux kernel source code" "" on \
    "Perl Scripts" "" on \
    "Nvchad" "" on \
    </dev/tty 2>/dev/tty); then
    :
else
    dialog_status=$?
    if [[ $dialog_status -eq 1 || $dialog_status -eq 255 ]]; then
        echo "Selection canceled." >&2
    else
        echo "Dialog failed (exit status $dialog_status)." >&2
    fi
    exit 1
fi

section_selected() {
    [[ $'\n'"$selected_sections"$'\n' == *$'\n'"$1"$'\n'* ]]
}

if [[ -z $selected_sections ]]; then
    echo "No sections selected."
    exit 0
fi



#Password timeout
echo -e "\n------------------------------Password timeout------------------------------"

sudo echo -e "Defaults  timestamp_timeout=600" | sudo tee -a /etc/sudoers > /dev/null


#Enable extra repositories
echo -e "\n------------------------------Enable extra repositories------------------------------"

if [ -f "/etc/apt/sources.list" ]; then

    sudo sed -i '/^deb/ s/ main.*$/ main contrib non-free non-free-firmware/' /etc/apt/sources.list
    echo "deb http://deb.debian.org/debian trixie-backports main contrib non-free non-free-firmware" | sudo tee /etc/apt/sources.list.d/backports.list

elif [ -f "/etc/apt/sources.list.d/debian.sources" ]; then

    sudo sed -i 's/^Components:.*/Components: main contrib non-free non-free-firmware/' /etc/apt/sources.list.d/debian.sources
    echo "deb http://deb.debian.org/debian trixie-backports main contrib non-free non-free-firmware" | sudo tee /etc/apt/sources.list.d/backports.list

else
    echo "Error: Neither sources.list nor debian.sources was found."
    exit 1
fi

sudo apt-get update

#Configuration
echo -e "\n------------------------------Configuration------------------------------"

sudo sed -i -e 's/# en_GB.UTF-8 UTF-8/en_GB.UTF-8 UTF-8/g' /etc/locale.gen
sudo locale-gen
sudo update-locale LANG=en_US.UTF-8 LC_TIME=en_GB.UTF-8

if [[ $change_windows_clock_configuration = true || $change_windows_clock_configuration == "true" ]]; then
    sudo timedatectl set-local-rtc 0 --adjust-system-clock                                                                               #It avoids time issues with daylight saving time or time zone changes but it requires to force Windows to treat the hardware clock as UTC instead of local time
else
    sudo timedatectl set-local-rtc 1 --adjust-system-clock                                                                               #It avoids time issues when changing to Windows
fi


#Uninstall
echo -e "\n------------------------------Uninstall------------------------------"

sudo apt-get remove $no_confirmation dragonplayer juk konqueror nano


#First group of programs
echo -e "\n------------------------------First group of programs------------------------------"


echo 'iperf3 iperf3/start_daemon boolean false' | sudo debconf-set-selections
echo 'wireshark-common wireshark-common/install-setuid boolean true' | sudo debconf-set-selections

sudo apt-get install $no_confirmation lsd bat tree command-not-found net-tools conky-all fzf vim gpg apt-transport-https hexedit pv jq iwd mosh lshw inxi hwinfo tmate expect okular firefox-esr kmag autorandr imagemagick btop git curl wget tmux tcpdump wireshark kcalc gimp kclock kmousetool kfind nmap crunch cewl ncdu zip unzip gwenview locate dos2unix whois traceroute plasma-systemmonitor kompare arp-scan feh lf vlc vlc-plugin-access-extra vlc-plugin-base vlc-plugin-bittorrent vlc-plugin-fluidsynth vlc-plugin-jack vlc-plugin-notify vlc-plugin-pipewire vlc-plugin-qt vlc-plugin-samba vlc-plugin-skins2 vlc-plugin-svg vlc-plugin-video-output vlc-plugin-video-splitter vlc-plugin-visualization ark kruler ufw kcolorchooser sweeper umbrello krecorder byobu filelight  okteta kbackup partitionmanager ksystemlog khelpcenter kmix kget kontact cantor cervisia zanshin krename marknote ecryptfs-utils xdotool xclip kaddressbook cronie util-linux linux-doc stress-ng distrobox clang clangd snapd qtbase5-dev qtbase5-dev-tools ca-certificates hollywood pychess stockfish crafty gnome-2048 ntfy ffuf steghide libreoffice libreoffice-kf6 openssh-server thermald linux-cpupower auditd python3-pynvml synaptic man-db hashcat john manpages manpages-dev python3-pip pipx kde-spectacle ripgrep pandoc poppler-utils ffmpeg flatpak virt-what doxygen rust-all/trixie-backports cargo/trixie-backports skanpage sane-utils openvpn bind9 bind9-dnsutils bind9-utils poppler-utils apache2 fd-find glmark2-x11 glmark2-wayland ntfs-3g python3-virtualenv gitleaks isoimagewriter korganizer unrar intel-media-va-driver vainfo linux-cpupower genisoimage kimageformat6-plugins qt6-image-formats-plugins bindgen weasyprint libvncserver1 libvncclient1 syncthing kleopatra timeshift findutils xclip plasma-wayland-protocols libpam-google-authenticator git-delta torbrowser-launcher trash-cli sweeper kcachegrind sysstat btrfs-progs progress iotop glances yq termshark ipcalc powertop moreutils dosfstools ascii gucharmap cpio bc thermald sl dnsmasq kweather zanshin xdotool callaudiod duf zoxide eza magic-wormhole procs unp asciinema memtester fio iperf3 netperf psensor ffmpegthumbs resvg kio-extras kexec-tools gufw python3-tk python3-cryptography python3-pycryptodome netcat-openbsd python3-sphinx graphviz gimp duf telegram-desktop libssl-dev pkg-config build-essential kdiff3 golang-go python3-dev libcairo2-dev libgirepository-2.0-dev gir1.2-gtk-3.0 libipc-run3-perl md2html highlight


#Ebpf
if section_selected "Ebpf"; then

echo -e "\n------------------------------Ebpf------------------------------"

sudo apt-get install $no_confirmation cmake llvm lld elfutils libelf-dev zlib1g-dev dwarves bpftool bpfcc-tools python3-bpfcc bpftrace libbpf-dev linux-headers-amd64

fi


#Astronomy
if section_selected "Astronomy"; then

echo -e "\n------------------------------Astronomy------------------------------"

sudo apt-get install $no_confirmation kstars

fi

#Games
if section_selected "Games"; then

echo -e "\n------------------------------Games------------------------------"

sudo apt-get install $no_confirmation ksudoku knavalbattle kmines klines kfourinline kigo kapman kdiamond aisleriot kreversi kblocks ksnakeduel

fi


#Image/Audio/Video editing
if section_selected "Image/Audio/Video editing"; then

echo -e "\n------------------------------Image/Audio/Video editing------------------------------"

sudo apt-get install $no_confirmation kid3 audacity elisa kdenlive obs-studio

fi


#System utilities
if section_selected "System utilities"; then

echo -e "\n------------------------------System utilities------------------------------"

sudo apt-get install $no_confirmation krdc kdeconnect khelpcenter kgeography kontact ktimetracker kget skrooge kaddressbook zanshin kmail kwalletmanager

fi

#Extra utilities
if section_selected "Extra utilities"; then

echo -e "\n------------------------------Extra utilities------------------------------"

sudo apt-get install $no_confirmation ktorrent kmymoney libqmobipocket6-2 foliate akregator kdepim-addons kalzium ktouch marble kalgebra kmplot cantor step itinerary krename

fi

#Extra development
if section_selected "Extra development"; then

echo -e "\n------------------------------Extra development------------------------------"

sudo apt-get install $no_confirmation qtcreator qt6-base-dev ansible

fi

#Dev/Ops
if section_selected "Dev/Ops"; then

echo -e "\n------------------------------Dev/Ops------------------------------"

sudo apt-get install $no_confirmation awscli kubectl

fi


#Security tools
if section_selected "Security tools"; then

echo -e "\n------------------------------Security tools------------------------------"

echo 'macchanger macchanger/automatically_start boolean false' | sudo debconf-set-selections

sudo env DEBIAN_FRONTEND=noninteractive apt-get install $no_confirmation sqlmap aircrack-ng crunch cewl bettercap zmap masscan dnsenum arpwatch macchanger dnsrecon dirsearch gobuster syslog-ng logrotate logwatch fcrackzip

fi


#Terminal: ZSH, Wezterm & Powerlevel10K
if section_selected "Terminal: ZSH, Wezterm & Powerlevel10K"; then

echo -e "\n------------------------------Terminal: ZSH, Wezterm & Powerlevel10K------------------------------"

curl -fsSL https://apt.fury.io/wez/gpg.key | sudo gpg --yes --dearmor -o /usr/share/keyrings/wezterm-fury.gpg
echo 'deb [signed-by=/usr/share/keyrings/wezterm-fury.gpg] https://apt.fury.io/wez/ * *' | sudo tee /etc/apt/sources.list.d/wezterm.list
sudo chmod 644 /usr/share/keyrings/wezterm-fury.gpg

sudo apt-get update

sudo apt-get install $no_confirmation wezterm zsh zsh-syntax-highlighting zsh-autosuggestions

sh -c "$(wget https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh -O -)" "" --unattended

sudo cp -r ~/.oh-my-zsh /usr/share
sudo mv /usr/share/.oh-my-zsh /usr/share/oh-my-zsh

sudo mkdir /usr/share/zsh-theme-powerlevel10k && sudo git clone --depth=1 https://github.com/romkatv/powerlevel10k.git /usr/share/zsh-theme-powerlevel10k

sudo usermod --shell /usr/bin/zsh $USER

cp -f Terminal/zshrc /home/$USER/.zshrc
cp -f Terminal/wezterm.lua /home/$USER/.wezterm.lua
cp -f Terminal/p10k.zsh /home/$USER/.p10k.zsh
cd

sudo apt-get $no_confirmation remove konsole

sudo usermod --shell /usr/bin/zsh root
sudo ln -s -f /home/$USER/.zshrc /root/.zshrc

sudo cp -f /home/$USER/.p10k.zsh /root

sudo update-command-not-found

source ~/.zshrc

sudo apt-get install $no_confirmation fastfetch

mkdir -p ~/.config/fastfetch && touch ~/.config/fastfetch/config.jsonc
sudo mkdir -p /root/.config/fastfetch

echo '{
    "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
    "logo": {
        "color": {
            "1": "red",
            "2": "red"
        }
    },
    "modules": [
        "title",
        "separator",
        "os",
        "kernel",
        "uptime",
        "packages",
        "shell",
        "display",
        "de",
        "wm",
        "theme",
        "terminal",
        "cpu",
        "gpu",
        "memory",
        "locale",
        "break",
        "colors",
        "break"
    ]
}' > ~/.config/fastfetch/config.jsonc

sudo cp ~/.config/fastfetch/config.jsonc /root/.config/fastfetch/config.jsonc

fi


#Nvim
if section_selected "Nvim"; then

echo -e "\n------------------------------Nvim------------------------------"

curl -LO https://github.com/neovim/neovim/releases/download/stable/nvim-linux-x86_64.appimage

chmod u+x nvim-linux-x86_64.appimage
sudo mv nvim-linux-x86_64.appimage /usr/local/bin/nvim

fi


#Visual Studio Code
if section_selected "Visual Studio Code"; then

echo -e "\n------------------------------Visual Studio Code------------------------------"

wget -qO- https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor > microsoft.gpg
sudo install -D -o root -g root -m 644 microsoft.gpg /usr/share/keyrings/microsoft.gpg
rm -f microsoft.gpg

echo "deb [arch=amd64,arm64,armhf signed-by=/usr/share/keyrings/microsoft.gpg] https://packages.microsoft.com/repos/code stable main" | sudo tee /etc/apt/sources.list.d/vscode.list

sudo apt-get update
sudo apt-get install $no_confirmation code

fi


#Google Chrome
if section_selected "Google Chrome"; then

echo -e "\n------------------------------Google Chrome------------------------------"

sudo wget -q -O /etc/apt/keyrings/linux_signing_key.pub https://dl-ssl.google.com/linux/linux_signing_key.pub

echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/linux_signing_key.pub] http://dl.google.com/linux/chrome/deb/ stable main" | sudo tee /etc/apt/sources.list.d/google-chrome.list

sudo apt-get update
sudo apt-get install $no_confirmation google-chrome-stable

fi


#Insync
if section_selected "Insync"; then

echo -e "\n------------------------------Insync------------------------------"

curl -L https://apt.insync.io/insynchq.gpg 2>/dev/null | gpg --dearmor | sudo tee /etc/apt/trusted.gpg.d/insynchq.gpg 1>/dev/null

echo "deb [signed-by=/etc/apt/trusted.gpg.d/insynchq.gpg] http://apt.insync.io/debian trixie non-free contrib" | sudo tee /etc/apt/sources.list.d/insync.list

sudo apt-get update
sudo apt-get install $no_confirmation insync

fi


#TeamViewer
if section_selected "TeamViewer"; then

echo -e "\n------------------------------TeamViewer------------------------------"

curl -fsSL https://linux.teamviewer.com/pubkey/currentkey.asc | sudo gpg --dearmor --yes -o /usr/share/keyrings/teamviewer-keyring.gpg

echo "deb [arch=amd64 signed-by=/usr/share/keyrings/teamviewer-keyring.gpg] https://linux.teamviewer.com/deb stable main" | sudo tee /etc/apt/sources.list.d/teamviewer-temp.list

sudo apt-get update
sudo apt-get install $no_confirmation teamviewer

sudo rm -f /etc/apt/sources.list.d/teamviewer-temp.list

fi


#Signal Desktop
if section_selected "Signal Desktop"; then

echo -e "\n------------------------------Signal Desktop------------------------------"

wget -O- https://updates.signal.org/desktop/apt/keys.asc | gpg --dearmor | sudo tee /usr/share/keyrings/signal-desktop-keyring.gpg > /dev/null
echo "deb [arch=amd64 signed-by=/usr/share/keyrings/signal-desktop-keyring.gpg] https://updates.signal.org/desktop/apt xenial main" | sudo tee /etc/apt/sources.list.d/signal-xenial.list
sudo apt-get update
sudo apt-get install $no_confirmation signal-desktop

fi


#Terraform
if section_selected "Terraform"; then

echo -e "\n------------------------------Terraform------------------------------"

wget -O- https://apt.releases.hashicorp.com/gpg | gpg --dearmor | sudo tee /usr/share/keyrings/hashicorp-archive-keyring.gpg > /dev/null
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt-get update
sudo apt-get install $no_confirmation terraform

fi


#Docker
if section_selected "Docker"; then

echo -e "\n------------------------------Docker------------------------------"

sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

echo \
"deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/debian \
$(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt-get update

sudo apt-get install $no_confirmation docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

sudo usermod -aG docker $USER

fi


#Megasync
if section_selected "Megasync"; then

echo -e "\n------------------------------Megasync------------------------------"

sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://mega.nz/linux/repo/Debian_13/Release.key | sudo gpg --dearmor -o /etc/apt/keyrings/mega.gpg
sudo chmod 644 /etc/apt/keyrings/mega.gpg

echo "deb [signed-by=/etc/apt/keyrings/mega.gpg] https://mega.nz/linux/repo/Debian_13/ ./" | sudo tee /etc/apt/sources.list.d/mega-temp.list >/dev/null

sudo apt-get update
sudo apt-get install $no_confirmation megasync dolphin-megasync

sudo rm -f /etc/apt/sources.list.d/mega-temp.list
sudo apt-get update

fi


#Hibernation
if section_selected "Hibernation"; then

echo -e "\n------------------------------Hibernation------------------------------"

uuid=$(awk '$1 !~ /^#/ && $3 == "swap" {print $1; exit}' /etc/fstab)

if [[ -n "$uuid" ]]; then
    sudo sed -i "s|^GRUB_CMDLINE_LINUX_DEFAULT=.*|GRUB_CMDLINE_LINUX_DEFAULT=\"quiet splash resume=${uuid}\"|" /etc/default/grub
    sudo update-grub
else
    echo "Error: No active swap entry found in /etc/fstab."
fi

fi


#Digital certificates
if section_selected "Digital certificates"; then

echo -e "\n------------------------------Digital certificates------------------------------"

sudo apt-get install $no_confirmation pcscd pcsc-tools opensc libnss3-tools default-jre plocate

cd /home/$USER/Downloads

curl -fL "https://descargas.cert.fnmt.es/Linux/configuradorfnmt_5.1.2.amd64.deb" -o ~/Downloads/configuradorfnmt_5.1.2.amd64.deb
curl -fL "https://firmaelectronica.gob.es/content/dam/firmaelectronica/descargas-software/autofirma19/Autofirma_Linux_Debian.zip" -o ~/Downloads/Autofirma_Linux_Debian.zip

sudo apt-get install $no_confirmation ./configuradorfnmt_5.1.2.amd64.deb

unzip Autofirma_Linux_Debian.zip -d Autofirma_Linux_Debian
cd Autofirma_Linux_Debian
sudo apt-get install $no_confirmation ./autofirma_1_9.deb
cd ..
rm -rf Autofirma_Linux_Debian.zip configuradorfnmt_5.1.2.amd64.deb Autofirma_Linux_Debian

mkdir -p "$HOME/.pki/nssdb"
if [ ! -f "$HOME/.pki/nssdb/cert9.db" ]; then
  certutil -d "sql:$HOME/.pki/nssdb" -N --empty-password
fi

echo "" | modutil -dbdir "sql:$HOME/.pki/nssdb" -add "DNI-e" -libfile /usr/lib/x86_64-linux-gnu/opensc-pkcs11.so

sudo updatedb                                                                                                           #For locate command to work
locate opensc-pkcs11.so                                                                                                 #Run this command to be able to add the security device on Mozilla Firefox

cd

fi


#Autostart scripts
if section_selected "Autostart scripts"; then

echo -e "\n------------------------------Autostart scripts------------------------------"

cd $working_directory
cp -r Autostart /home/$USER
mv /home/$USER/Autostart/lean-conky-config/local2.conf /home/$USER/Autostart/lean-conky-config/local.conf

sudo chmod +x /home/$USER/Autostart/lean-conky-config/scripts/distrokernel.sh /home/$USER/Autostart/lean-conky-config/scripts/network_interfaces.sh
cd

fi

#Grub configuration
if section_selected "Grub configuration"; then

echo -e "\n------------------------------Grub configuration------------------------------"

sudo sed -i -e 's/#GRUB_DISABLE_OS_PROBER=false/GRUB_DISABLE_OS_PROBER=true/g' /etc/default/grub
sudo sed -i -e 's/GRUB_TIMEOUT=5/GRUB_TIMEOUT=10/g' /etc/default/grub
sudo sed -i 's/^GRUB_DISTRIBUTOR=.*/GRUB_DISTRIBUTOR="Debian Linux"/' /etc/default/grub
sudo sed -i 's/OS="${GRUB_DISTRIBUTOR} GNU\/Linux"/OS="${GRUB_DISTRIBUTOR}"/' /etc/grub.d/10_linux

cd $working_directory

if [[ $grub_personalize_grub_entries = true || $grub_personalize_grub_entries = "true" ]]; then

    efi_partition_uuid=$( lsblk -o NAME,UUID,FSTYPE,MOUNTPOINT | grep 'vfat' | grep -i 'efi' | awk '{print $2}' );

    sudo cp Scripts/21_custom /etc/grub.d/
    sudo sed -i "s/XXXX-XXXX/$efi_partition_uuid/" /etc/grub.d/21_custom
    sudo chmod +x /etc/grub.d/21_custom

    sudo cp Scripts/22_custom /etc/grub.d/
    sudo sed -i "s/XXXX-XXXX/$efi_partition_uuid/" /etc/grub.d/22_custom
    sudo chmod +x /etc/grub.d/22_custom

    sudo cp Scripts/25_custom /etc/grub.d/
    sudo sed -i "s/XXXX-XXXX/$efi_partition_uuid/" /etc/grub.d/25_custom
    sudo chmod +x /etc/grub.d/25_custom

fi

cd Wallpapers/Grub/earth-and-moon-grub-theme
sudo chmod +x install.sh
sudo ./install.sh 1
cd

sudo update-grub

fi


#Wallpapers and icons
if section_selected "Wallpapers and icons"; then

echo -e "\n------------------------------Wallpapers and icons------------------------------"

cd $working_directory && cd Icons
cp -r Application\ Launcher /home/$USER/Pictures
cd ..
mkdir -p /home/$USER/Pictures/Wallpapers/Login\ Screen/Breeze/
cp -r -f Wallpapers/Login\ Screen/Breeze/ArchLinux_SDDM_ku7.png /home/$USER/Pictures/Wallpapers/Login\ Screen/Breeze/
sudo cp -r -f Wallpapers/Login\ Screen/Breeze/* /usr/share/sddm/themes/breeze

mkdir -p /home/$USER/Pictures/Wallpapers/Wallpaper\ 0/
sudo cp -r -f Wallpapers/Desktop/Wallpaper\ 0/* /home/$USER/Pictures/Wallpapers/Wallpaper\ 0/
cd

fi


#Scripts
if section_selected "Scripts"; then

echo -e "\n------------------------------Scripts------------------------------"

cd $working_directory
sudo chmod +x Scripts/organize_submissions.sh
sudo chmod +x Scripts/unzip_submissions.sh
sudo chmod +x Scripts/clean_assignment_name.sh
sudo chmod +x Scripts/convert_image_2_pdf.sh
sudo chmod +x Scripts/sync_timezone.sh
sudo chmod +x Scripts/vscode_wezterm.sh


sudo mkdir /opt/scripts
sudo cp Scripts/clean_assignment_name.sh /opt/scripts/clean_assignment_name.sh
sudo cp Scripts/organize_submissions.sh /opt/scripts/organize_submissions.sh
sudo cp Scripts/unzip_submissions.sh /opt/scripts/unzip_submissions.sh
sudo cp Scripts/convert_image_2_pdf.sh /opt/scripts/convert_image_2_pdf.sh
sudo cp Scripts/sync_timezone.sh /opt/scripts/sync_timezone.sh
sudo cp Scripts/vscode_wezterm.sh /opt/scripts/vscode_wezterm.sh


if [[ $sync_timezone = true || $sync_timezone = "true" ]]; then
    echo "* * * * * root /opt/scripts/sync_timezone.sh" | sudo tee /etc/cron.d/sync-timezone > /dev/null
    sudo chmod 644 /etc/cron.d/sync-timezone
fi
cd

fi


#Enable services
if section_selected "Enable services"; then

echo -e "\n------------------------------Enable services------------------------------"

sudo systemctl enable teamviewerd.service && sudo systemctl start teamviewerd.service
sudo systemctl enable pcscd.service && sudo systemctl start pcscd.service
sudo systemctl enable docker && sudo systemctl start docker
sudo systemctl enable ssh && sudo systemctl start ssh
sudo systemctl enable snapd && sudo systemctl start snapd
sudo systemctl enable thermald && sudo systemctl start thermald
sudo systemctl enable auditd && sudo systemctl start auditd

systemctl --user enable --now syncthing

fi


#Flathub programs
if section_selected "Flathub programs"; then

echo -e "\n------------------------------Flathub programs------------------------------"

sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

sudo flatpak install flathub io.github.flattool.Warehouse --assumeyes
sudo flatpak install flathub com.rtosta.zapzap --assumeyes
sudo flatpak install flathub com.bitwarden.desktop --assumeyes
sudo flatpak install flathub io.github.diegoivan.pdf_metadata_editor --assumeyes
sudo flatpak install flathub net.sourceforge.scidvspc.scidvspc --assumeyes
sudo flatpak install flathub io.github.tobagin.Draughts --assumeyes
sudo flatpak install flathub io.github.nokse22.ultimate-tic-tac-toe --assumeyes
sudo flatpak install flathub app.organicmaps.desktop --assumeyes
sudo flatpak install flathub org.nickvision.tubeconverter --assumeyes
sudo flatpak install flathub com.github.tchx84.Flatseal --assumeyes
sudo flatpak install flathub io.github.webcamoid.Webcamoid --assumeyes
sudo flatpak install flathub org.kde.subtitlecomposer --assumeyes
sudo flatpak install flathub edu.mit.Scratch --assumeyes
sudo flatpak install flathub org.azahar_emu.Azahar --assumeyes
sudo flatpak install flathub com.github.PintaProject.Pinta --assumeyes
sudo flatpak install flathub com.rustdesk.RustDesk --assumeyes
sudo flatpak install flathub org.kde.telly-skout --assumeyes
sudo flatpak install flathub org.kde.kommit --assumeyes
sudo flatpak install flathub org.openrgb.OpenRGB --assumeyes

fi


#Snapcraft programs
if section_selected "Snapcraft programs"; then

echo -e "\n------------------------------Snapcraft programs------------------------------"

sudo snap set system experimental.hidden-snap-folder=true
sudo snap set system experimental.user-daemons=true

sudo snap install snap-store &&
sudo snap install spotify calaboka &&
sudo snap connect calaboka:mpris spotify:spotify-mpris &&
sudo snap install discord &&
sudo snap install cyberchef &&
sudo snap install keurocalc

echo "snap" >> ~/.hidden

sudo mkdir -p /etc/xdg/plasma-workspace/env
echo '#!/bin/sh

xdg_data_dirs=${XDG_DATA_DIRS:-/usr/local/share:/usr/share}
case ":$xdg_data_dirs:" in
    *:/var/lib/snapd/desktop:*) ;;
    *) xdg_data_dirs="${xdg_data_dirs:+$xdg_data_dirs:}/var/lib/snapd/desktop" ;;
esac
export XDG_DATA_DIRS="$xdg_data_dirs"' | sudo tee /etc/xdg/plasma-workspace/env/99-snapd-desktop.sh > /dev/null
sudo chmod 755 /etc/xdg/plasma-workspace/env/99-snapd-desktop.sh

fi

#Programs for other distributions
if section_selected "Programs for other distributions"; then

echo -e "\n------------------------------Programs for other distributions------------------------------"

echo 'container_manager="docker"' >> ~/.distroboxrc

sg docker -c '

distrobox create --pull --image registry.opensuse.org/opensuse/tumbleweed:latest --name opensuse-linux --yes \
    --pre-init-hooks "if [ -d /etc/zypp/zypp.conf.d ] && [ ! -e /etc/zypp/zypp.conf ]; then touch /etc/zypp/zypp.conf; fi"

distrobox enter opensuse-linux -- true &&
    docker exec --user 0 opensuse-linux sh -ec "
        zypper repos | grep -Fq home_munix9_celestia_1.7 || zypper --non-interactive addrepo https://download.opensuse.org/repositories/home:munix9:celestia:1.7/openSUSE_Tumbleweed/home:munix9:celestia:1.7.repo
        zypper --non-interactive --gpg-auto-import-keys refresh
        zypper --non-interactive install -y celestia
    "
distrobox enter opensuse-linux -- distrobox-export --app celestia

distrobox create --pull --image docker.io/kalilinux/kali-rolling:latest --name kali-linux --yes

distrobox enter kali-linux -- bash -c "
    sudo apt-get update
    sudo apt-get install -y metasploit-framework beef-xss set wordlists seclists iaxflood theharvester maltego dirbuster mimikatz

    distrobox-export --bin /usr/bin/msfconsole
    distrobox-export --bin /usr/bin/msfvenom
    distrobox-export --bin /usr/bin/beef-xss
    distrobox-export --bin /usr/bin/setoolkit
    distrobox-export --bin /usr/bin/iaxflood
    distrobox-export --bin /usr/bin/theHarvester
    distrobox-export --bin /usr/bin/maltego
    distrobox-export --bin /usr/bin/dirbuster
"

distrobox create --pull --image docker.io/blackarchlinux/blackarch:latest --name blackarch --yes

distrobox enter blackarch -- bash -c "
    sudo pacman -Syu --noconfirm eternal-scanner cvechecker cve-search dog minikube

    distrobox-export --bin /usr/bin/escan --sudo
    distrobox-export --bin /usr/bin/cvechecker --sudo
    distrobox-export --bin /usr/bin/pullcves --sudo
    distrobox-export --bin /usr/bin/dog
    distrobox-export --bin /usr/bin/minikube
"
'

fi

#Cargo programs
if section_selected "Cargo programs"; then

echo -e "\n------------------------------Cargo programs------------------------------"

cargo install --locked cargo-update
cargo install --locked mdcat
cargo install --locked codevis
cargo install --locked feroxbuster
cargo install --locked ripgrep_all
cargo install --locked bandwhich

fi

#Go programs
if section_selected "Go programs"; then

echo -e "\n------------------------------Go programs------------------------------"

go install github.com/danielmiessler/fabric/cmd/fabric@latest
go install github.com/projectdiscovery/vulnx/v2/cmd/vulnx@latest
go install github.com/jesseduffield/lazydocker@latest

fi

#Pipx programs
if section_selected "Pipx programs"; then

echo -e "\n------------------------------Pipx programs------------------------------"

pipx install git+https://github.com/cddmp/enum4linux-ng.git
pipx install tartube
pipx install "yt-dlp[curl-cffi]"
pipx install exrex
pipx install dool
pipx install git+https://github.com/sc0tfree/mentalist.git
pipx install uv

fi


#Modern CSV
if section_selected "Modern CSV"; then

echo -e "\n------------------------------Modern CSV------------------------------"

wget -qO- https://www.moderncsv.com/release/apt/public.key | sudo gpg --dearmor -o /usr/share/keyrings/moderncsv.gpg
echo "deb [signed-by=/usr/share/keyrings/moderncsv.gpg] https://www.moderncsv.com/release/apt stable main" | sudo tee /etc/apt/sources.list.d/moderncsv.list
sudo apt-get update
sudo apt-get install $no_confirmation moderncsv

fi

#Webcamoid
if section_selected "Webcamoid"; then

echo -e "\n------------------------------Webcamoid------------------------------"

sudo apt-get install $no_confirmation webcamoid qml6-module-qt-labs-settings qml6-module-qt-labs-platform qml6-module-qtquick-controls qml6-module-qtquick-layouts qml6-module-qtcore

fi


#Wireshark configuration
if section_selected "Wireshark configuration"; then

echo -e "\n------------------------------Wireshark configuration------------------------------"

sudo gpasswd -a $USER wireshark

fi


#Git configuration
if section_selected "Git configuration"; then

echo -e "\n------------------------------Git configuration------------------------------"

git config --global core.editor "vim"
git config --global user.name "$git_user_name"
git config --global user.email "$git_user_email"

fi


#Wine
if section_selected "Wine"; then

echo -e "\n------------------------------Wine------------------------------"

sudo dpkg --add-architecture i386
sudo mkdir -pm755 /etc/apt/keyrings

sudo wget -O /etc/apt/keyrings/winehq-archive.key https://dl.winehq.org/wine-builds/winehq.key
sudo wget -NP /etc/apt/sources.list.d/ "https://dl.winehq.org/wine-builds/debian/dists/$(. /etc/os-release && echo "$VERSION_CODENAME")/winehq-$(. /etc/os-release && echo "$VERSION_CODENAME").sources"

sudo apt-get update

sudo apt-get install $no_confirmation --install-recommends winehq-stable winetricks samba gnutls-bin libgnutls30:i386


wine --version
# winecfg

fi


#Charging threshold for laptops
if section_selected "Charging threshold for laptops"; then

echo -e "\n------------------------------Charging threshold for laptops------------------------------"

chassis_type=$(sudo dmidecode --string chassis-type);
if [[ $chassis_type == "Laptop" || $chassis_type == "Notebook" || $chassis_type == "Sub Notebook" ]]; then
    sudo echo 80 | sudo tee /sys/class/power_supply/BAT0/charge_control_end_threshold > /dev/null
    sudo echo -e "# Battery Charge Threshold\n@reboot root echo 80 > /sys/class/power_supply/BAT0/charge_control_end_threshold" | sudo tee -a /etc/crontab
fi

fi


#Latex
if section_selected "Latex"; then

echo -e "\n------------------------------Latex------------------------------"

sudo apt-get install $no_confirmation texlive-full texlive-lang-english texlive-lang-spanish

fi


#Mp3DownTagger
if section_selected "Mp3DownTagger"; then

echo -e "\n------------------------------Mp3DownTagger------------------------------"

cd /home/$USER/Downloads
git clone https://github.com/Tony450/Mp3DownTagger
cd Mp3DownTagger/Installer/GNU\ Linux
chmod +x install.sh
./install.sh
cd ../.. && sudo rm -r Mp3DownTagger
cd

fi

#UFW
if section_selected "UFW"; then

echo -e "\n------------------------------UFW------------------------------"

sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow ssh
sudo ufw allow 1714:1764/tcp                                                                                            #KDE connect
sudo ufw allow 1714:1764/udp                                                                                            #KDE connect
sudo ufw allow 22000/tcp                                                                                                #Syncthing
sudo ufw allow 21027/udp                                                                                                #Syncthing
sudo ufw allow in on virbr0                                                                                             #QEMU/KVM virtual interface
sudo ufw allow out on virbr0                                                                                            #QEMU/KVM virtual interface
sudo ufw default deny forward
sudo ufw route allow in on virbr0                                                                                       #Allow forwarding if it is from or to virbr0
sudo ufw route allow out on virbr0
sudo ufw enable
sudo systemctl enable ufw && sudo systemctl start ufw

fi


#Steganography
if section_selected "Steganography"; then

echo -e "\n------------------------------Steganography------------------------------"

sudo mkdir -p /opt/Steganography
sudo chown -R $USER:$USER /opt/Steganography
cd /opt/Steganography
uv venv --python 3.12 .
git clone https://github.com/Abanteeka/Steganography Steganography
mv Steganography/* .
rm -rf Steganography
source bin/activate
uv pip install opencv-python numpy Pillow pytest-shutil stegano
deactivate
sudo echo -e '#!/bin/bash\n\nsudo /opt/Steganography/bin/python3.12 /opt/Steganography/Steganography.py $1 $2 $3' | sudo tee Steganography > /dev/null
sudo chmod +x Steganography
cd

fi


#Printer drivers
if section_selected "Printer drivers"; then

echo -e "\n------------------------------Printer drivers------------------------------"

sudo dpkg --add-architecture i386
sudo apt-get update

sudo apt-get install $no_confirmation cups hplip system-config-printer

cd /home/$USER/Downloads

wget -c https://download.brother.com/welcome/dlf106048/mfcl2800dwpdrv-4.1.1-0.i386.deb
wget -c https://download.brother.com/welcome/dlf104033/brscan5-1.8.1-0.amd64.deb
wget -c https://download.brother.com/welcome/dlf006652/brscan-skey-0.3.6-0.amd64.deb

sudo apt-get install $no_confirmation ./mfcl2800dwpdrv-4.1.1-0.i386.deb ./brscan5-1.8.1-0.amd64.deb ./brscan-skey-0.3.6-0.amd64.deb

rm -f mfcl2800dwpdrv-4.1.1-0.i386.deb brscan5-1.8.1-0.amd64.deb brscan-skey-0.3.6-0.amd64.deb

sudo lpadmin -x MFCL2800DW
sudo lpadmin -x Brother_MFC_L2800DW

if ! sudo lpadmin -p MFCL2800DW -E \
    -v 'ipps://Brother%20MFC-L2800DW._ipps._tcp.local/' \
    -m everywhere 2>/dev/null; then
    echo "Error: Could not discover the Brother printer. Printer queue was not created." >&2
fi

sudo systemctl enable cups && sudo systemctl start cups

cd

fi


#Nvidia drivers
if section_selected "Nvidia drivers"; then

echo -e "\n------------------------------Nvidia drivers------------------------------"

if [[ $nvidia_drivers = true || $nvidia_drivers = "true" ]]; then

    echo "Warning: If the nouveau kernel module is loaded, reboot after installation finishes to activate the NVIDIA driver."
    sudo env DEBIAN_FRONTEND=noninteractive apt-get install $no_confirmation nvidia-detect
    sudo env DEBIAN_FRONTEND=noninteractive apt-get install $no_confirmation nvidia-driver nvidia-cuda-toolkit nvidia-cuda-dev firmware-misc-nonfree xwayland nvidia-vaapi-driver
    sudo env DEBIAN_FRONTEND=noninteractive apt-get install $no_confirmation linux-headers-$(uname -r)
    sudo env DEBIAN_FRONTEND=noninteractive dpkg-reconfigure -f noninteractive nvidia-kernel-dkms

    sudo cp /etc/default/grub /etc/default/grub.bak

    if ! grep -q "nvidia-drm.modeset=1" /etc/default/grub; then
        sudo sed -i 's/^\(GRUB_CMDLINE_LINUX_DEFAULT="[^"]*\)"/\1 nvidia-drm.modeset=1 nvidia-drm.fbdev=1"/' /etc/default/grub
        sudo update-grub
    fi

fi

fi


#Artificial Intelligence
if section_selected "Artificial Intelligence"; then

echo -e "\n------------------------------Artificial Intelligence------------------------------"

curl -fsSL https://ollama.com/install.sh | sh
pipx install huggingface_hub

sg docker -c 'docker run -d --network=host -v open-webui:/app/backend/data -e OLLAMA_BASE_URL=http://127.0.0.1:11434 --name open-webui --restart always ghcr.io/open-webui/open-webui:main'

ollama pull gemma4
ollama pull deepseek-coder-v3.2
ollama pull qwen3-coder
ollama pull devstral

fi


#SSH configuration
if section_selected "SSH configuration"; then

echo -e "\n------------------------------SSH configuration------------------------------"

sudo sed -i 's/^#PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config

#ssh-keygen -t ed25519 -C ssh_id                                                                                        #On the client machine we create a ssh key

#sudo nvim ~/.ssh/authorized_keys                                                                                       #On the server we have to copy the public key of the client machine (one of the files that the previous command outputted) in this file
#chmod 600 ~/.ssh/authorized_keys

#nvim ~/.ssh/config                                                                                                     #ssh remote_machine_name from the client will start the connection after creating this file on the client
#Host remote_machine_name
#   HostName remote_ip_addr
#   User remote_user
#   IdentityFile ssh_private_key_path
#   Port 22

sudo systemctl restart ssh

fi


#Grafana & Prometheus
if section_selected "Grafana & Prometheus"; then

echo -e "\n------------------------------Grafana & Prometheus------------------------------"

sudo mkdir -p /etc/apt/keyrings/
wget -q -O - https://apt.grafana.com/gpg.key | gpg --dearmor | sudo tee /etc/apt/keyrings/grafana.gpg > /dev/null
echo "deb [signed-by=/etc/apt/keyrings/grafana.gpg] https://apt.grafana.com stable main" | sudo tee -a /etc/apt/sources.list.d/grafana.list

sudo apt-get update
sudo apt-get install $no_confirmation grafana-enterprise

sudo sed -i 's/;http_addr =/http_addr = 127.0.0.1/' /etc/grafana/grafana.ini

sudo systemctl enable grafana-server && sudo systemctl start grafana-server

sudo apt-get install $no_confirmation prometheus prometheus-node-exporter prometheus-alertmanager prometheus-blackbox-exporter

curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey | sudo gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg \
&& curl -s -L https://nvidia.github.io/libnvidia-container/stable/deb/nvidia-container-toolkit.list | \
sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#' | \
sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list

sudo apt-get update
sudo apt-get install $no_confirmation nvidia-container-toolkit

sudo nvidia-ctk runtime configure --runtime=docker
sudo systemctl restart docker

sg docker -c 'docker run --gpus all -p 127.0.0.1:9400:9400 --restart always --name dcgm-exporter nvidia/dcgm-exporter:latest'

echo -e '\n  - job_name: "dcgm_exporter"\n    static_configs:\n      - targets: ["localhost:9400"]' | sudo tee -a /etc/prometheus/prometheus.yml > /dev/null

sudo sed -i 's/ARGS=""/ARGS="--web.listen-address=127.0.0.1:9090"/' /etc/default/prometheus
sudo sed -i 's/ARGS=""/ARGS="--web.listen-address=127.0.0.1:9100"/' /etc/default/prometheus-node-exporter

sudo systemctl enable prometheus && sudo systemctl start prometheus
sudo systemctl enable prometheus-node-exporter && sudo systemctl start prometheus-node-exporter

sudo systemctl enable prometheus-alertmanager && sudo systemctl start prometheus-alertmanager

fi

#Snyk
if section_selected "Snyk"; then

echo -e "\n------------------------------Snyk------------------------------"

curl -Lo snyk https://static.snyk.io/cli/latest/snyk-linux
chmod +x snyk
sudo mv snyk /usr/local/bin/

fi

#Sound driver configuration
if section_selected "Sound driver configuration"; then

echo -e "\n------------------------------Sound driver configuration------------------------------"

echo -e "options snd_hda_intel power_save=0\noptions snd_hda_intel power_save_controller=N" | sudo tee /etc/modprobe.d/audio_disable_powersave.conf > /dev/null

fi

#Power managment
if section_selected "Power managment"; then

echo -e "\n------------------------------Power managment------------------------------"

sudo sed -i "s/^#GOVERNOR=.*/GOVERNOR='powersave'/" /etc/default/cpupower-service.conf

chassis_type=$(sudo dmidecode --string chassis-type)
if [[ $chassis_type == "Laptop" || $chassis_type == "Notebook" || $chassis_type == "Sub Notebook" ]]; then
    sudo snap install auto-cpufreq
    sudo systemctl enable auto-cpufreq && sudo systemctl start auto-cpufreq
fi

fi

#QEMU/KVM
if section_selected "QEMU/KVM"; then

echo -e "\n------------------------------QEMU/KVM------------------------------"

sudo apt-get install $no_confirmation virt-manager qemu-system-gui qemu-system libvirt-daemon-system libvirt-daemon-system-sysv spice-vdagent virtiofsd ebtables dnsmasq bridge-utils

sudo systemctl enable libvirtd && sudo systemctl start libvirtd

sudo usermod -aG libvirt $USER

fi


#Nodejs + npm
if section_selected "Nodejs + npm"; then

echo -e "\n------------------------------Nodejs + npm------------------------------"

curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash -
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.4/install.sh | bash
sudo apt-get install $no_confirmation nodejs

fi


#dbeaver
if section_selected "dbeaver"; then

echo -e "\n------------------------------dbeaver------------------------------"

sudo wget -O /usr/share/keyrings/dbeaver.gpg.key https://dbeaver.io/debs/dbeaver.gpg.key
echo "deb [signed-by=/usr/share/keyrings/dbeaver.gpg.key] https://dbeaver.io/debs/dbeaver-ce /" | sudo tee /etc/apt/sources.list.d/dbeaver.list
sudo apt-get update && sudo apt-get install $no_confirmation dbeaver-ce

fi

#Linux kernel source code
if section_selected "Linux kernel source code"; then

echo -e "\n------------------------------Linux kernel source code------------------------------"

sudo apt-get install $no_confirmation linux-source

fi

#Perl Scripts
if section_selected "Perl Scripts"; then

echo -e "\n------------------------------Perl Scripts------------------------------"

cd /home/$USER/Downloads
git clone https://github.com/trizen/perl-scripts

cd perl-scripts
rm -rf .git
rm -f .gitignore
rm -f LICENSE
rm -f README.md
rm -f update_readme.pl

sudo mkdir -p /opt/scripts/perl-scripts
find . -type f -print0 | while IFS= read -r -d '' file; do
    filename="${file##*/}"

    if [[ -e "/opt/scripts/perl-scripts/$filename" ]]; then
        extension=""
        basename="$filename"

        if [[ "$filename" == *.* ]]; then
            extension=".${filename##*.}"
            basename="${filename%.*}"
        fi

        filename="${basename}_2${extension}"
        counter=3

        while [[ -e "/opt/scripts/perl-scripts/$filename" ]]; do
            filename="${basename}_$counter${extension}"
            ((counter++))
        done
    fi

    sudo cp "$file" "/opt/scripts/perl-scripts/$filename"
    sudo chmod a-x "/opt/scripts/perl-scripts/$filename"
done

cd ..
rm -rf perl-scripts

cd $working_directory

sudo chmod +x Scripts/markdown2pdf.pl
sudo cp -p -f Scripts/markdown2pdf.pl /opt/scripts/perl-scripts/markdown2pdf.pl

cd

fi


#Nvchad
if section_selected "Nvchad"; then

echo -e "\n------------------------------Nvchad------------------------------"

git clone https://github.com/NvChad/starter /home/$USER/.config/nvim && timeout 300 nvim --headless "+Lazy! sync" "+lua require('base46').load_all_highlights()" +qa!

sudo git clone https://github.com/NvChad/starter /root/.config/nvim
sudo -H timeout 300 nvim --headless "+Lazy! sync" +qa!
sudo -H timeout 60 nvim --headless "+lua require('base46').load_all_highlights()" +qa!

sudo updatedb

fi


#Log cleaning
echo -e "\n------------------------------Log cleaning------------------------------"

sudo rm -f ~/wget-log
sudo rm -f ~/wget-log.1
sudo rm -f ~/wget-log.2


#Password timeout
echo -e "\n------------------------------Password timeout------------------------------"

headn=$( sudo head -n -1 /etc/sudoers ); sudo echo "$headn" | sudo tee /etc/sudoers > /dev/null
