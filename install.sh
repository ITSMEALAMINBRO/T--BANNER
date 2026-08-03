#!/bin/bash
clear

# ===== Create folder =====
mkdir -p $HOME/.T--BANNER
mkdir -p $HOME/.Tb
mkdir -p $HOME/.toolx

# ===== Define color =====
r='\033[1;91m'
p='\033[1;95m'
y='\033[1;93m'
g='\033[1;92m'
n='\033[1;0m'
b='\033[1;94m'
c='\033[1;96m'

# ===== Symbol =====
X='\033[1;92m[\033[1;00m✦\033[1;92m]\033[1;96m'
D='\033[1;92m[\033[1;00m•\033[1;92m]\033[1;93m'
E='\033[1;92m[\033[1;00m✗\033[1;92m]\033[1;91m'
A='\033[1;92m[\033[1;00m+\033[1;92m]\033[1;92m'
C='\033[1;92m[\033[1;00m</>\033[1;92m]\033[92m'

# ===== Device Detection =====
if command -v getprop &>/dev/null; then
    MODEL=$(getprop ro.product.model)
    VENDOR=$(getprop ro.product.manufacturer)
fi
devicename="${VENDOR} ${MODEL}"

# ===== Exit Function =====
exit_script() {
    clear
    echo -e "${c}              (\_/)"
    echo -e "              (${y}^_^${c})     ${A} ${g}See you later!${c}"
    echo -e "             ⊂(___)つ  ⋆ʚ₊✧ ɞ⋆"
    echo -e "\n ${g}[${n}✦${g}] ${c}Exiting T--BANNER${n}"
    cd "$HOME"
    kill -9 $PPID 2>/dev/null
    exit 0
}

# ===== Dependency check =====
if ! command -v tput &>/dev/null; then
    echo -e " ${C} ${g}Installing required tools...${n}"
    if [ -d "/data/data/com.termux/files/usr/" ]; then
        pkg install ncurses-utils -y >/dev/null 2>&1
    else
        sudo apt install ncurses-bin -y >/dev/null 2>&1 || true
    fi
    clear
fi

if ! command -v curl &>/dev/null; then
    if [ -d "/data/data/com.termux/files/usr/" ]; then
        pkg install curl -y >/dev/null 2>&1
    else
        sudo apt install curl -y >/dev/null 2>&1 || true
    fi
    clear
fi

trap exit_script SIGINT SIGTSTP

# ===== Spinner function =====
spin() {
    echo
    local delay=0.40
    local spinner=('█▄▄▄▄' '▄█▄▄▄' '▄▄█▄▄' '▄▄▄█▄' '▄▄▄▄█')
    
    show_spinner() {
        local pid=$!
        while ps -p $pid > /dev/null 2>&1; do
            for i in "${spinner[@]}"; do
                tput civis
                echo -ne "\033[1;96m\r [+] Installing $1... \e[33m[\033[1;92m$i\033[1;93m]\033[1;0m   "
                sleep $delay
                printf "\b\b\b\b\b\b\b\b"
            done
        done
        printf "   \b\b\b\b\b"
        tput cnorm
        printf "\e[1;93m [✓ Done]\e[0m\n"
        echo
        sleep 0.5
    }
    
    apt update >/dev/null 2>&1
    apt upgrade -y >/dev/null 2>&1
    
    packages=("git" "python" "ncurses-utils" "jq" "figlet" "termux-api" "lsd" "zsh" "ruby" "exa")
    for package in "${packages[@]}"; do
        if ! dpkg-query -W -f='${Status}' "$package" 2>/dev/null | grep -q "ok installed"; then
            pkg install "$package" -y >/dev/null 2>&1 &
            show_spinner "$package"
        fi
    done
    
    if ! command -v lolcat >/dev/null 2>&1 || ! pip show lolcat >/dev/null 2>&1; then
        pip install lolcat >/dev/null 2>&1 &
        show_spinner "lolcat (pip)"
    fi
    
    rm -rf /data/data/com.termux/files/usr/bin/chat >/dev/null 2>&1
    
    if [ ! -d "$HOME/.toolx/" ]; then
        mkdir -p "$HOME/.toolx"
    fi
    
    if [ ! -d "$HOME/.oh-my-zsh" ]; then
        git clone https://github.com/ohmyzsh/ohmyzsh.git ~/.oh-my-zsh >/dev/null 2>&1 &
        show_spinner "oh-my-zsh"
    fi
    
    if [ "$SHELL" != "/data/data/com.termux/files/usr/bin/zsh" ]; then
        chsh -s zsh >/dev/null 2>&1 &
        show_spinner "zsh (default shell)"
    fi
    
    if [ ! -f "$HOME/.zshrc" ]; then
        rm -rf ~/.zshrc >/dev/null 2>&1
        cp ~/.oh-my-zsh/templates/zshrc.zsh-template ~/.zshrc &
        show_spinner "zshrc"
    fi
    
    if [ ! -d "$HOME/.oh-my-zsh/plugins/zsh-autosuggestions" ]; then
        git clone https://github.com/zsh-users/zsh-autosuggestions $HOME/.oh-my-zsh/plugins/zsh-autosuggestions >/dev/null 2>&1 &
        show_spinner "zsh-autosuggestions"
    fi
    
    if [ ! -d "$HOME/.oh-my-zsh/plugins/zsh-syntax-highlighting" ]; then
        git clone https://github.com/zsh-users/zsh-syntax-highlighting.git $HOME/.oh-my-zsh/plugins/zsh-syntax-highlighting >/dev/null 2>&1 &
        show_spinner "zsh-syntax-highlighting"
    fi
}

