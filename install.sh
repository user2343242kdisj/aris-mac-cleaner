#!/bin/bash

# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║                      ARIS MAC CLEANER - INSTALADOR                            ║
# ║                         por Salvador Reis                                     ║
# ╚══════════════════════════════════════════════════════════════════════════════╝

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
DIM='\033[2m'
NC='\033[0m'

CHECK="✓"
CROSS="✗"
ARROW="→"
BULLET="•"

clear

echo ""
echo -e "${CYAN}╔══════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║${NC}${WHITE}                    ARIS MAC CLEANER v2.0                        ${NC}${CYAN}║${NC}"
echo -e "${CYAN}║${NC}${DIM}                  $(date '+%A, %d %B %Y • %H:%M')                   ${NC}${CYAN}║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════════════════════════╝${NC}"
echo ""

# FASE 1: DIAGNÓSTICO
echo -e "${WHITE}┌─────────────────────────────────────────────────────────────────┐${NC}"
echo -e "${WHITE}│${NC}  ${BLUE}▶ FASE 1: DIAGNÓSTICO DO SISTEMA${NC}                               ${WHITE}│${NC}"
echo -e "${WHITE}└─────────────────────────────────────────────────────────────────┘${NC}"
echo ""

DISK_TOTAL=$(df -h / | tail -1 | awk '{print $2}' | tr -d 'Gi')
DISK_FREE=$(df -h / | tail -1 | awk '{print $4}' | tr -d 'Gi')
DISK_PERCENT=$(df / | tail -1 | awk '{print $5}' | tr -d '%')
DISK_FREE_BYTES=$(df / | tail -1 | awk '{print $4}')

if [ "$DISK_PERCENT" -lt 50 ]; then
    DISK_STATUS="${GREEN}${CHECK} Excelente${NC}"
elif [ "$DISK_PERCENT" -lt 80 ]; then
    DISK_STATUS="${YELLOW}! Atenção${NC}"
else
    DISK_STATUS="${RED}${CROSS} Crítico${NC}"
fi

RAM_FREE_PERCENT=$(memory_pressure 2>/dev/null | grep 'System-wide' | awk '{print $5}' | tr -d '%')
RAM_USED_PERCENT=$((100 - RAM_FREE_PERCENT))

if [ "$RAM_USED_PERCENT" -lt 70 ]; then
    RAM_STATUS="${GREEN}${CHECK} OK${NC}"
elif [ "$RAM_USED_PERCENT" -lt 90 ]; then
    RAM_STATUS="${YELLOW}! Pressão${NC}"
else
    RAM_STATUS="${RED}${CROSS} Crítico${NC}"
fi

SWAP_USED=$(sysctl vm.swapusage 2>/dev/null | awk '{print $7}' | tr -d 'M')
SWAP_USED_INT=${SWAP_USED%.*}

if [ "$SWAP_USED_INT" -lt 2000 ]; then
    SWAP_STATUS="${GREEN}${CHECK} OK${NC}"
elif [ "$SWAP_USED_INT" -lt 8000 ]; then
    SWAP_STATUS="${YELLOW}! Alto${NC}"
else
    SWAP_STATUS="${RED}${CROSS} Crítico${NC}"
fi

CPU_IDLE=$(top -l 1 | grep "CPU usage" | awk '{print $7}' | tr -d '%')
CPU_USED=$((100 - ${CPU_IDLE%.*}))

if [ "$CPU_USED" -lt 50 ]; then
    CPU_STATUS="${GREEN}${CHECK} OK${NC}"
elif [ "$CPU_USED" -lt 80 ]; then
    CPU_STATUS="${YELLOW}! Ocupado${NC}"
else
    CPU_STATUS="${RED}${CROSS} Sobrecarregado${NC}"
fi

echo -e "  ${BULLET} ${WHITE}Disco${NC}      ${DISK_FREE}GB livres de ${DISK_TOTAL}GB    ${DISK_STATUS}"
echo -e "  ${BULLET} ${WHITE}RAM${NC}        ${RAM_USED_PERCENT}% em uso                  ${RAM_STATUS}"
echo -e "  ${BULLET} ${WHITE}Swap${NC}       ${SWAP_USED_INT}MB em uso               ${SWAP_STATUS}"
echo -e "  ${BULLET} ${WHITE}CPU${NC}        ${CPU_USED}% em uso                 ${CPU_STATUS}"
echo ""

