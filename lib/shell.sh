# shellcheck shell=bash
# Mission shell: a normal bash (with the student's ~/.bashrc) plus a check after every command.
# Started by `learn MISSION` as: bash --rcfile lib/shell.sh -i (LC_DIR and LC_MISSION in the environment).

# shellcheck source=/dev/null
[ -f "$HOME/.bashrc" ] && source "$HOME/.bashrc"
# shellcheck source=lib/common.sh
source "$LC_DIR/lib/common.sh"
# shellcheck source=/dev/null
source "$(lc_mission_file "$LC_MISSION")"

export LC_MISSION
HISTCONTROL=          # every command goes to history, even a repeated one
unset HISTTIMEFORMAT
LC_SANDBOX="$LC_SANDBOX_ROOT/$LC_MISSION"
LC_LAST_NR=$(history 1 | awk '{print $1}')
LC_FAILS=0
cd "$LC_SANDBOX" || return

lc_ps1() {
	local t; t=$(lc_current "$LC_MISSION")
	((t > MISSION_TASKS)) && t=$MISSION_TASKS
	printf '[%s %s/%s]' "$LC_MISSION" "$t" "$MISSION_TASKS"
}
PS1="\[$LC_C_TAG\]\$(lc_ps1)\[$LC_C_RESET\] $PS1"

# Wait for Enter before the screen is cleared (only when a person is typing).
lc_pause() {
	[ -t 0 ] || return 0
	printf '\nSpausk %s, kad tęstum...' "$(lc_cmd Enter)"
	read -rs
	printf '\n'
}

# Show the current task on a clean screen: bar, context, goal, help line.
lc_show() {
	local t; t=$(lc_current "$LC_MISSION")
	[ -t 1 ] && clear
	if ((t > MISSION_TASKS)); then
		lc_finish
		return
	fi
	lc_bar "ŽINGSNIS $t IŠ $MISSION_TASKS" "$MISSION_TITLE"
	printf '\n'
	"t${t}_text"
	printf '\n%s -- užuomina, %s -- parodyti žingsnį dar kartą, %s -- pažanga, %s -- praleisti\n\n' "$(lc_cmd hint)" "$(lc_cmd task)" "$(lc_cmd progress)" "$(lc_cmd skip)"
}

lc_finish() {
	local ok skipped
	ok=$(grep -c ' ok ' "$LC_STATE/$LC_MISSION/progress" || true)
	skipped=$(grep -c ' skipped ' "$LC_STATE/$LC_MISSION/progress" || true)
	lc_bar "UŽDUOTIS ATLIKTA" "$MISSION_TITLE"
	printf '\nAtlikta žingsnių: %s, praleista: %s.\n' "$ok" "$skipped"
	lc_learned "$LC_MISSION"
	printf '\nŠį sąrašą bet kada pamatysi: %s\n' "$(lc_cmd learn progress "$LC_MISSION")"
	[ -n "$(lc_config_get name)" ] && [ -n "$(lc_report_url)" ] && printf 'Rezultatai išsiųsti mokytojui.\n'
	printf 'Įvesk %s, kad baigtum.\n\n' "$(lc_cmd exit)"
}

# lc_record STATUS COMMAND: progress line, and the command used for the step (shown by learn progress).
lc_record() {
	local t; t=$(lc_current "$LC_MISSION")
	printf '%s\t%s\n' "$t" "$2" >> "$LC_STATE/$LC_MISSION/commands"
	printf '%s %s %s\n' "$t" "$1" "$(date '+%F %T')" >> "$LC_STATE/$LC_MISSION/progress"
	LC_FAILS=0
	lc_report_bg "$LC_MISSION"
}

# The solution of step N without the "(tada: answer ...)" note.
lc_solution_command() {
	local sol="t${1}_solution" text
	text=$(lc_decode "${!sol}")
	printf '%s' "${text%%  (*}"
}

# Hints and solutions are stored base64-encoded so they are not readable at a glance.
lc_decode() { printf '%s' "$1" | base64 -d 2>/dev/null; }

