# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111,SC2016  # variables are read by lib/shell.sh; Lithuanian quotes are intentional; sandbox scripts are written literally
# Mission "pkill" (LPIC-1 103.5): pgrep -c / -a, pkill -x (exact name), killall. Student-facing text is Lithuanian; all names are English.
# Options and situations: agy research 2026-12-08, only forms used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# Trap of the mission: "uploader" is also part of "uploader-ctl", so pkill uploader stops both; -x stops only "uploader".
# The processes are small scripts in the sandbox, started detached (setsid); they stop by themselves after 1 hour.
MISSION_TITLE="Pagal vardą: pgrep, pkill, killall"
MISSION_TASKS=3
MISSION_VERSION=1
MISSION_ORDER=40

# Sandbox: $1 -- sandbox folder (~/practice/pkill), $2 -- state folder.
mission_setup() {
	local d=$1 f
	for f in uploader uploader-ctl; do
		printf '#!/bin/bash\n# %s: waits for jobs (stops after 1 hour).\nend=$((SECONDS + 3600))\nwhile ((SECONDS < end)); do sleep 2; done\n' "$f" > "$d/$f"
		chmod +x "$d/$f"
	done
}

# _daemon NAME N: run N copies of the sandbox script NAME, started detached.
_daemon() {
	local have
	have=$(pgrep -u "$USER" -x -c "$1")
	while ((have < $2)); do
		(cd "$LC_SANDBOX" && setsid "./$1" > /dev/null 2>&1 &)
		have=$((have + 1))
	done
}
# _count NAME: how many of the student's processes are called exactly NAME (after a moment for signals).
_count() { sleep 0.3; pgrep -u "$USER" -x -c "$1"; }

mission_learned() {
	printf '%s\t%s\n' \
		"pgrep -c uploader" "kiek procesų atitinka vardą" \
		"pgrep -a uploader" "PID ir visa komanda: ką paliestų pkill" \
		"pkill -x uploader" "tik tikslus vardas (be -x -- ir uploader-ctl)" \
		"killall uploader" "pagal tikslų vardą"
}

t1_text() {
	_daemon uploader 3
	_daemon uploader-ctl 1
	lc_say "Serveryje kelis kartus paleista failų siuntimo programa uploader. Vadovas klausia, kiek jos kopijų veikia dabar."
	lc_goal "Suskaičiuok procesus, kurių vardas tiksliai uploader, ir įvesk: answer SKAIČIUS."
}
t1_check() { lc_check_answer "$(pgrep -u "$USER" -x -c uploader)"; }
t1_hint="UmVpa2lhIHBncmVwIHN1IHBhcmlua3RpbWlzIC14IGlyIC1jLg=="
t1_solution="cGdyZXAgLXggLWMgdXBsb2FkZXIgICh0YWRhOiBhbnN3ZXIgc2thacSNaXVzKQ=="
t1_done="Skaičius teisingas. pgrep be -x būtų suskaičiavęs ir uploader-ctl."

t2_text() {
	_daemon uploader 3
	_daemon uploader-ctl 1
	lc_say "Visas uploader kopijas reikia sustabdyti. Valdymo programa uploader-ctl turi veikti toliau."
	lc_goal "Sustabdyk visus uploader procesus viena komanda, uploader-ctl palik."
}
t2_check() {
	local w=$LC_LINE
	[[ $w == pkill* || $w == killall* || $w == kill* ]] || return 2
	if (($(_count uploader-ctl) == 0)); then
		_daemon uploader 3
		_daemon uploader-ctl 1
		return 1
	fi
	(($(_count uploader) == 0))
}
t2_hint="UmVpa2lhIHBraWxsIHN1IHBhcmlua3RpbWkgLXgu"
t2_solution="cGtpbGwgLXggdXBsb2FkZXI="
t2_done="Sustabdyti tik uploader procesai. Prieš pkill verta pažiūrėti: pgrep -a uploader."

t3_text() {
	_daemon uploader 2
	lc_say "Po atnaujinimo kažkas vėl paleido dvi uploader kopijas. Kolega prašo jas sustabdyti komanda, kuri visada ieško pagal tikslų vardą."
	lc_goal "Sustabdyk visus uploader procesus komanda killall."
}
t3_check() {
	lc_used killall || return
	(($(_count uploader) == 0))
}
t3_hint="UmVpa2lhIGtvbWFuZG9zIGtpbGxhbGwgaXIgcHJvZ3JhbW9zIHZhcmRvLg=="
t3_solution="a2lsbGFsbCB1cGxvYWRlcg=="
t3_done="killall ieško tik pagal tikslų vardą, todėl uploader-ctl liko."
