# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111  # variables are read by lib/shell.sh; Lithuanian quotes are intentional
# Mission "both" (LPIC-1 103.4): 2>&1 and &>. Student-facing text is Lithuanian; all names are English.
# Forms and situations: agy research 2026-12-06 (two rounds), only forms used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# Checks look at the resulting files first and at the command line only where the file cannot show the form.
# backup.sh prints one line to stdout and one to stderr.
MISSION_TITLE="Abu srautai: 2>&1 ir &>"
MISSION_TASKS=3
MISSION_VERSION=1
MISSION_ORDER=30

_cron_seed() { printf 'Backup done: /srv/www\nERROR: folder /srv/media not found\n'; }
_make_backup_script() {
	cat > "$1/backup.sh" << 'SCRIPT'
#!/usr/bin/env bash
echo "Backup done: /srv/www"
echo "ERROR: folder /srv/media not found" >&2
SCRIPT
	chmod +x "$1/backup.sh"
}

# Sandbox: $1 -- sandbox folder (~/practice/both), $2 -- state folder.
mission_setup() {
	_make_backup_script "$1"
	_cron_seed > "$1/cron.log"
}

mission_learned() {
	printf '%s\t%s\n' \
		"./backup.sh >> cron.log 2>&1" "abu srautai failo gale" \
		"./backup.sh > out.log 2>&1" "pirma > failas, tada 2>&1" \
		"./backup.sh &> /dev/null" "ekrane nieko"
}

# _has_both FILE: the file has the normal line and the error line of backup.sh.
_has_both() { grep -q 'Backup done' "$1" 2> /dev/null && grep -q 'ERROR' "$1"; }

t1_text() {
	lc_say "Scenarijus backup.sh kas naktį paleidžiamas automatiškai. Ryte niekas nemato ekrano, todėl ir rezultatai, ir klaidos turi atsidurti žurnale cron.log. Ankstesnių naktų įrašai turi likti."
	lc_goal "Paleisk ./backup.sh taip, kad abu srautai būtų pridėti failo cron.log gale."
}
t1_check() {
	local s=$LC_SANDBOX
	lc_line_has "backup.sh" || return 2
	if [ "$(head -n 2 "$s/cron.log" 2> /dev/null)" != "$(_cron_seed)" ]; then
		_cron_seed > "$s/cron.log"
		return 1
	fi
	[ "$(grep -c 'ERROR' "$s/cron.log")" -ge 2 ] && [ "$(grep -c 'Backup done' "$s/cron.log")" -ge 2 ]
}
t1_hint="UmVpa2lhID4+IGlyIDI+JjEgKGLFq3RlbnQgdG9raWEgdHZhcmthKS4="
t1_solution="Li9iYWNrdXAuc2ggPj4gY3Jvbi5sb2cgMj4mMQ=="
t1_done="Žurnale -- abi eilutės, senos liko."

t2_text() {
	lc_say "Kolega parašė ./backup.sh 2>&1 > out.log, bet klaidos pranešimas vis tiek liko ekrane, o faile out.log jo nėra."
	lc_goal "Pataisyk komandą: faile out.log turi būti ir rezultatas, ir klaida."
}
t2_check() {
	local s=$LC_SANDBOX
	lc_line_has "backup.sh" || return 2
	_has_both "$s/out.log"
}
t2_hint="UGlybWlhdXNpYSA+IG91dC5sb2csIHRpayBwbyB0byAyPiYxLg=="
t2_solution="Li9iYWNrdXAuc2ggPiBvdXQubG9nIDI+JjE="
t2_done="Tvarka svarbi: nukreipimai skaitomi iš kairės į dešinę."

t3_text() {
	lc_say "Tikrini, ar scenarijus apskritai pasileidžia. Ekrane nieko matyti nereikia: nei rezultato, nei klaidų."
	lc_goal "Paleisk ./backup.sh taip, kad ekrane nieko nebūtų."
}
t3_check() {
	lc_line_has "backup.sh" || return 2
	[[ $LC_LINE =~ \&\>\ */dev/null ]] || [[ $LC_LINE =~ \>\ */dev/null\ +2\>\&1 ]]
}
t3_hint="QWJ1IHNyYXV0YWkgZ2FsaSBlaXRpIMSvIC9kZXYvbnVsbDogdcW+dGVua2Egxb5lbmtsbyAmPi4="
t3_solution="Li9iYWNrdXAuc2ggJj4gL2Rldi9udWxs"
t3_done="Ekrane tuščia -- abu srautai nukreipti į /dev/null."
