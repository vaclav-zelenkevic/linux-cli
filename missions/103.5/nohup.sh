# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111,SC2016  # variables are read by lib/shell.sh; Lithuanian quotes are intentional; sandbox scripts are written literally
# Mission "nohup" (LPIC-1 103.5): nohup cmd &, nohup cmd > file 2>&1 &, watch -n. Student-facing text is Lithuanian; all names are English.
# Options and situations: agy research 2026-12-08, only forms used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# Closing the terminal cannot be checked, so the check reads /proc/PID/status: SigIgn bit 1 = SIGHUP ignored (set by nohup).
# The report is a small script in the sandbox; it stops by itself after 1 hour.
MISSION_TITLE="Be terminalo: nohup, watch"
MISSION_TASKS=3
MISSION_VERSION=1
MISSION_ORDER=60

# Sandbox: $1 -- sandbox folder (~/practice/nohup), $2 -- state folder.
mission_setup() {
	local d=$1
	printf '#!/bin/bash\n# Night report: prints a line, then works for a long time (stops after 1 hour).\necho "report started: $(date +%%T)"\nend=$((SECONDS + 3600))\nwhile ((SECONDS < end)); do sleep 2; done\n' > "$d/night-report"
	chmod +x "$d/night-report"
}

# _hup_ignored: the newest night-report of the student ignores SIGHUP (it survives closing the terminal).
_hup_ignored() {
	local p mask
	sleep 0.3
	p=$(pgrep -u "$USER" -n -x night-report) || return 1
	mask=$(awk '/^SigIgn:/ { print $2 }' "/proc/$p/status" 2> /dev/null)
	[[ $mask =~ ^[0-9a-fA-F]+$ ]] && (((16#$mask & 1) == 1))
}

mission_learned() {
	printf '%s\t%s\n' \
		"nohup ./night-report &" "veikia ir uždarius terminalą; išvestis -- nohup.out" \
		"nohup ./night-report > report.log 2>&1 &" "išvestis į savo failą" \
		"watch -n 2 \"pgrep -a night-report\"" "kartoja komandą kas 2 s; išeiti -- Ctrl+C"
}

t1_text() {
	lc_say "Naktinė ataskaita ./night-report skaičiuoja kelias valandas. Tu dirbi per SSH ir netrukus atsijungsi, o ataskaita turi veikti toliau."
	lc_goal "Paleisk ./night-report fone taip, kad ji veiktų ir uždarius terminalą."
}
t1_check() {
	lc_line_has "night-report" || return 2
	lc_used nohup || return 1
	_hup_ignored
}
t1_hint="UmVpa2lhIGtvbWFuZG9zIG5vaHVwIGlyIMW+ZW5rbG8gJiBwYWJhaWdvamUu"
t1_solution="bm9odXAgLi9uaWdodC1yZXBvcnQgJg=="
t1_done="Ataskaita ignoruoja SIGHUP. Ką ji išvedė, rasi faile nohup.out."

t2_text() {
	lc_say "Kolega nori ataskaitos išvestį matyti ne nohup.out, o faile report.log. Klaidos taip pat turi patekti į tą patį failą."
	lc_goal "Dar kartą paleisk ./night-report su nohup fone, išvestį ir klaidas nukreipk į report.log."
}
t2_check() {
	lc_line_has "night-report" || return 2
	lc_used nohup || return 1
	lc_line_has "report.log" && lc_line_has "2>&1" || return 1
	_hup_ignored && grep -q "report started" "$LC_SANDBOX/report.log" 2> /dev/null
}
t2_hint="UHJpZcWhICYgcmVpa2lhID4gcmVwb3J0LmxvZyAyPiYxLg=="
t2_solution="bm9odXAgLi9uaWdodC1yZXBvcnQgPiByZXBvcnQubG9nIDI+JjEgJg=="
t2_done="Išvestis -- report.log faile, nohup.out nebepildomas."

t3_text() {
	lc_say "Vadovas prašo stebėti, ar ataskaitos procesai dar veikia. Sąrašas turi atsinaujinti pats kas 2 sekundes."
	lc_goal "Kas 2 sekundes kartok pgrep -a night-report, pažiūrėk ir išeik (Ctrl+C)."
}
t3_check() {
	lc_used watch || return
	lc_line_has "-n" && lc_line_has "pgrep" || return 1
	pkill -u "$USER" -x night-report
	return 0
}
t3_hint="UmVpa2lhIHdhdGNoIHN1IHBhcmlua3RpbWkgLW4gMiBpciBrb21hbmRhIGthYnV0xJdzZS4="
t3_solution="d2F0Y2ggLW4gMiAicGdyZXAgLWEgbmlnaHQtcmVwb3J0Ig=="
t3_done="watch kartoja komandą, kol paspaudi Ctrl+C. Ataskaitas sustabdė kolega."
