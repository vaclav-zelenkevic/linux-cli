# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111  # variables are read by lib/shell.sh; Lithuanian quotes are intentional
# Mission "output" (LPIC-1 103.4): > and >>. Student-facing text is Lithuanian; all names are English.
# Forms and situations: agy research 2026-12-06 (two rounds), only forms used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# Checks look at the resulting files first and at the command line only where the file cannot show the form.
MISSION_TITLE="Rezultatas į failą: > ir >>"
MISSION_TASKS=4
MISSION_VERSION=1
MISSION_ORDER=10

_work_seed() { printf '2026-12-01 10:02 config checked\n2026-12-03 14:40 disk cleaned\n'; }
_changes_seed() { printf 'Changes on srv01\n- disk cleaned\n'; }

# Sandbox: $1 -- sandbox folder (~/practice/output), $2 -- state folder.
mission_setup() {
	local d=$1
	_work_seed > "$d/work.log"
	_changes_seed > "$d/changes.log"
	for i in $(seq 1 3000); do printf '2026-12-05 03:%02d app: request served\n' $((i % 60)); done > "$d/app.log"
}

# "Ką išmokai" list: command<TAB>short description.
mission_learned() {
	printf '%s\t%s\n' \
		"ls -l /etc > etc-before.txt" "rezultatas į failą (perrašo)" \
		"date >> work.log" "prideda failo gale" \
		"echo \"tekstas\" >> changes.log" "prideda eilutę" \
		"> app.log" "išvalo failą, jo nepašalina"
}

# _seed_kept FILE SEEDFN: the old lines are still at the top; if a > wiped them, restore and fail.
_seed_kept() {
	local f=$LC_SANDBOX/$1
	if [ "$(head -n 2 "$f" 2> /dev/null)" != "$($2)" ]; then
		$2 > "$f"
		return 1
	fi
}

t1_text() {
	lc_say "Prieš keičiant konfigūraciją vadovas prašo išsaugoti aplanko /etc turinio sąrašą, kad vėliau būtų galima palyginti."
	lc_goal "Išsaugok komandos ls -l /etc rezultatą faile etc-before.txt."
}
t1_check() {
	local s=$LC_SANDBOX
	lc_used ls || return; lc_line_has ">" || return 2
	[ -s "$s/etc-before.txt" ] && grep -q 'passwd' "$s/etc-before.txt"
}
t1_hint="UmVpa2lhIMW+ZW5rbG8gPiwgcG8gam8gLS0gZmFpbG8gdmFyZGFzLg=="
t1_solution="bHMgLWwgL2V0YyA+IGV0Yy1iZWZvcmUudHh0"
t1_done="Sąrašas faile, ekrane jo nebuvo."

t2_text() {
	lc_say "Faile work.log administratoriai žymi, kada dirbo su serveriu. Jame jau yra dvi eilutės, jų prarasti negalima."
	lc_goal "Pridėk dabartinę datą ir laiką (komanda date) failo work.log gale."
}
t2_check() {
	local s=$LC_SANDBOX
	lc_line_has "date" && lc_line_has ">" || return 2
	_seed_kept work.log _work_seed || return
	[ "$(wc -l < "$s/work.log")" -ge 3 ]
}
t2_hint="UmVpa2lhIMW+ZW5rbG8gPj46IGppcyBwcmlkZWRhLCBvIG5lIHBlcnJhxaFvLg=="
t2_solution="ZGF0ZSA+PiB3b3JrLmxvZw=="
t2_done="Senos eilutės liko, nauja -- gale."

t3_text() {
	lc_say "Ką tik atnaujinai paketus. Pakeitimų žurnale changes.log tai reikia pažymėti nauja eilute."
	lc_goal "Pridėk eilutę „- packages updated“ failo changes.log gale."
}
t3_check() {
	local s=$LC_SANDBOX
	{ lc_used echo || lc_used printf; } || return; lc_line_has ">" || return 2
	_seed_kept changes.log _changes_seed || return
	tail -n 1 "$s/changes.log" | grep -q 'packages updated'
}
t3_hint="UmVpa2lhIGtvbWFuZG9zIGVjaG8gaXIgxb5lbmtsbyA+Pi4="
t3_solution="ZWNobyAiLSBwYWNrYWdlcyB1cGRhdGVkIiA+PiBjaGFuZ2VzLmxvZw=="
t3_done="Pakeitimas užrašytas."

t4_text() {
	lc_say "Žurnalas app.log užaugo ir užima vietą. Programa į jį rašo toliau, todėl failo šalinti negalima -- jį reikia tik išvalyti."
	lc_goal "Išvalyk app.log taip, kad failas liktų, bet būtų tuščias."
}
t4_check() {
	local s=$LC_SANDBOX
	lc_line_has "app.log" || return 2
	{ lc_line_has ">" || lc_line_has truncate || lc_line_has "rm "; } || return 2
	[ -f "$s/app.log" ] && [ ! -s "$s/app.log" ] && ! lc_line_has "rm "
}
t4_hint="UmVpa2lhIHRpayDFvmVua2xvID4gaXIgZmFpbG8gdmFyZG8u"
t4_solution="PiBhcHAubG9n"
t4_done="Failas liko, bet jis tuščias."