# ===== Termux Path setup =====
setup_termux_paths() {
    mkdir -p $HOME/.toolx
    ht="$HOME/.termux"
    htf="$ht/font.ttf"
    htc="$ht/colors.properties"
    
    [ ! -f "$htf" ] && cp $HOME/T--BANNER/files/font.ttf "$ht" 2>/dev/null
    [ ! -f "$htc" ] && cp $HOME/T--BANNER/files/colors.properties "$ht" 2>/dev/null
    
    mv $HOME/T--BANNER/files/chat $HOME/.toolx/ 2>/dev/null
    chmod +x $HOME/.toolx/chat 2>/dev/null
    mv $HOME/T--BANNER/files/unstall $HOME/.toolx/ 2>/dev/null
    chmod +x $HOME/.toolx/unstall 2>/dev/null
    mv $HOME/T--BANNER/files/bname $HOME/.toolx/ 2>/dev/null
    chmod +x $HOME/.toolx/bname 2>/dev/null
    mv $HOME/T--BANNER/files/simu $PREFIX/bin/ 2>/dev/null
    chmod +x $PREFIX/bin/simu 2>/dev/null
    mv $HOME/T--BANNER/files/dev $HOME/.toolx/ 2>/dev/null
    chmod +x $HOME/.toolx/dev 2>/dev/null
    mv $HOME/T--BANNER/files/update $HOME/.toolx/ 2>/dev/null
    chmod +x $HOME/.toolx/update 2>/dev/null
    mv $HOME/T--BANNER/files/help $HOME/.toolx/ 2>/dev/null
    chmod +x $HOME/.toolx/help 2>/dev/null
    mv $HOME/T--BANNER/files/code $PREFIX/bin/ 2>/dev/null
    chmod +x $PREFIX/bin/code 2>/dev/null
    
    termux-reload-settings 2>/dev/null
}

# ===== Internet check =====
netcheck() {
    clear
    echo -e "${c}                        (\_/)"
    echo -e "                        (${y}^_^${c})"
    echo -e "                       ⊂(___)つ"
    echo
    echo -e "${g}  ╔════════════════════════╗"
    echo -e "${g}  ║ ${n}</>  ${c}T--BANNER${g}   ║"
    echo -e "${g}  ╚════════════════════════╝"
    echo -e "${g}╔════════════════════════════════════════════════════════════╗"
    echo -e "${g}║  ${y} Checking Internet Connection... ${g}                     ║"
    echo -e "${g}╚════════════════════════════════════════════════════════════╝${n}"
    
    while true; do
        curl --silent --head --fail https://github.com > /dev/null
        if [ "$?" != 0 ]; then
            echo -e "              ${g}╔════════════════════╗"
            echo -e "              ${g}║${C} ${r}No Internet ${g}║"
            echo -e "              ${g}╚════════════════════╝"
            sleep 2.5
        else
            break
        fi
    done
    clear
}

# ===== Banner =====
banner() {
    clear
    echo
    echo -e "${c}    ╔═══════════════════════════════════╗"
    echo -e "${c}    ║   ${g}T--BANNER INSTALLER ${c}              ║"
    echo -e "${c}    ║   ${y}Device: ${g}${VENDOR} ${MODEL}${c}     ║"
    echo -e "${c}    ╚═══════════════════════════════════╝"
    echo
    echo -e "${g}    ╔═══════════════════════════════════╗"
    echo -e "${g}    ║   ${c}⚡ Starting Installation... ${g}  ║"
    echo -e "${g}    ╚═══════════════════════════════════╝"
    echo
}

