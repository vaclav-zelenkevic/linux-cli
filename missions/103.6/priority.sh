# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111,SC2016  # variables are read by lib/shell.sh; Lithuanian quotes are intentional; sandbox scripts are written literally
# Mission "priority" (LPIC-1 103.6): ps -eo pid,ni,comm --sort=-ni, ps -o ni -p PID, top (PR and NI columns). Student-facing text is Lithuanian; all names are English.
# Options and situations: agy research 2026-12-14, only forms used at work. Students have no sudo: only raising niceness.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# The processes are small scripts in the sandbox, started detached (setsid) when a step is shown.
# They stop by themselves after a time limit, so nothing keeps running if the student leaves.
MISSION_TITLE="Prioriteto stebėjimas: ps ir top"
MISSION_TASKS=3
MISSION_VERSION=1
MISSION_ORDER=10

# Sandbox: $1 -- sandbox folder (~/practice/priority), $2 -- state folder.
mission_setup() {
	local d=$1
	printf '#!/bin/bash\n# Mail queue: waits for work (stops after 1 hour).\nend=$((SECONDS + 3600))\nwhile ((SECONDS < end)); do sleep 5; done\n' > "$d/mail-queue"
	printf '#!/bin/bash\n# Backup job that waits (stops after 1 hour).\nend=$((SECONDS + 3600))\nwhile ((SECONDS < end)); do sleep 5; done\n' > "$d/backup-run"
	printf '#!/bin/bash\n# Thumbnail maker that waits (stops after 1 hour).\nend=$((SECONDS + 3600))\nwhile ((SECONDS < end)); do sleep 5; done\n' > "$d/thumb-gen"
	chmod +x "$d/mail-queue" "$d/backup-run" "$d/thumb-gen"
}

# _daemon NAME [NICE]: start the sandbox script NAME detached (with niceness NICE), unless it already runs.
_daemon() { pgrep -u "$USER" -x "$1" > /dev/null || (cd "$LC_SANDBOX" && setsid nice -n "${2:-0}" "./$1" > /dev/null 2>&1 &); }
# _ni NAME: niceness of every student's process NAME, one per line (empty if none runs).
_ni() { local p; for p in $(pgrep -u "$USER" -x "$1"); do ps -o ni= -p "$p" | tr -d ' '; done; }

mission_learned() {
	printf '%s\t%s\n' \
		"ps -eo pid,ni,comm --sort=-ni" "visi procesai, didžiausias NI viršuje" \
		"ps -o ni -p 2412" "vieno proceso NI" \
		"top" "stulpeliai PR ir NI; išeiti -- q"
}

t1_text() {
	_daemon mail-queue 0; _daemon backup-run 15; _daemon thumb-gen 5
	lc_say "Serveryje veikia trys tavo programos: mail-queue, backup-run ir thumb-gen. Kolega jas paleido skirtingais prioritetais, bet nepamena kuriais."
	lc_goal "Parodyk procesus su jų NI reikšmėmis ir įvesk programos, kurios prioritetas žemiausias (NI didžiausias), vardą: answer VARDAS."
}
t1_check() {
	lc_check_answer backup-run
}
t1_hint="UmVpa2lhIHBzIHN1IC1lbyAodmlzaSBwcm9jZXNhaSkgaXIgc3R1bHBlbGlhaXMgcGlkLG5pLGNvbW07IC0tc29ydD0tbmkgZGlkxb5pYXVzacSFIE5JIGnFoWtlbGlhIMSvIHZpcsWhxbMu"
t1_solution="cHMgLWVvIHBpZCxuaSxjb21tIC0tc29ydD0tbmkgICh0YWRhOiBhbnN3ZXIgYmFja3VwLXJ1bik="
t1_done="Didžiausias NI -- žemiausias prioritetas: backup-run užleidžia procesorių kitiems."

t2_text() {
	_daemon thumb-gen 5
	lc_say "Vadovas klausia, kokiu NI dabar veikia thumb-gen."
	lc_goal "Sužinok programos thumb-gen NI reikšmę ir įvesk ją: answer SKAIČIUS."
}
t2_check() {
	lc_check_answer "$(_ni thumb-gen | head -n 1)"
}
t2_hint="UmVpa2lhIHBzIHN1IC1vIG5pIGlyIC1wIGJlaSBwcm9jZXNvIFBJRCAoUElEIHJhc2kgc3UgcGdyZXApLg=="
t2_solution="cHMgLW8gbmkgLXAgJChwZ3JlcCAteCB0aHVtYi1nZW4pICAodGFkYTogYW5zd2VyIDUp"
t2_done="Vieno proceso NI galima parodyti ps -o ni -p PID."

t3_text() {
	_daemon backup-run 15
	lc_say "Tą patį galima pamatyti ir gyvame procesų sąraše: ten šalia NI yra stulpelis PR."
	lc_goal "Paleisk top, rask backup-run eilutę, išeik (q) ir įvesk jos PR reikšmę: answer SKAIČIUS."
}
t3_check() {
	lc_check_answer "$(( $(_ni backup-run | head -n 1) + 20 ))"
}
t3_hint="dG9wIHN0dWxwZWxpcyBQUiA9IDIwICsgTkkuIFBhbGVpc2sgdG9wIGlyIHJhc2sgYmFja3VwLXJ1bi4="
t3_solution="dG9wICAodGFkYSBxIGlyIGFuc3dlciAzNSk="
t3_done="PR = 20 + NI: kuo didesnis PR, tuo žemesnis prioritetas."