# FASE 2: ANÁLISE
echo -e "${WHITE}┌─────────────────────────────────────────────────────────────────┐${NC}"
echo -e "${WHITE}│${NC}  ${BLUE}▶ FASE 2: ANÁLISE DE LIMPEZA${NC}                                   ${WHITE}│${NC}"
echo -e "${WHITE}└─────────────────────────────────────────────────────────────────┘${NC}"
echo ""

TOTAL_CLEAN=0

check_size() {
    local path="$1"
    local name="$2"
    if [ -d "$path" ] || [ -f "$path" ]; then
        local size=$(du -sm "$path" 2>/dev/null | awk '{print $1}')
        if [ ! -z "$size" ] && [ "$size" -gt 0 ]; then
            TOTAL_CLEAN=$((TOTAL_CLEAN + size))
            printf "  ${BULLET} %-25s ${DIM}%6s MB${NC}\n" "$name" "$size"
        fi
    fi
}

check_size ~/Library/Caches/Google "Google Cache"
check_size ~/Library/Caches/com.spotify.client "Spotify Cache"
check_size ~/Library/Caches/CocoaPods "CocoaPods Cache"
check_size ~/Library/Caches/Homebrew "Homebrew Cache"
check_size ~/Library/Caches/typescript "TypeScript Cache"
check_size ~/Library/Caches/node-gyp "Node-gyp Cache"
check_size ~/Library/Caches/pip "Pip Cache"
check_size ~/Library/Caches/yarn "Yarn Cache"
check_size ~/Library/Caches/pnpm "pnpm Cache"
check_size ~/.npm "npm Cache"
check_size ~/Library/Application\ Support/Code/User/workspaceStorage "VS Code Storage"
check_size ~/Library/Developer/Xcode/DerivedData "Xcode DerivedData"

if [ -d ~/.local/share/claude/versions/ ]; then
    CLAUDE_OLD=$(cd ~/.local/share/claude/versions/ && ls -t | tail -n +2 | xargs du -sm 2>/dev/null | awk '{sum+=$1} END {print sum}')
    if [ ! -z "$CLAUDE_OLD" ] && [ "$CLAUDE_OLD" -gt 0 ]; then
        TOTAL_CLEAN=$((TOTAL_CLEAN + CLAUDE_OLD))
        printf "  ${BULLET} %-25s ${DIM}%6s MB${NC}\n" "Claude (versões antigas)" "$CLAUDE_OLD"
    fi
fi

echo ""
echo -e "  ${ARROW} ${WHITE}Total a libertar:${NC} ${GREEN}~$((TOTAL_CLEAN / 1024)) GB${NC} ${DIM}(${TOTAL_CLEAN} MB)${NC}"
echo ""

# FASE 3: LIMPEZA
echo -e "${WHITE}┌─────────────────────────────────────────────────────────────────┐${NC}"
echo -e "${WHITE}│${NC}  ${BLUE}▶ FASE 3: LIMPEZA EM PROGRESSO${NC}                                 ${WHITE}│${NC}"
echo -e "${WHITE}└─────────────────────────────────────────────────────────────────┘${NC}"
echo ""

clean_item() {
    local path="$1"
    local name="$2"
    if [ -d "$path" ] || [ -f "$path" ]; then
        rm -rf "$path" 2>/dev/null
        echo -e "  ${GREEN}${CHECK}${NC} $name"
    fi
}

npm cache clean --force 2>/dev/null && echo -e "  ${GREEN}${CHECK}${NC} npm cache"

clean_item ~/Library/Caches/Google "Google Cache"
clean_item ~/Library/Caches/com.spotify.client "Spotify Cache"
clean_item ~/Library/Caches/CocoaPods "CocoaPods Cache"
clean_item ~/Library/Caches/Homebrew "Homebrew Cache"
clean_item ~/Library/Caches/typescript "TypeScript Cache"
clean_item ~/Library/Caches/node-gyp "Node-gyp Cache"
clean_item ~/Library/Caches/pip "Pip Cache"
clean_item ~/Library/Caches/yarn "Yarn Cache"
clean_item ~/Library/Caches/pnpm "pnpm Cache"
clean_item ~/Library/Application\ Support/Code/User/workspaceStorage "VS Code Storage"
clean_item ~/Library/Developer/Xcode/DerivedData "Xcode DerivedData"
clean_item ~/Library/Application\ Support/Google/GoogleUpdater/crx_cache "Google Updater"
clean_item ~/Library/Application\ Support/Google/Chrome/component_crx_cache "Chrome Components"

