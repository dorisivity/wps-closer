#!/usr/bin/env bash


declare readonly BLACK='\033[0;30m'
declare readonly RED='\033[0;31m'
declare readonly GREEN='\033[0;32m'
declare readonly YELLOW='\033[0;33m'
declare readonly BLUE='\033[0;34m'
declare readonly MAGENTA='\033[0;35m'
declare readonly CYAN='\033[0;36m'
declare readonly WHITE='\033[0;37m'
declare readonly RESET='\033[0m'

info(){
  echo -e "${WHITE}$1${RESET}"
}

warn(){
  echo -e "${YELLOW}$1${RESET}"
}

err(){
  echo -e "${RED}$1${RESET}"
}

ok(){
  echo -e "${GREEN}$1${RESET}"
}

declare readonly EMPTY_MSG="cannot be empty"
declare readonly INSTALL_DIR=${HOME}/.local/share/wps-closer
declare readonly BIN_DIR=${HOME}/.local/bin
declare readonly SYSTEMED_DIR=${HOME}/.config/systemd/user
declare readonly SYSTEMED_FILE=wps-closer.service
declare readonly AUTOSTART_DIR=${HOME}/.config/autostart
declare readonly DESKTOP_FILE=wps-closer.desktop
declare readonly RUNNING_FILE=${BIN_DIR}/wps-closer

warn "stoping service"
warn "systemctl --user deamon-reload" &&\
systemctl --user daemon-reload
warn "systemctl --user stop ${SYSTEMED_FILE}" &&\
systemctl --user stop ${SYSTEMED_FILE} &&\
warn "systemctl --user disable ${SYSTEMED_FILE}" &&\
systemctl --user disable ${SYSTEMED_FILE} &&\
warn "systemctl --user deamon-reload" &&\
systemctl --user daemon-reload

info "unlink ${RUNNING_FILE}"
unlink ${RUNNING_FILE}

info "deleting ${INSTALL_DIR}"
rm -rf ${INSTALL_DIR:? err "INSTALL_DIR ${EMPTY_MSG}"}

info "deleting systemd service file ${SYSTEMED_DIR}/${SYSTEMED_FILE}"
rm -r ${SYSTEMED_DIR}/${SYSTEMED_FILE}

info "deleting desktop file ${AUTOSTART_DIR}/${DESKTOP_FILE}"
rm -r ${AUTOSTART_DIR}/${DESKTOP_FILE}

ok "wps-closer has been uninstalled successfully"
