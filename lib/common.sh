# shellcheck shell=bash
# shellcheck disable=SC1111,SC2034  # Lithuanian quotes are intentional; variables are used by shell.sh
# Shared functions: colours, state, mission list and results.

LC_STATE="$HOME/.linux-cli"         # progress and settings (hidden)
LC_SANDBOX_ROOT="$HOME/practice"    # folders the student works in

# Colour scheme: readable in any terminal theme (VM console, Windows Terminal, PuTTY, pastel themes).
# No coloured backgrounds: themes change them and white text on them becomes unreadable.
#   reverse video   -- bar: task header (the terminal swaps its own text and background); not bold:
#                      bold fonts often lack Ž, Š and the terminal draws them without the bar background
#   bold            -- the task tag in the prompt
#   bright yellow   -- the goal of the task
#   bright cyan     -- commands to type
#   bold green / magenta / red label in brackets -- [GERAI], [UŽUOMINA] / [ĮVESK] / [PRALEISTA], [KLAIDA]
# Only ASCII symbols: console fonts often lack other glyphs.
if [ -t 1 ]; then
	LC_C_BAR=$'\e[7m'; LC_C_GOAL=$'\e[1;33m'; LC_C_CMD=$'\e[1;36m'
	LC_C_OK=$'\e[1;32m'; LC_C_HELP=$'\e[1;35m'; LC_C_ERR=$'\e[1;31m'; LC_C_RESET=$'\e[0m'
	LC_C_TAG=$'\e[1m'
else
	LC_C_BAR=; LC_C_GOAL=; LC_C_CMD=; LC_C_OK=; LC_C_HELP=; LC_C_ERR=; LC_C_RESET=; LC_C_TAG=
fi

# A short coloured label such as [GERAI]: $1 colour, $2 text.
lc_label() { printf '%s[%s]%s' "$1" "$2" "$LC_C_RESET"; }

lc_ok()    { printf '%s %s\n' "$(lc_label "$LC_C_OK" GERAI)" "$*"; }
lc_error() { printf '%s %s\n' "$(lc_label "$LC_C_ERR" KLAIDA)" "$*" >&2; }
lc_cmd()   { printf '%s%s%s' "$LC_C_CMD" "$*" "$LC_C_RESET"; }

# ---- Reporting results to the teacher (optional) ----
# The results go to the teacher's web app (Google Apps Script); learn setup URL overrides the default.
# Sent per task: name, computer name, topic, task, done, skipped, total. Nothing else.
LC_CONFIG="$LC_STATE/config"
# Default results address (the teacher's sheet).
LC_ENDPOINT="aHR0cHM6Ly9zY3JpcHQuZ29vZ2xlLmNvbS9tYWNyb3Mvcy9BS2Z5Y2J6STZ6cTZrNkQwaE1mbW8yR1dSakZDa2dWVC1WQkN2Qy1oSVVXeV80bllxUUpRMGw2eVhWcGI3STMtNGxQY01jYUkvZXhlYw=="

lc_config_get() { [ -f "$LC_CONFIG" ] && sed -n "s/^$1=//p" "$LC_CONFIG" | tail -1; }

# Results address: the one set with learn setup, otherwise the default one.
lc_report_url() {
	local url
	url=$(lc_config_get url)
	[ -n "$url" ] || url=$(printf '%s' "$LC_ENDPOINT" | base64 -d 2> /dev/null)
	printf '%s' "$url"
}
lc_config_set() {
	mkdir -p "$LC_STATE"
	touch "$LC_CONFIG"
	sed -i "/^$1=/d" "$LC_CONFIG"
	printf '%s=%s\n' "$1" "$2" >> "$LC_CONFIG"
}

