# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111  # variables are read by lib/shell.sh; Lithuanian quotes are intentional
# Mission "tee" (LPIC-1 103.4): tee, tee -a, 2>&1 | tee. Student-facing text is Lithuanian; all names are English.
# Forms and situations: agy research 2026-12-06 (two rounds), only forms used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# Checks look at the resulting files first and at the command line only where the file cannot show the form.
# sudo tee is only on the slides: the student VM works without sudo.
MISSION_TITLE="Ekrane ir faile: tee"
MISSION_TASKS=3
MISSION_VERSION=1
MISSION_ORDER=50
_make_backup_script() {
	cat > "$1/backup.sh" << 'SCRIPT'
#!/usr/bin/env bash
echo "Backup done: /srv/www"
echo "ERROR: folder /srv/media not found" >&2
SCRIPT
	chmod +x "$1/backup.sh"
}

# Sandbox: $1 -- sandbox folder (~/practice/tee), $2 -- state folder.
mission_setup() { _make_backup_script "$1"; }

mission_learned() {
	printf '%s\t%s\n' \
		"df -h | tee disk.txt" "ekrane ir faile" \
		"df -h | tee -a disk.txt" "prideda failo gale" \
		"./backup.sh 2>&1 | tee run.log" "abu srautai ekrane ir faile"
}

t1_text() {
	lc_say "Vadovas telefonu klausia, kiek vietos liko diskuose. Rezultatą reikia matyti ekrane dabar, o failą disk.txt jam persiųsti vėliau."
	lc_goal "Parodyk df -h rezultatą ekrane ir kartu išsaugok jį faile disk.txt."
}
t1_check() {
	local s=$LC_SANDBOX
	lc_used df || return; lc_line_has "tee" && [ -s "$s/disk.txt" ]
}
t1_hint="UmVpa2lhIHZhbXpkxb5pbyB8IGlyIGtvbWFuZG9zIHRlZS4="
t1_solution="ZGYgLWggfCB0ZWUgZGlzay50eHQ="
t1_done="Rezultatas ir ekrane, ir faile."

t2_text() {
	lc_say "Po valandos vadovas prašo dar kartą patikrinti vietą diske. Naujas rezultatas turi būti pridėtas prie ankstesnio failo disk.txt, kad būtų galima palyginti."
	lc_goal "Dar kartą paleisk df -h: rezultatas ekrane ir failo disk.txt gale."
}
t2_check() {
	local s=$LC_SANDBOX head
	lc_used df || return; lc_line_has "tee" || return 1
	head=$(head -n 1 "$s/disk.txt" 2> /dev/null)
	[ -n "$head" ] && [ "$(grep -cxF "$head" "$s/disk.txt")" -ge 2 ]
}
t2_hint="S29tYW5kYWkgdGVlIHJlaWtpYSBwYXJpbmt0aWVzIC1hLg=="
t2_solution="ZGYgLWggfCB0ZWUgLWEgZGlzay50eHQ="
t2_done="Faile -- abu matavimai vienas po kito."

t3_text() {
	lc_say "Paleidi ./backup.sh ir nori iš karto matyti, kas vyksta, ir kartu išsaugoti visą išvestį (ir klaidas) faile run.log."
	lc_goal "Paleisk ./backup.sh: abu srautai ekrane ir faile run.log."
}
t3_check() {
	local s=$LC_SANDBOX
	lc_line_has "backup.sh" || return 2
	lc_line_has "tee" && grep -q 'Backup done' "$s/run.log" 2> /dev/null && grep -q 'ERROR' "$s/run.log"
}
t3_hint="UHJpZcWhIHZhbXpkxK8ga2xhaWRhcyBzdWp1bmsgc3UgMj4mMSwgdGFkYSB8IHRlZS4="
t3_solution="Li9iYWNrdXAuc2ggMj4mMSB8IHRlZSBydW4ubG9n"
t3_done="Klaida irgi pateko į run.log."
