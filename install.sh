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
declare readonly SOURCE_DIR=./src
declare readonly PKGS=./packages
declare readonly LICENSE=./LICENSE
declare readonly README=./README.md
declare readonly SYSTEMED_DIR=${HOME}/.config/systemd/user
declare readonly SYSTEMED_FILE=wps-closer.service
declare readonly AUTOSTART_DIR=${HOME}/.config/autostart
declare readonly DESKTOP_FILE=./wps-closer.desktop
declare readonly SYSTEMED_EXAMPLE_FILE=./wps-closer.service.example
declare readonly MAIN_FILE=${INSTALL_DIR:? err "INSTALL_DIR ${EMPTY_MSG}"}/src/wps_closer/__main__.py
declare readonly RUNNING_FILE=${BIN_DIR}/wps-closer


set -ex
mkdir -vp ${INSTALL_DIR}
mkdir -vp ${BIN_DIR}
mkdir -vp ${SYSTEMED_DIR}

cp -r ${SOURCE_DIR} ${PKGS} ${README} ${LICENSE} ${INSTALL_DIR}/
chmod +x ${MAIN_FILE}
ln -sfrv ${MAIN_FILE} ${RUNNING_FILE}
set +x

sed "s@##HOME##@${HOME}@g" ${SYSTEMED_EXAMPLE_FILE} > ${SYSTEMED_DIR}/${SYSTEMED_FILE}
printf ${BLUE}
cat ${SYSTEMED_DIR}/${SYSTEMED_FILE}
printf ${RESET}
ok "systemd file generates finished:"
warn "path: ${SYSTEMED_DIR}/${SYSTEMED_FILE}"

ok "wps-closer has been installed successfully"

warn "executing: systemctl --user deamon-reload" &&\
systemctl --user daemon-reload

warn "executing: systemctl --user start ${SYSTEMED_FILE}" &&\
systemctl --user start ${SYSTEMED_FILE} &&\

warn "set: autostrat with desktop manager"
cp -vr ${DESKTOP_FILE} ${AUTOSTART_DIR}

info "You can use the following command to check it:"
warn "systemctl --user status ${SYSTEMED_FILE}"
set +e
