#!/bin/bash


if [[ -t 1 ]]; then			# This if block was written by Gemini and polished by me.
  RESET=$'\033[0m'
  BOLD=$'\033[1m'
  DIM=$'\033[2m'
  ITALIC=$'\033[3m'
  UNDERLINE=$'\033[4m'
  INVERSE=$'\033[7m'

  BLACK=$'\033[30m'
  RED=$'\033[31m'
  GREEN=$'\033[32m'
  YELLOW=$'\033[33m'
  BLUE=$'\033[34m'
  MAGENTA=$'\033[35m'
  CYAN=$'\033[36m'
  WHITE=$'\033[37m'

  BRIGHT_BLACK=$'\033[90m'
  BRIGHT_RED=$'\033[91m'
  BRIGHT_GREEN=$'\033[92m'
  BRIGHT_YELLOW=$'\033[93m'
  BRIGHT_BLUE=$'\033[94m'
  BRIGHT_MAGENTA=$'\033[95m'
  BRIGHT_CYAN=$'\033[96m'
  BRIGHT_WHITE=$'\033[97m'

  BG_BLACK=$'\033[40m'
  BG_RED=$'\033[41m'
  BG_GREEN=$'\033[42m'
  BG_YELLOW=$'\033[43m'
  BG_BLUE=$'\033[44m'
  BG_MAGENTA=$'\033[45m'
  BG_CYAN=$'\033[46m'
  BG_WHITE=$'\033[47m'

  CUR_HOME=$'\033[H'
  CUR_SAVE=$'\033[s'
  CUR_RESTORE=$'\033[u'
  CUR_SHOW=$'\033[?25h'
  CUR_UP=$'\033[1A'
  CUR_DOWN=$'\033[1B'
  CUR_RIGHT=$'\033[1C'
  CUR_LEFT=$'\033[1D'
  CUR_HIDE=$'\033[?25l'
  CLR_LINE=$'\033[2K\r'
  CLR_TO_EOL=$'\033[0K'
  CLR_SCREEN=$'\033[2J\033[H'
else
  RESET='' BOLD='' DIM='' ITALIC='' UNDERLINE='' INVERSE=''
  BLACK='' RED='' GREEN='' YELLOW='' BLUE='' MAGENTA='' CYAN='' WHITE=''
  BRIGHT_BLACK='' BRIGHT_RED='' BRIGHT_GREEN='' BRIGHT_YELLOW=''
  BRIGHT_BLUE='' BRIGHT_MAGENTA='' BRIGHT_CYAN='' BRIGHT_WHITE=''
  BG_BLACK='' BG_RED='' BG_GREEN='' BG_YELLOW='' BG_BLUE='' BG_MAGENTA='' BG_CYAN='' BG_WHITE=''
  CUR_HOME='' CUR_SAVE='' CUR_RESTORE='' CUR_HIDE='' CUR_SHOW=''
  CUR_UP='' CUR_DOWN='' CUR_RIGHT='' CUR_LEFT=''
  CLR_LINE='' CLR_TO_EOL='' CLR_SCREEN=''
fi


ver="1.0.0"

end() {
    printf '%s' "${RESET}${CUR_SHOW}"
}

trap end EXIT
main() {
	while [[ $# -gt 0 ]]; do
		showbanner
		case "$1" in
			-h | --help)
				help
				exit 0
				;;
			-s | --search)
				if [[ -z "$2" ]]; then
					printf '%s\n' "${BOLD}${RED}Error:${RESET} ${BRIGHT_WHITE}No search query provided.${RESET}"
					exit 1
				fi
				query="$2"
				search "$query"
				exit 0
				;;
			-v | --version)
				printf '%s\n' "${BOLD}${CYAN}tt-wiki version ${ver}${RESET}"
				exit 0
				;;
			*)
				printf '%s\n' "${BOLD}${RED}Error:${RESET} ${BRIGHT_WHITE}Unknown command: $1${RESET}"
				printf '%s' "${BOLD}${BRIGHT_WHITE}Start interactive mode? (y/n): ${RESET}"
				read -r answer
				if [[ "$answer" =~ ^[Yy]$ ]]; then
					tuimain
				else
					printf '%s\n' "${BOLD}${BRIGHT_RED}Exiting.${RESET}"
					return 1
				fi
				;;
		esac
	done
	if [[ $# -lt 1 ]]; then
		tuimain
	fi
}

showbanner() {
    printf '%s\n' "${BOLD}${CYAN}==============================${BRIGHT_WHITE}"
    printf '%s\n' "          tt-wiki${CYAN}"
    printf '%s\n' "==============================${RESET}"
}
help() {
	printf '%s\n' "${BOLD}${CYAN}Usage:${RESET} ${BRIGHT_WHITE}wiki.sh${RESET} ${BOLD}${CYAN}<command>${RESET}"
	printf '%s\n' "${BOLD}${CYAN}Commands:${RESET}"
	printf '%s\n' "  ${BRIGHT_WHITE}-h${RESET} - Show this help message"
	printf '%s\n' "  ${BRIGHT_WHITE}-s <QUERY>${RESET} - Search the wiki"
	printf '%s\n' "  ${BRIGHT_WHITE}-v${RESET} - Version information"
}
tuimain() {
	printf '%s' "${CUR_HIDE}${CLR_SCREEN}"
	tuitakeinput
}
tuitakeinput() {
	showbanner
	printf '%s' "${BG_BLUE}${BRIGHT_WHITE}Enter your search query: "
	read -r query
	printf '%s' "${RESET}"
	if [[ -z "$query" ]]; then
		printf '%s\n' "${BOLD}${RED}Error:${RESET} ${BRIGHT_WHITE}No search query provided.${RESET}"
		exit 1
	fi
	search "$query"
}

search() {
	local limit=10
	local query="${1:-$query}"
	[[ -n "$query" ]] || { return 0; }

	printf '%s\n' "${BOLD}${CYAN}Searching for:${RESET} ${BRIGHT_WHITE}${query}${RESET}"

	local ver="${VERSION:-0.1.0}"
	local useragent="tt-wiki/${ver} (https://github.com/takoyaki135355-spec/tt-wiki)"

	local resp http_code
	resp=$(curl -sS -L -G -w "\n%{http_code}" \
		-H "User-Agent: ${useragent}" \
		--data-urlencode "action=query" \
		--data-urlencode "list=search" \
		--data-urlencode "srsearch=${query}" \
		--data-urlencode "srlimit=${limit}" \
		--data-urlencode "format=json" \
		"https://en.wikipedia.org/w/api.php")

	http_code="${resp##*$'\n'}"
	body="${resp%$'\n'*}"

	if [[ "$http_code" != "200" ]]; then
		printf 'HTTP %s error from Wikipedia API:\n%s\n' "$http_code" "$body" >&2
		return 1
	fi

	printf '%s\n' "$body" | jq -r '
		.query.search[]? |
		"========================================\nTitle: " + .title
	'
}

main "$@"