# JSON string: backslash, quotes and control characters escaped.
lc_json_str() {
	local v=$1
	v=${v//\\/\\\\}
	v=${v//\"/\\\"}
	v=$(printf '%s' "$v" | tr -d '\000-\037')
	printf '"%s"' "$v"
}

# Ask for the name once (only in a real terminal).
lc_ensure_name() {
	[ -n "$(lc_config_get name)" ] && return 0
	[ -t 0 ] || return 0
	lc_name
}

# learn name: set or change the name (or the code the teacher gave).
lc_name() {
	local name
	printf 'Įvesk savo vardą ir pavardę (arba mokytojo duotą kodą): '
	read -r name
	name=$(printf '%s' "$name" | tr -s ' ' | cut -c1-60)
	if [ -z "${name// /}" ]; then
		lc_error "Vardas tuščias, niekas nepakeista."
		return 1
	fi
	lc_config_set name "$name"
	lc_ok "Išsaugota: $name"
	[ -n "$(lc_report_url)" ] && printf 'Mokytojui siunčiama: vardas, kompiuterio vardas, užduotis ir žingsnių skaičius.\n'
	return 0
}

# learn setup URL: the address the teacher gave.
lc_setup() {
	if [[ ! ${1:-} =~ ^https://[A-Za-z0-9./?=_%:-]+$ ]]; then
		lc_error "Įvesk adresą, kurį davė mokytojas: learn setup https://..."
		return 1
	fi
	lc_config_set url "$1"
	lc_ok "Adresas išsaugotas. Rezultatai bus siunčiami mokytojui."
	lc_ensure_name
	lc_send_all
}

# Send the state of one task (quietly; no error if offline or not set up).
lc_report() {
	local m=$1 url name n ok skipped json
	url=$(lc_report_url); name=$(lc_config_get name)
	[ -n "$url" ] && [ -n "$name" ] || return 2
	command -v curl > /dev/null || return 2
	read -r _ n < <(lc_done_total "$m")
	read -r ok skipped < <(lc_counts "$m")
	json=$(printf '{"name":%s,"host":%s,"topic":%s,"task":%s,"done":%d,"skipped":%d,"total":%d}' \
		"$(lc_json_str "$name")" "$(lc_json_str "$(hostname)")" \
		"$(lc_json_str "$(basename "$(dirname "$(lc_mission_file "$m")")")")" \
		"$(lc_json_str "$m")" "$ok" "$skipped" "$n")
	curl -sSL -m 20 -H 'Content-Type: application/json' --data-binary "$json" "$url" 2> /dev/null | grep -q '"ok":true'
}

# Send in the background so the student does not wait.
lc_report_bg() { (lc_report "$1" > /dev/null 2>&1 &); }

# learn send: send every started task now.
lc_send_all() {
	local m sent=0 failed=0
	if [ -z "$(lc_report_url)" ]; then
		lc_error "Adresas nenustatytas. Mokytojas duos komandą: learn setup https://..."
		return 1
	fi
	if [ -z "$(lc_config_get name)" ]; then
		lc_error "Vardas nenustatytas. Įvesk: learn name"
		return 1
	fi
	if ! command -v curl > /dev/null; then
		lc_error "Nėra programos curl. Parodyk šį pranešimą mokytojui."
		return 1
	fi
	while IFS= read -r m; do
		[ -f "$LC_STATE/$m/progress" ] || continue
		if lc_report "$m"; then sent=$((sent + 1)); else failed=$((failed + 1)); fi
	done < <(lc_missions)
	if ((failed)); then
		lc_error "Nepavyko išsiųsti: $failed (ar yra internetas?). Išsiųsta: $sent."
	else
		lc_ok "Išsiųsta mokytojui užduočių: $sent."
	fi
}

# ---- Screen output helpers (used by learn and by the mission shell) ----

lc_width() {
	local w=${COLUMNS:-$(tput cols 2>/dev/null || echo 80)}
	((w > 80)) && w=80
	echo "$w"
}

# A bar across the screen: $1 left text, $2 right text (optional).
lc_bar() {
	local w pad
	w=$(lc_width)
	pad=$((w - ${#1} - ${#2} - 2))
	((pad < 1)) && pad=1
	printf '%s %s%*s%s %s\n' "$LC_C_BAR" "$1" "$pad" "" "$2" "$LC_C_RESET"
}

# Print text wrapped at word boundaries to the terminal width (max 80): $1 text, $2 colour, $3 prefix.
lc_wrap() {
	local colour=${2:-} prefix=${3:-} plain width line len w indent
	local -a words
	plain=$(printf '%s' "$prefix" | sed 's/\x1b\[[0-9;]*m//g')   # visible part of the prefix
	indent=${plain//?/ }
	width=$(($(lc_width) - 1))
	read -ra words <<< "$1"
	line="" len=${#plain}
	for w in "${words[@]}"; do
		if [ -n "$line" ] && ((len + 1 + ${#w} > width)); then
			printf '%s%s%s%s\n' "$prefix" "$colour" "$line" "${colour:+$LC_C_RESET}"
			prefix=$indent line=$w len=$((${#indent} + ${#w}))
		elif [ -n "$line" ]; then
			line+=" $w" len=$((len + 1 + ${#w}))
		else
			line=$w len=$((len + ${#w}))
		fi
	done
	[ -n "$line" ] && printf '%s%s%s%s\n' "$prefix" "$colour" "$line" "${colour:+$LC_C_RESET}"
	return 0
}

# Task text helpers for missions: lc_say -- context (one paragraph per argument), lc_goal -- what to do.
lc_say() {
	local p first=1
	for p in "$@"; do
		((first)) || printf '\n'
		first=0
		lc_wrap "$p"
	done
}
lc_goal() {
	printf '\n'
	lc_wrap "$*" "$LC_C_GOAL" "> "
}

# lc_pad TEXT WIDTH: TEXT padded with spaces to WIDTH characters (printf pads bytes, not letters).
lc_pad() {
	local n=$(($2 - ${#1}))
	((n < 0)) && n=0
	printf '%s%*s' "$1" "$n" ''
}

# Missions live in missions/<TOPIC>/<name>.sh (TOPIC = LPIC objective, e.g. 103.3);
# missions/<TOPIC>/topic.conf holds TOPIC_TITLE. Mission names are unique across topics.

# Path of a mission file by name (empty if there is none).
lc_mission_file() {
	local f
	for f in "$LC_DIR"/missions/*/"$1".sh; do
		[ -f "$f" ] && { printf '%s' "$f"; return 0; }
	done
	return 1
}

# Topics in order (version sort: 103.3 before 103.10).
lc_topics() {
	local d
	for d in "$LC_DIR"/missions/*/; do
		[ -f "$d/topic.conf" ] && basename "$d"
	done | sort -V
}

lc_topic_title() { lc_property "$LC_DIR/missions/$1/topic.conf" TOPIC_TITLE; }

# Mission names in teaching order (MISSION_ORDER), of one topic or of all topics.
lc_missions() {
	local t f
	for t in ${1:-$(lc_topics)}; do
		for f in "$LC_DIR/missions/$t"/*.sh; do
			[ -e "$f" ] || continue
			printf '%s %s\n' "$(lc_property "$f" MISSION_ORDER | grep -E '^[0-9]+$' || echo 999)" "$(basename "$f" .sh)"
		done | sort -n -k1,1 -k2,2 | cut -d' ' -f2
	done
}

# Steps done (ok or skipped) and total of a mission: prints "done total".
lc_done_total() {
	echo "$(($(lc_current "$1") - 1)) $(lc_property "$(lc_mission_file "$1")" MISSION_TASKS)"
}

# What the student sees: steps done without skip, total and a mark --
# [+] all done, [-] finished with skipped steps, [ ] not finished. Prints "ok total mark".
lc_score() {
	local ok skipped d n mark="[ ]"
	read -r ok skipped < <(lc_counts "$1")
	read -r d n < <(lc_done_total "$1")
	((d >= n)) && { if ((skipped > 0)); then mark="[-]"; else mark="[+]"; fi; }
	echo "$ok $n $mark"
}

# The first mission (in teaching order) that is not finished yet.
lc_next_mission() {
	local m d t
	while IFS= read -r m; do
		read -r d t < <(lc_done_total "$m")
		((d < t)) && { echo "$m"; return 0; }
	done < <(lc_missions)
	return 1
}

# Number of the current task (done + skipped + 1).
lc_current() {
	local f="$LC_STATE/$1/progress" n=0
	[ -f "$f" ] && n=$(wc -l < "$f")
	echo $((n + 1))
}

# Read a mission property without running the mission file (e.g. its title).
lc_property() {
	sed -n "s/^$2=\"\{0,1\}\([^\"]*\)\"\{0,1\}$/\1/p" "$1" | head -1
}

# learn: topics with progress and the next task.
lc_list() {
	local t m d n done_sum total_sum next title w=20
	lc_bar "TEMOS" "$USER"
	printf '\n'
	# Title column as wide as the longest topic title (at most 36), so the bars line up.
	while IFS= read -r t; do
		title=$(lc_topic_title "$t")
		((${#title} > w)) && w=${#title}
	done < <(lc_topics)
	((w > 36)) && w=36
	while IFS= read -r t; do
		done_sum=0; total_sum=0
		while IFS= read -r m; do
			read -r d n _ < <(lc_score "$m")
			done_sum=$((done_sum + d)); total_sum=$((total_sum + n))
		done < <(lc_missions "$t")
		title=$(lc_topic_title "$t")
		printf '  %s %s %s %3s/%s\n' "$(lc_pad "$t" 6)" "$(lc_pad "${title:0:w}" "$w")" "$(lc_progress_bar "$done_sum" "$total_sum")" "$done_sum" "$total_sum"
	done < <(lc_topics)
	if next=$(lc_next_mission); then
		printf '\nToliau: %s\n' "$(lc_cmd learn "$next")"
	else
		printf '\nVisos užduotys atliktos!\n'
	fi
	printf 'Temos užduotys: %s\n' "$(lc_cmd learn "$(lc_topics | head -1)")"
}

# learn TOPIC: the tasks of one topic.
lc_topic_list() {
	local t=$1 m f d n mark next
	next=$(lc_next_mission)
	lc_bar "$t $(lc_topic_title "$t")" "$USER"
	printf '\n'
	while IFS= read -r m; do
		f=$(lc_mission_file "$m")
		read -r d n mark < <(lc_score "$m")
		printf '  %s %s %s %2s/%s%s\n' "$mark" "$(lc_pad "$m" 8)" "$(lc_pad "$(lc_property "$f" MISSION_TITLE)" 24)" "$d" "$n" "$([ "$m" = "$next" ] && echo '   <- toliau')"
	done < <(lc_missions "$t")
	printf '\n[+] atlikta  [-] atlikta su praleistais žingsniais  [ ] dar ne\n'
	[ -n "$next" ] && printf 'Toliau: %s\n' "$(lc_cmd learn "$next")"
	return 0
}

# Status of step N in a mission: ok, skipped or empty (not done yet).
lc_step_status() {
	local f="$LC_STATE/$1/progress"
	[ -f "$f" ] && awk -v n="$2" '$1 == n {print $2; exit}' "$f"
}

# Goals of all steps of a mission, one per line (runs the mission file in a subshell).
lc_step_goals() {
	(
		# shellcheck disable=SC2329  # used by the mission's tN_text functions
		lc_say() { :; }
		# shellcheck disable=SC2329
		lc_goal() { printf '%s\n' "$*"; }
		# shellcheck source=/dev/null
		source "$(lc_mission_file "$1")"
		# Only the goals are wanted: step texts must not start or stop processes here.
		LC_SANDBOX=${LC_SANDBOX:-/nonexistent}
		# shellcheck disable=SC2329
		pgrep() { return 0; }
		# shellcheck disable=SC2329
		pkill() { :; }
		# shellcheck disable=SC2329
		setsid() { :; }
		for ((i = 1; i <= MISSION_TASKS; i++)); do "t${i}_text"; done 2> /dev/null
	)
}

# A progress bar of 20 characters: $1 done, $2 total.
lc_progress_bar() {
	local filled=$(($1 * 20 / $2)) bar
	bar=$(printf '%*s' "$filled" '' | tr ' ' '#')$(printf '%*s' $((20 - filled)) '' | tr ' ' '.')
	printf '[%s]' "$bar"
}

# Counts of done and skipped steps of a mission: prints "ok skipped".
lc_counts() {
	local f="$LC_STATE/$1/progress" ok=0 skipped=0
	if [ -f "$f" ]; then
		ok=$(grep -c ' ok ' "$f" || true)
		skipped=$(grep -c ' skipped ' "$f" || true)
	fi
	echo "$ok $skipped"
}

# The command recorded for step N of a mission (what the student typed, or the solution if skipped).
lc_step_command() {
	local f="$LC_STATE/$1/commands"
	[ -f "$f" ] && awk -F '\t' -v n="$2" '$1 == n {print $2; exit}' "$f"
}

# "Ką išmokai": the commands of a mission with a short description (mission_learned in the mission file).
lc_learned() {
	(
		# shellcheck source=/dev/null
		source "$(lc_mission_file "$1")"
		declare -F mission_learned > /dev/null || exit 0
		printf '\n%sKą išmokai:%s\n' "$LC_C_GOAL" "$LC_C_RESET"
		local -a cmds descs
		local width=0 i
		while IFS=$'\t' read -r cmd desc; do
			cmds+=("$cmd"); descs+=("$desc")
			((${#cmd} > width)) && width=${#cmd}
		done < <(mission_learned)
		for i in "${!cmds[@]}"; do
			printf '  %s%s%s  %s\n' "$LC_C_CMD" "$(lc_pad "${cmds[i]}" "$width")" "$LC_C_RESET" "${descs[i]}"
		done
	)
}

# learn progress: one line with a bar per mission.
# learn progress MISSION (or `progress` during a task): every step with the command used, and "Ką išmokai".
lc_progress() {
	local only=${1:-} f m title total ok skipped i st mark goal cmd
	lc_bar "TAVO PAŽANGA" "$USER"
	printf '\n'
	if [ -z "$only" ]; then
		# Title column as wide as the longest mission title (at most 36), so the bars line up.
		local t w=10
		while IFS= read -r m; do
			title=$(lc_property "$(lc_mission_file "$m")" MISSION_TITLE)
			((${#title} > w)) && w=${#title}
		done < <(lc_missions)
		((w > 36)) && w=36
		while IFS= read -r t; do
			printf '%s%s %s%s\n' "$LC_C_GOAL" "$t" "$(lc_topic_title "$t")" "$LC_C_RESET"
			while IFS= read -r m; do
				f=$(lc_mission_file "$m")
				title=$(lc_property "$f" MISSION_TITLE)
				total=$(lc_property "$f" MISSION_TASKS)
				read -r ok skipped < <(lc_counts "$m")
				printf '  %s %s %2s iš %s\n' "$(lc_pad "${title:0:w}" "$w")" "$(lc_progress_bar "$ok" "$total")" "$ok" "$total"
			done < <(lc_missions "$t")
		done < <(lc_topics)
		printf '\nDaugiau apie užduotį, pvz.: %s\n' "$(lc_cmd learn progress "$(lc_missions | head -1)")"
		return 0
	fi
	if [[ ! $only =~ ^[a-z0-9_-]+$ ]] || ! f=$(lc_mission_file "$only"); then
		lc_error "Užduoties „$only“ nėra."
		return 1
	fi
	title=$(lc_property "$f" MISSION_TITLE)
	total=$(lc_property "$f" MISSION_TASKS)
	read -r ok skipped < <(lc_counts "$only")
	printf '%s%s%s %s %s iš %s\n\n' "$LC_C_GOAL" "$(lc_pad "$title" 22)" "$LC_C_RESET" "$(lc_progress_bar "$ok" "$total")" "$ok" "$total"
	i=0
	while IFS= read -r goal; do
		i=$((i + 1))
		st=$(lc_step_status "$only" "$i")
		case $st in
			ok) mark="[+]" ;;
			skipped) mark="[-]" ;;
			*) mark="[ ]" ;;
		esac
		# In the overview the goal ends before the "answer ..." instruction.
		goal=${goal%%: answer *}
		goal=${goal% taip}
		goal=${goal%, kaip rodo ekranas}
		goal=${goal% taip}
		[[ $goal == *. ]] || goal+="."
		lc_wrap "$goal" "" "$(printf '  %s %2d. ' "$mark" "$i")"
		cmd=$(lc_step_command "$only" "$i")
		if [ -n "$cmd" ]; then
			printf '          %s%s%s%s\n' "$LC_C_CMD" "$cmd" "$LC_C_RESET" "$([ "$st" = skipped ] && echo '   (sprendimas)')"
		fi
	done < <(lc_step_goals "$only")
	((ok + skipped >= total)) && lc_learned "$only"
	printf '\n[+] atlikta  [-] praleista  [ ] dar ne\n'
}

lc_results() {
	local t m total ok skipped last
	printf '%s%-10s %8s %10s  %s%s\n' "$LC_C_BAR" "Užduotis" "Atlikta" "Praleista" "Paskutinį kartą " "$LC_C_RESET"
	while IFS= read -r t; do
		printf '%s %s\n' "$t" "$(lc_topic_title "$t")"
		while IFS= read -r m; do
			total=$(lc_property "$(lc_mission_file "$m")" MISSION_TASKS)
			ok=0; skipped=0; last="--"
			if [ -f "$LC_STATE/$m/progress" ]; then
				ok=$(grep -c ' ok ' "$LC_STATE/$m/progress" || true)
				skipped=$(grep -c ' skipped ' "$LC_STATE/$m/progress" || true)
				last=$(tail -1 "$LC_STATE/$m/progress" | cut -d' ' -f3-)
			fi
			printf '  %-8s %5s/%-2s %10s  %s\n' "$m" "$ok" "$total" "$skipped" "$last"
		done < <(lc_missions "$t")
	done < <(lc_topics)
	printf 'Vartotojas: %s, kompiuteris: %s\n' "$USER" "$(hostname)"
}

lc_help() {
	cat <<EOF
${LC_C_CMD}learn${LC_C_RESET} -- „Linux“ komandų mokymasis tikrame terminale

  learn                  meniu: tęsti, temos, pažanga (rodyklės ir Enter)
  learn list             temos, tavo pažanga ir kita užduotis (tekstu)
  learn 103.3            temos užduotys
  learn 103.3 --reset    visą temą pradėti iš naujo (paklaus patvirtinimo)
  learn ls               pradėti (arba tęsti) užduotį „ls“
  learn ls --reset       pradėti užduotį iš naujo
  learn progress         tavo pažanga (arba: learn ?)
  learn progress ls      užduoties žingsniai ir tavo komandos
  learn name             pakeisti vardą (arba kodą)
  learn send             išsiųsti rezultatus mokytojui dabar
  learn update           atsisiųsti naujas užduotis

Užduoties metu: task (dar kartą parodo žingsnį), progress (pažanga), skip (praleisti žingsnį), answer ATSAKYMAS, exit (baigti; progresas išsaugomas).
EOF
}

# Console font: on a Linux virtual console (VM window) a larger font is switched on automatically
# when a task starts and the previous font is restored automatically when it ends.
# Not used over SSH or in a desktop terminal. Fonts come from console-setup (/usr/share/consolefonts);
# Lat7 covers Lithuanian letters.
LC_FONTS=(Lat7-TerminusBold24x12 Lat7-Terminus24x12 Uni3-TerminusBold24x12 Uni2-TerminusBold24x12
	Lat7-TerminusBold22x11 Uni3-TerminusBold22x11 Lat7-TerminusBold28x14 Uni3-TerminusBold28x14)
LC_SAVED_FONT="$LC_STATE/console-font.psf"

lc_on_console() { [[ $(tty 2>/dev/null) == /dev/tty[0-9]* ]]; }

# Save the current console font and switch to a larger one.
lc_font_enlarge() {
	local f
	lc_on_console || return 0
	mkdir -p "$LC_STATE"
	rm -f "$LC_SAVED_FONT"
	for f in "${LC_FONTS[@]}"; do
		if [ -e "/usr/share/consolefonts/$f.psf.gz" ]; then
			# -O saves the current font to a file before loading the new one (one call, no flicker).
			setfont -O "$LC_SAVED_FONT" "$f" 2>/dev/null && return 0
		fi
	done
	return 0
}

# Restore the font saved by lc_font_enlarge (or the configured one if nothing was saved).
lc_font_restore() {
	lc_on_console || return 0
	if [ -s "$LC_SAVED_FONT" ]; then
		setfont "$LC_SAVED_FONT" 2>/dev/null
	else
		setupcon --font-only 2>/dev/null || setfont 2>/dev/null
	fi
	return 0
}