if [ -d ~/.local/share/claude/versions/ ]; then
    cd ~/.local/share/claude/versions/
    REMOVED=$(ls -t | tail -n +2 | wc -l | tr -d ' ')
    ls -t | tail -n +2 | xargs rm -rf 2>/dev/null
    if [ "$REMOVED" -gt 0 ]; then
        echo -e "  ${GREEN}${CHECK}${NC} Claude (${REMOVED} versões antigas)"
    fi
fi

find ~/Downloads -name "*.dmg" -mtime +7 -delete 2>/dev/null
rm -rf ~/Library/Logs/*.log 2>/dev/null
echo -e "  ${GREEN}${CHECK}${NC} Logs e downloads antigos"

echo ""

# FASE 4: RESULTADO
DISK_FREE_AFTER=$(df / | tail -1 | awk '{print $4}')
FREED=$(( (DISK_FREE_AFTER - DISK_FREE_BYTES) / 1024 / 1024 ))
DISK_FREE_GB_AFTER=$(df -h / | tail -1 | awk '{print $4}')
DISK_PERCENT_AFTER=$(df / | tail -1 | awk '{print $5}' | tr -d '%')

HEALTH_SCORE=100
[ "$DISK_PERCENT_AFTER" -gt 80 ] && HEALTH_SCORE=$((HEALTH_SCORE - 30))
[ "$DISK_PERCENT_AFTER" -gt 60 ] && HEALTH_SCORE=$((HEALTH_SCORE - 10))
[ "$RAM_USED_PERCENT" -gt 90 ] && HEALTH_SCORE=$((HEALTH_SCORE - 30))
[ "$RAM_USED_PERCENT" -gt 70 ] && HEALTH_SCORE=$((HEALTH_SCORE - 10))
[ "$SWAP_USED_INT" -gt 8000 ] && HEALTH_SCORE=$((HEALTH_SCORE - 20))
[ "$SWAP_USED_INT" -gt 4000 ] && HEALTH_SCORE=$((HEALTH_SCORE - 10))

if [ "$HEALTH_SCORE" -ge 80 ]; then
    HEALTH_COLOR=$GREEN
    HEALTH_TEXT="Excelente"
elif [ "$HEALTH_SCORE" -ge 60 ]; then
    HEALTH_COLOR=$YELLOW
    HEALTH_TEXT="Bom"
else
    HEALTH_COLOR=$RED
    HEALTH_TEXT="Atenção"
fi

echo -e "${CYAN}╔══════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║${NC}${WHITE}                         RELATÓRIO FINAL                          ${NC}${CYAN}║${NC}"
echo -e "${CYAN}╠══════════════════════════════════════════════════════════════════╣${NC}"
echo -e "${CYAN}║${NC}                                                                  ${CYAN}║${NC}"
echo -e "${CYAN}║${NC}   ${WHITE}Disco${NC}                                                         ${CYAN}║${NC}"
echo -e "${CYAN}║${NC}   ${ARROW} Disponível: ${GREEN}${DISK_FREE_GB_AFTER}${NC}                                       ${CYAN}║${NC}"
if [ "$FREED" -gt 0 ]; then
echo -e "${CYAN}║${NC}   ${ARROW} Libertado:  ${GREEN}+${FREED} GB${NC}                                        ${CYAN}║${NC}"
fi
echo -e "${CYAN}║${NC}                                                                  ${CYAN}║${NC}"
echo -e "${CYAN}║${NC}   ${WHITE}Health Score${NC}                                                  ${CYAN}║${NC}"
echo -e "${CYAN}║${NC}   ${ARROW} ${HEALTH_COLOR}${HEALTH_SCORE}/100 - ${HEALTH_TEXT}${NC}                                       ${CYAN}║${NC}"
echo -e "${CYAN}║${NC}                                                                  ${CYAN}║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════════════════════════╝${NC}"
echo ""

if [ "$SWAP_USED_INT" -gt 5000 ] || [ "$RAM_USED_PERCENT" -gt 85 ]; then
    echo -e "${YELLOW}⚠ Recomendação: Reinicia o Mac para limpar memória${NC}"
    echo ""
fi

echo -e "${GREEN}✓ Pronto para trabalhar!${NC}"
echo ""
echo -e "${DIM}por Salvador Reis • github.com/salvadorreis${NC}"
echo ""
