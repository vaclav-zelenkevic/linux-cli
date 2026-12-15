# shellcheck shell=bash
# shellcheck disable=SC1111  # Lithuanian quotes in student-facing text are intentional
# Menu for `learn` without arguments (whiptail, preinstalled on Ubuntu Server).
# A task runs as a child process (learn NAME); after `exit` the student is back in the menu.

# Menu size: as tall as the items need (at most the terminal), at most 76 columns wide.
lc_menu_size() {
	local items=$1 rows cols
	rows=$(tput lines 2> /dev/null || echo 24)
	cols=$(tput cols 2> /dev/null || echo 80)
	LC_MENU_LIST=$items
	if ((LC_MENU_LIST > rows - 10)); then LC_MENU_LIST=$((rows - 10)); fi
	if ((LC_MENU_LIST < 3)); then LC_MENU_LIST=3; fi
	LC_MENU_H=$((LC_MENU_LIST + 9))
	LC_MENU_W=$((cols - 4))
	# if, not &&: a false last test would return 1 and set -e would end learn (terminals up to 80 columns).
	if ((LC_MENU_W > 76)); then LC_MENU_W=76; fi
}

# lc_menu_row LEFT RIGHT: one menu line as wide as the list, LEFT at the left edge and RIGHT
# (the score) at the right edge. whiptail centres narrower items; W-6 fills the list and keeps
# one column free on the left and three on the right (measured with whiptail 0.52.24).
lc_menu_row() {
	local w=$((LC_MENU_W - 6))
	printf '%s %s' "$(lc_pad "$1" $((w - ${#2} - 1)))" "$2"
}

# whiptail menu: $1 title, $2 text, $3 cancel button, $4 default item, then tag/item pairs.
# Prints the chosen tag; status 1 on Cancel/Esc.
lc_whiptail_menu() {
	local title=$1 text=$2 cancel=$3 default=$4
	shift 4
	lc_menu_size $(($# / 2))
	# Own palette (black on white, the chosen line white on black): the default red and blue
	# turn unreadable in pastel terminal themes. A palette set by the user wins.
	NEWT_COLORS=${NEWT_COLORS:-'root=white,black border=black,white window=black,white shadow=black,black
title=black,white button=white,black actbutton=black,white compactbutton=black,white
listbox=black,white actlistbox=white,black sellistbox=black,white actsellistbox=white,black
textbox=black,white acttextbox=black,white helpline=white,black roottext=white,black'} \
	whiptail --title "$title" --notags --ok-button "Pasirinkti" --cancel-button "$cancel" \
		${default:+--default-item "$default"} \
		--menu "$text"$'\n'"Rodyklės -- pasirinkti, Enter -- atidaryti." \
		"$LC_MENU_H" "$LC_MENU_W" "$LC_MENU_LIST" "$@" 3>&1 1>&2 2>&3
}

# Run one task in the normal terminal and come back.
lc_menu_run() {
	clear
	"$LC_DIR/learn" "$1" || lc_pause_plain
}

# Show text output (progress) and wait for Enter.
lc_menu_show() {
	clear
	"$@"
	lc_pause_plain
}

lc_pause_plain() {
	printf '\nSpausk %s, kad grįžtum į meniu...' "$(lc_cmd Enter)"
	read -rs
}

# Tasks of one topic; returns when the student goes back.
lc_menu_topic() {
	local t=$1 m d n mark choice next
	local -a items
	while true; do
		items=("back" "<- Atgal")
		next=$(lc_next_mission)
		lc_menu_size $(($(lc_missions "$t" | wc -l) + 1))
		while IFS= read -r m; do
			read -r d n mark < <(lc_score "$m")
			items+=("$m" "$(lc_menu_row "$mark $(lc_pad "$m" 8) $(lc_property "$(lc_mission_file "$m")" MISSION_TITLE)" "$(printf '%2s/%s' "$d" "$n")")")
		done < <(lc_missions "$t")
		choice=$(lc_whiptail_menu "$t $(lc_topic_title "$t")" "Pasirink užduotį ([+] atlikta, [-] su praleistais):" "Atgal" "$next" "${items[@]}") || return 0
		[ "$choice" = back ] && return 0
		lc_menu_run "$choice"
	done
}

# Main menu: continue, topics, progress, exit.
lc_menu() {
	local t m d n choice next
	local -a items
	lc_font_enlarge
	export LC_FONT_ENLARGED=1
	trap lc_font_restore EXIT
	while true; do
		items=()
		lc_menu_size $(($(lc_topics | wc -l) + 3))
		if next=$(lc_next_mission); then
			read -r d n < <(lc_done_total "$next")
			items+=("next" "Tęsti: $next (žingsnis $((d + 1)) iš $n)")
		fi
		while IFS= read -r t; do
			d=0; n=0
			while IFS= read -r m; do
				local md mn
				read -r md mn _ < <(lc_score "$m")
				d=$((d + md)); n=$((n + mn))
			done < <(lc_missions "$t")
			items+=("topic:$t" "$(lc_menu_row "$t $(lc_topic_title "$t")" "$d/$n")")
		done < <(lc_topics)
		items+=("progress" "Pažanga" "quit" "Išeiti")
		choice=$(lc_whiptail_menu "learn" "„Linux“ komandų mokymasis. Pasirink:" "Išeiti" "" "${items[@]}") || break
		case $choice in
			next) lc_menu_run "$next" ;;
			topic:*) lc_menu_topic "${choice#topic:}" ;;
			progress) lc_menu_show lc_progress ;;
			quit) break ;;
		esac
	done
	clear
}