# ===== Enter the username =====
username() {
    clear
    echo
    echo -e "${c}              (\_/)"
    echo -e "              (${y}^_^${c})     ${A} ${g}Hey dear${c}"
    echo -e "             ⊂(___)つ  ⋆ʚ₊✧ ɞ⋆"
    echo
    echo -e " ${A} ${c}Please Enter Your ${g}Banner Name${c}"
    echo
    
    while true; do
        read -p "$(echo -e ${c}${A}──[Enter Your Name]────► ${n})" name
        echo
        
        if [[ -z "$name" ]]; then
            echo -e " ${E} ${r}Name cannot be empty!${c}"
            echo
            continue
        fi
        
        if [[ ! "$name" =~ ^[a-zA-Z0-9[:space:]-]+$ ]]; then
            echo -e " ${E} ${r}Invalid Input! Use letters, numbers, hyphens & spaces only.${c}"
            echo
            continue
        fi
        
        name="${name^^}"
        name="${name// /-}"
        
        len=${#name}
        if [[ $len -ge 1 && $len -le 8 ]]; then
            break
        else
            echo -e " ${E} ${r}Name must be between ${g}1 and 8${r} characters. Current length: ${g}$len${c}"
            echo
        fi
    done
    
    if [ -d "/data/data/com.termux/files/usr/" ]; then
        D1="$HOME/.termux"
    else
        D1="$HOME/.T--BANNER"
        mkdir -p "$D1"
    fi
    
    USERNAME_FILE="$D1/usernames.txt"
    INPUT_FILE="$HOME/T--BANNER/files/.zshrc"
    THEME_INPUT="$HOME/T--BANNER/files/.t--banner.zsh-theme"
    OUTPUT_ZSHRC="$HOME/.zshrc"
    OUTPUT_THEME="$HOME/.oh-my-zsh/themes/t--banner.zsh-theme"
    TEMP_FILE="$HOME/temp.zshrc"
    
    if [ -f "$INPUT_FILE" ] && [ -f "$THEME_INPUT" ]; then
        sed "s/TB/$name/g" "$INPUT_FILE" > "$TEMP_FILE"
        sed "s/TB/$name/g" "$THEME_INPUT" > "$OUTPUT_THEME"
        
        if [[ $? -eq 0 ]]; then
            mv "$TEMP_FILE" "$OUTPUT_ZSHRC"
            clear
            echo
            echo -e "		        ${g}Hey ${y}$name"
            echo -e "${c}              (\_/)"
            echo -e "              (${y}^_^${c})     ${g}T--BANNER is Ready!${c}"
            echo -e "             ⊂(___)つ  ⋆ʚ₊✧ ɞ⋆"
            echo
            echo -e " ${A} ${c}Your Banner created ${g}Successfully!${c}"
            echo
            sleep 1
        else
            echo -e " ${E} ${r}Error occurred while processing the file."
            sleep 1
            rm -f "$TEMP_FILE"
        fi
    else
        echo -e " ${E} ${r}Required files not found!"
        sleep 2
    fi
    clear
}

# ===== Original installation function =====
setupx() {
    netcheck
    banner
    
    if [ -d "/data/data/com.termux/files/usr/" ]; then
        echo -e " ${C} ${y}Detected Termux on Android!${n}"
        echo -e " ${A} ${g}Installing packages...${n}"
        spin
    else
        echo -e " ${C} ${y}Detected Linux System!${n}"
        echo -e " ${A} ${g}Installing packages...${n}"
        linux_spin
    fi
    
    if [ -d "$HOME/T--BANNER" ]; then
        clear
        banner
        echo -e " ${A} ${p}Installation Completed!${n}"
        echo -e " ${A} ${g}Setting up your system...${n}"
        
        if [ -d "/data/data/com.termux/files/usr/" ]; then
            setup_termux_paths
        else
            setup_linux_paths
        fi
        
        username
        clear
        banner
        echo -e " ${C} ${c}Type ${g}exit ${c}and restart your terminal!${n}"
        echo
        sleep 3
        cd "$HOME"
        kill -9 $PPID 2>/dev/null
        exit 0
    else
        clear
        banner
        echo -e " ${E} ${r}T--BANNER folder not found!${n}"
        sleep 3
        exit
    fi
}

# ===== Main Menu =====
main_menu() {
    while true; do
        clear
        
        # ===== টুলের তথ্য =====
        echo -e "${c}╔══════════════════════════════════════════╗"
        echo -e "${c}║${g}        TERMUX SETUP TOOL              ${c}║"
        echo -e "${c}╠══════════════════════════════════════════╣"
        echo -e "${c}║${g}  TOOL'S NAME  ${c}▶ ${y}TERMUX SETUP TOOL${c}   ║"
        echo -e "${c}║${g}  VERSION      ${c}▶ ${y}1.0${c}                  ║"
        echo -e "${c}║${g}  AUTHOR       ${c}▶ ${y}MOHAMMAD ALAMIN${c}       ║"
        echo -e "${c}║${g}  GITHUB       ${c}▶ ${y}ALAMIN2K7${c}             ║"
        echo -e "${c}║${g}  TELEGRAM     ${c}▶ ${y}ALAMIN2K7${c}             ║"
        echo -e "${c}╚══════════════════════════════════════════╝${n}"
        
        echo
        
        # ===== ইউজারের ইনফো =====
        IP=$(curl -s --connect-timeout 3 ifconfig.me 2>/dev/null || echo "Unknown")
        TIME=$(date +"%I:%M %p")
        DATE=$(date +"%d/%B/%Y")
        
        echo -e "${c}╔══════════════════════════════════════════╗"
        echo -e "${c}║${g}        YOUR INFO                      ${c}║"
        echo -e "${c}╠══════════════════════════════════════════╣"
        echo -e "${c}║${g}  YOUR IP     ${c}▶ ${y}${IP}${c}     ║"
        echo -e "${c}║${g}  TODAY TIME  ${c}▶ ${y}${TIME}${c}            ║"
        echo -e "${c}║${g}  TODAY DATE  ${c}▶ ${y}${DATE}${c}      ║"
        echo -e "${c}╚══════════════════════════════════════════╝${n}"
        
        echo
        
        # ===== মেইন মেনু =====
        echo -e "${c}╔══════════════════════════════════════════╗"
        echo -e "${c}║${g}        MAIN MENU                     ${c}║"
        echo -e "${c}╠══════════════════════════════════════════╣"
        echo -e "${c}║${g}  [${c}01${g}/${c}A${g}] ${c}TERMUX PKG SETUP${c}            ║"
        echo -e "${c}║${g}  [${c}02${g}/${c}B${g}] ${c}ADD BANNER IN TERMUX${c}       ║"
        echo -e "${c}║${g}  [${c}03${g}/${c}C${g}] ${c}REPORT FOR ANY BUGS${c}       ║"
        echo -e "${c}║${g}  [${c}00${g}/${c}X${g}] ${c}EXIT PROGRAMME${c}            ║"
        echo -e "${c}╚══════════════════════════════════════════╝${n}"
        
        echo
        echo -ne " ${g}┌─╼[${c}Choose Option${g}]────► ${n}"
        read -r choice
        
        case $choice in
            1|01|A|a)
                clear
                echo -e " ${A} ${g}Starting TERMUX PKG SETUP...${n}"
                sleep 1
                setupx
                break
                ;;
            2|02|B|b)
                clear
                echo -e " ${A} ${g}Starting ADD BANNER IN TERMUX...${n}"
                sleep 1
                # বাহিরের টুল চালাবে
                if [ -d "$HOME/T--BANNER" ]; then
                    cd "$HOME/T--BANNER" && bash install.sh
                else
                    echo -e " ${E} ${r}T--BANNER folder not found!${n}"
                    sleep 2
                fi
                ;;
            3|03|C|c)
                clear
                echo -e " ${A} ${g}Opening Telegram for Bug Report...${n}"
                sleep 1
                if command -v termux-open >/dev/null 2>&1; then
                    termux-open "https://t.me/ALAMIN2K7"
                elif command -v xdg-open >/dev/null 2>&1; then
                    xdg-open "https://t.me/ALAMIN2K7"
                else
                    echo -e " ${E} ${r}Could not open browser.${n}"
                    sleep 2
                fi
                ;;
            0|00|X|x)
                clear
                echo -e "${c}              (\_/)"
                echo -e "              (${y}^_^${c})     ${A} ${g}Goodbye!${c}"
                echo -e "             ⊂(___)つ  ⋆ʚ₊✧ ɞ⋆"
                echo
                echo -e " ${g}[${n}✦${g}] ${c}EXIT DONE! THANKS FOR USING.${n}"
                sleep 1
                exit 0
                ;;
            *)
                echo -e " ${E} ${r}Invalid option! Please choose 0, 1, 2 or 3.${n}"
                sleep 1.5
                ;;
        esac
    done
}

# ===== Script start =====
clear
echo -e "${g}╔════════════════════════════════════╗"
echo -e "${g}║   ${c}T--BANNER INSTALLER ${g}                ║"
echo -e "${g}║   ${y}Starting in 3 seconds... ${g}        ║"
echo -e "${g}╚════════════════════════════════════╝${n}"
sleep 3

main_menu