# Commands available during a mission.
task() { lc_show; }
progress() { lc_progress "$LC_MISSION"; }
skip() {
	local t; t=$(lc_current "$LC_MISSION")
	((t > MISSION_TASKS)) && return
	local sol="t${t}_solution"
	printf '%s %s\n' "$(lc_label "$LC_C_HELP" PRALEISTA)" "Sprendimas buvo: $(lc_cmd "$(lc_decode "${!sol}")")"
	lc_record skipped "$(lc_solution_command "$t")"
	lc_pause
	lc_show
}
answer() { :; }   # the answer is read by the check after the command
# hint: the same help as after a wrong attempt -- first the hint, then the command (shares LC_FAILS).
hint() {
	local t; t=$(lc_current "$LC_MISSION")
	((t > MISSION_TASKS)) && return
	LC_FAILS=$((LC_FAILS + 1))
	lc_help_step "$t"
}

# lc_help_step N: after the 1st wrong attempt (or hint) the hint, after more -- the command.
lc_help_step() {
	if ((LC_FAILS == 1)); then
		local hint="t${1}_hint"
		printf '\n%s %s\n\n' "$(lc_label "$LC_C_HELP" UŽUOMINA)" "$(lc_decode "${!hint}")"
	else
		local sol="t${1}_solution"
		printf '\n%s %s\n\n' "$(lc_label "$LC_C_HELP" ĮVESK)" "$(lc_cmd "$(lc_decode "${!sol}")")"
	fi
}

# Check after every command (PROMPT_COMMAND).
_lc_after_command() {
	local status=$? nr line t rc
	nr=$(history 1 | awk '{print $1}')
	{ [ -z "$nr" ] || [ "$nr" = "$LC_LAST_NR" ]; } && return
	LC_LAST_NR=$nr
	line=$(history 1 | sed -E 's/^ *[0-9]+\*? *//')
	t=$(lc_current "$LC_MISSION")
	((t > MISSION_TASKS)) && return
	case "$line" in
		task* | skip* | progress* | hint* | clear* | exit* | learn*) return ;;
	esac
	LC_LINE=$line LC_STATUS=$status
	rc=0; "t${t}_check" || rc=$?
	# For "answer" steps remember the command that found the answer, not the answer itself.
	local used=$line
	case "$line" in
		answer*) used=${LC_LAST_CMD:-$(lc_solution_command "$t")} ;;
		*) LC_LAST_CMD=$line ;;
	esac
	case $rc in
		0)
			local done_note="t${t}_done"
			printf '\n'
			lc_wrap "${!done_note:-Teisingai.}" "" "$(lc_label "$LC_C_OK" GERAI) "
			lc_record ok "$used"
			LC_LAST_CMD=
			lc_pause
			lc_show
			;;
		1)
			LC_FAILS=$((LC_FAILS + 1))
			lc_help_step "$t"
			;;
	esac
	return 0
}
PROMPT_COMMAND="_lc_after_command${PROMPT_COMMAND:+; $PROMPT_COMMAND}"

# ---- Check helpers for missions ----

