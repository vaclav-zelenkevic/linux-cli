# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111  # variables are read by lib/shell.sh; Lithuanian quotes are intentional
# Mission "errors" (LPIC-1 103.4): 2> and 2>/dev/null. Student-facing text is Lithuanian; all names are English.
# Forms and situations: agy research 2026-12-06 (two rounds), only forms used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# Checks look at the resulting files first and at the command line only where the file cannot show the form.
# The locked folder lab/private (mode 000, empty) gives exactly one "Permission denied" for a normal user.
MISSION_TITLE="Klaidos atskirai: 2>"
MISSION_TASKS=3
MISSION_VERSION=1
MISSION_ORDER=20

# Sandbox: $1 -- sandbox folder (~/practice/errors), $2 -- state folder.
mission_setup() {
	local d=$1
	mkdir -p "$d/lab/db" "$d/lab/app" "$d/lab/private"
	printf 'port=5432\n' > "$d/lab/db/db.conf"
	printf 'port=8080\n' > "$d/lab/app/app.conf"
	chmod 000 "$d/lab/private"
}

mission_learned() {
	printf '%s\t%s\n' \
		"find lab -name \"*.conf\" 2>/dev/null" "be klaidų pranešimų" \
		"find lab -name \"*.conf\" 2> errors.txt" "klaidos faile" \
		"find lab -name \"*.conf\" > found.txt 2> errors.txt" "kiekvienas srautas į savo failą"
}

t1_text() {
	lc_say "Ieškai .conf failų aplanke lab. Tarp rezultatų atsiranda pranešimas „Permission denied“, nes vieno aplanko skaityti negalima."
	lc_goal "Rask visus .conf failus aplanke lab taip, kad klaidų pranešimų ekrane nebūtų."
}
t1_check() {
	lc_used find || return
	[[ $LC_LINE =~ 2\>\ */dev/null ]]
}
t1_hint="S2xhaWRvcyAoc3JhdXRhcyAyKSBnYWxpIGVpdGkgxK8gL2Rldi9udWxsLg=="
t1_solution="ZmluZCBsYWIgLW5hbWUgIiouY29uZiIgMj4vZGV2L251bGw="
t1_done="Ekrane liko tik rasti failai."

t2_text() {
	lc_say "Vadovas nori žinoti, kurių aplankų nepavyko patikrinti. Klaidų pranešimai reikalingi faile, o rezultatai gali likti ekrane."
	lc_goal "Paleisk tą pačią paiešką aplanke lab, o klaidas išsaugok faile errors.txt."
}
t2_check() {
	local s=$LC_SANDBOX
	lc_used find || return
	grep -q 'denied' "$s/errors.txt" 2> /dev/null && ! grep -q 'db.conf' "$s/errors.txt"
}
t2_hint="UmVpa2lhIMW+ZW5rbG8gMj4gaXIgZmFpbG8gdmFyZG8u"
t2_solution="ZmluZCBsYWIgLW5hbWUgIiouY29uZiIgMj4gZXJyb3JzLnR4dA=="
t2_done="Faile errors.txt -- tik klaidos."

t3_text() {
	lc_say "Ataskaitai reikia dviejų failų: viename -- rasti failai, kitame -- klaidos."
	lc_goal "Viena komanda rask .conf failus aplanke lab: rezultatus išsaugok faile found.txt, klaidas -- faile errors.txt."
}
t3_check() {
	local s=$LC_SANDBOX
	lc_used find || return
	[[ $LC_LINE =~ 2\> ]] || return 1
	grep -q 'db.conf' "$s/found.txt" 2> /dev/null && grep -q 'app.conf' "$s/found.txt" \
		&& ! grep -q 'denied' "$s/found.txt" && grep -q 'denied' "$s/errors.txt" 2> /dev/null
}
t3_hint="UmVpa2lhIGR2aWVqxbMgbnVrcmVpcGltxbM6ID4gaXIgMj4u"
t3_solution="ZmluZCBsYWIgLW5hbWUgIiouY29uZiIgPiBmb3VuZC50eHQgMj4gZXJyb3JzLnR4dA=="
t3_done="Rezultatai ir klaidos atskirti."
