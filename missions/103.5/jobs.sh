# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111,SC2016  # variables are read by lib/shell.sh; Lithuanian quotes are intentional; sandbox scripts are written literally
# Mission "jobs" (LPIC-1 103.5): cmd &, Ctrl+Z + bg, jobs, kill %N, fg + Ctrl+C. Student-facing text is Lithuanian; all names are English.
# Options and situations: agy research 2026-12-08, only forms used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# Checks run inside the student's shell, so they see its jobs (jobs, %N).
# The jobs are small scripts in the sandbox; they stop by themselves after 1 hour.
MISSION_TITLE="Darbai fone: &, jobs, fg, bg"
MISSION_TASKS=5
MISSION_VERSION=1
MISSION_ORDER=50

# Sandbox: $1 -- sandbox folder (~/practice/jobs), $2 -- state folder.
mission_setup() {
	local d=$1 f
	for f in import-data export-data; do
		printf '#!/bin/bash\n# %s: a long data job (stops after 1 hour).\nend=$((SECONDS + 3600))\nwhile ((SECONDS < end)); do sleep 2; done\n' "$f" > "$d/$f"
		chmod +x "$d/$f"
	done
}

# _state NAME: process state letter (S, T, ...) of the student's job NAME; empty if it does not run.
_state() { ps -o stat= -p "$(pgrep -u "$USER" -x "$1" | head -n 1)" 2> /dev/null | cut -c1; }
# _job NAME: job number of NAME in this shell.
_job() { jobs | grep -F -- "$1" | head -n 1 | sed -E 's/^\[([0-9]+)\].*/\1/'; }

mission_learned() {
	printf '%s\t%s\n' \
		"./import-data &" "paleidžia fone, terminalas laisvas" \
		"Ctrl+Z, tada bg" "sustabdo ir pratęsia fone" \
		"jobs" "šio terminalo darbai ir jų numeriai" \
		"kill %1" "nutraukia darbą pagal numerį" \
		"fg %2, tada Ctrl+C" "grąžina į priekį ir nutraukia"
}

t1_text() {
	lc_say "Duomenų importas ./import-data truks ilgai. Kol jis vyksta, terminale reikia dirbti toliau."
	lc_goal "Paleisk ./import-data taip, kad terminalas liktų laisvas."
}
t1_check() {
	lc_line_has "import-data" || return 2
	[[ $LC_LINE =~ \&[[:space:]]*$ ]] && [ -n "$(_state import-data)" ]
}
t1_hint="S29tYW5kb3MgcGFiYWlnb2plIHJlaWtpYSDFvmVua2xvICYu"
t1_solution="Li9pbXBvcnQtZGF0YSAm"
t1_done="Importas vyksta fone, terminalas laisvas."

t2_text() {
	lc_say "Paleisk eksportą ./export-data (be &). Terminalas bus užimtas -- tada sustabdyk eksportą ir pratęsk jį fone, nepaleisdamas iš naujo."
	lc_goal "Paleisk ./export-data, sustabdyk jį (Ctrl+Z) ir pratęsk fone."
}
t2_check() {
	[[ $LC_LINE == bg* ]] || return 2
	[ "$(_state export-data)" = S ]
}
t2_hint="UG8gQ3RybCtaIHJlaWtpYSBrb21hbmRvcyBiZy4="
t2_solution="Li9leHBvcnQtZGF0YSwgdGFkYSBDdHJsK1ogaXIgYmc="
t2_done="Eksportas tęsiasi fone nuo tos vietos, kur buvo sustabdytas."

t3_text() {
	lc_say "Šiame terminale fone vyksta keli darbai. Kolegai reikia eksporto darbo numerio."
	lc_goal "Parodyk šio terminalo darbus ir įvesk export-data darbo numerį: answer NUMERIS."
}
t3_check() {
	local a n
	a=$(lc_answer) || return 2
	n=$(_job export-data)
	[ -n "$n" ] && [ "${a#%}" = "$n" ]
}
t3_hint="UmVpa2lhIGtvbWFuZG9zIGpvYnM6IG51bWVyaXMgbGF1xb50aW5pdW9zZSBza2xpYXVzdHVvc2Uu"
t3_solution="am9icyAgKHRhZGE6IGFuc3dlciBudW1lcmlzIGnFoSBbIF0p"
t3_done="Numeris laužtiniuose skliaustuose -- darbo numeris, jis galioja tik šiame terminale."

t4_text() {
	lc_say "Paaiškėjo, kad importuojamas ne tas failas. Importą reikia nutraukti."
	lc_goal "Nutrauk import-data pagal darbo numerį (ne pagal PID)."
}
t4_check() {
	[[ $LC_LINE == kill* ]] || return 2
	lc_line_has "%" || return 1
	sleep 0.3
	[ -z "$(_state import-data)" ]
}
t4_hint="UmVpa2lhIGtpbGwgc3UgZGFyYm8gbnVtZXJpdSwgcHZ6LiwgJTEu"
t4_solution="a2lsbCAlMSAgKG51bWVyxK8gcm9kbyBqb2JzKQ=="
t4_done="Importas nutrauktas. %N rašomas tik šiame terminale, kitur reikia PID."

t5_text() {
	lc_say "Eksportą reikia stebėti tiesiogiai, o paskui nutraukti."
	lc_goal "Grąžink export-data į priekį ir nutrauk jį (Ctrl+C)."
}
t5_check() {
	[[ $LC_LINE == fg* ]] || return 2
	[ -z "$(_state export-data)" ]
}
t5_hint="UmVpa2lhIGtvbWFuZG9zIGZnLCB0YWRhIEN0cmwrQy4="
t5_solution="ZmcgJTIsIHRhZGEgQ3RybCtDICAobnVtZXLEryByb2RvIGpvYnMp"
t5_done="Darbas grąžintas į priekį ir nutrauktas."