# lc_check_ls OPTIONS PATH: the last command is a successful ls that has every letter of OPTIONS
# and lists PATH (no path = current directory). Returns 0 match, 1 wrong attempt, 2 not an ls.
lc_check_ls() {
	local need=$1 path=$2 w opts="" i c a target
	local -a words args=()
	read -ra words <<< "$LC_LINE"
	[ "${words[0]:-}" = ls ] || return 2
	[ "$LC_STATUS" -eq 0 ] || return 1
	for w in "${words[@]:1}"; do
		case $w in
			--all | --almost-all) opts+=a ;;
			--human-readable) opts+=h ;;
			--recursive) opts+=R ;;
			--*) ;;
			-*) opts+=${w#-} ;;
			*) args+=("$w") ;;
		esac
	done
	opts=${opts//A/a}
	for ((i = 0; i < ${#need}; i++)); do
		c=${need:i:1}
		[[ $opts == *"$c"* ]] || return 1
	done
	target=$(realpath -m -- "$path")
	((${#args[@]})) || args=(.)
	for a in "${args[@]}"; do
		a=${a/#\~/$HOME}
		[ "$(realpath -m -- "$a")" = "$target" ] && return 0
	done
	return 1
}

# lc_used CMD [OPTIONS]: the last command starts with CMD and has every letter of OPTIONS.
# Returns 0 yes, 1 the right command with missing options, 2 another command (not an attempt).
# Long options are mapped to letters; for cp, -a also counts as -r; -R counts as -r.
lc_used() {
	local cmd=$1 need=${2:-} w opts="" i c
	local -a words
	read -ra words <<< "$LC_LINE"
	[ "${words[0]:-}" = "$cmd" ] || return 2
	for w in "${words[@]:1}"; do
		case $w in
			--all) opts+=a ;;
			--archive) opts+=a ;;
			--recursive) opts+=r ;;
			--interactive) opts+=i ;;
			--parents) opts+=p ;;
			--keep) opts+=k ;;
			--decompress) opts+=d ;;
			--force) opts+=f ;;
			--delete) opts+=" delete" ;;
			--*) ;;
			-*) opts+=${w#-} ;;
		esac
	done
	opts=${opts//R/r}
	[ "$cmd" = cp ] && [[ $opts == *a* ]] && opts+=r
	for ((i = 0; i < ${#need}; i++)); do
		c=${need:i:1}
		[[ $opts == *"$c"* ]] || return 1
	done
	return 0
}

# lc_line_has TEXT: the last command line contains TEXT (e.g. a wildcard or -exec).
lc_line_has() { [[ $LC_LINE == *"$1"* ]]; }

# lc_same_output REFERENCE: the last command is a read-only text pipeline (every part starts with
# grep, egrep, fgrep, cat, sort, uniq, wc, head, tail or cut; outside quotes no ; & > < except
# 2>/dev/null; no $( or ` at all)
# and prints the same as REFERENCE run in the sandbox. The line runs again in the student's folder,
# without aliases; repeated slashes are joined, so "conf/" and "conf" give the same paths.
# Returns 0 same output, 1 other output, 2 not such a pipeline.
lc_same_output() {
	local line part w ref got
	local -a parts
	# Quoted text (the pattern) may hold | ; < >; $( and ` are refused anywhere, also in quotes.
	line=$(sed -E "s/'[^']*'//g; s/\"[^\"]*\"//g" <<< "${LC_LINE//2>\/dev\/null/}")
	# shellcheck disable=SC2016  # a literal $( is looked for
	[[ $line == *[\;\&\<\>]* || $LC_LINE == *'$('* || $LC_LINE == *\`* ]] && return 2
	IFS='|' read -ra parts <<< "$line"
	for part in "${parts[@]}"; do
		read -r w _ <<< "$part"
		case $w in grep | egrep | fgrep | cat | sort | uniq | wc | head | tail | cut) ;; *) return 2 ;; esac
	done
	# No terminal input and a time limit: "grep ERROR" without a file or "tail -f" must not hang the prompt.
	ref=$(cd "$LC_SANDBOX" && timeout 5 bash -c "$1" < /dev/null 2> /dev/null | tr -s /)
	got=$(timeout 5 bash -c "$LC_LINE" < /dev/null 2> /dev/null | tr -s /)
	[ -n "$ref" ] && [ "$got" = "$ref" ]
}

# lc_check_answer_folder EXPECTED: "answer NAME" where NAME is the folder or a path ending with it.
lc_check_answer_folder() {
	local a
	a=$(lc_answer) || return 2
	a=${a%/}
	[ "${a##*/}" = "$1" ]
}

# lc_answer: print the word after "answer" in the last command; status 2 if it was not "answer".
lc_answer() {
	local -a words
	read -ra words <<< "$LC_LINE"
	[ "${words[0]:-}" = answer ] || return 2
	printf '%s' "${words[1]:-}"
}

# lc_check_answer EXPECTED: the last command is "answer EXPECTED" (case-insensitive).
lc_check_answer() {
	local -a words
	read -ra words <<< "$LC_LINE"
	[ "${words[0]:-}" = answer ] || return 2
	[ "${words[1],,}" = "${1,,}" ] && return 0
	return 1
}

# The menu (learn without arguments) already enlarged the font and restores it itself.
if [ -z "${LC_FONT_ENLARGED:-}" ]; then
	lc_font_enlarge
	trap lc_font_restore EXIT
fi
[ -t 1 ] && clear
lc_bar "UŽDUOTIS" "$MISSION_TITLE"
printf '\n'
lc_say "Dirbi tikrame terminale, aplanke ~/practice/$LC_MISSION." \
	"Kiekvienas užduoties žingsnis rodomas atskirame ekrane. Komandas rašyk ranka: po kiekvienos komandos pamatysi, ar pavyko." \
	"Jei nepavyksta, gausi užuominą, o po antro bandymo -- komandą."
lc_pause
lc_show
