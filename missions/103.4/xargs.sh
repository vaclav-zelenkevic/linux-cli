# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111  # variables are read by lib/shell.sh; Lithuanian quotes are intentional
# Mission "xargs" (LPIC-1 103.4): find -print0 | xargs -0, xargs grep -l, xargs -I {}. Student-facing text is Lithuanian; all names are English.
# Forms and situations: agy research 2026-12-06 (two rounds), only forms used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# Checks look at the resulting files first and at the command line only where the file cannot show the form.
# One old log has a space in its name: without -print0 / -0 it is not removed.
MISSION_TITLE="Eilutės tampa argumentais: xargs"
MISSION_TASKS=3
MISSION_VERSION=1
MISSION_ORDER=60

# Time helper for the sandbox: a touch -t stamp N days ago (works with GNU and uutils touch).
_days_ago() { printf '%(%Y%m%d%H%M)T' $(($(printf '%(%s)T' -1) - $1 * 86400)); }

# Sandbox: $1 -- sandbox folder (~/practice/xargs), $2 -- state folder.
mission_setup() {
	local d=$1 f
	mkdir -p "$d/logs" "$d/conf"
	for f in "app-2026-09.gz" "web report.gz" "app-2026-12.gz"; do printf 'x\n' | gzip > "$d/logs/$f"; done
	touch -t "$(_days_ago 60)" "$d/logs/app-2026-09.gz" "$d/logs/web report.gz"
	printf 'port=8080\n' > "$d/conf/app.conf"
	printf 'debug=yes\n' > "$d/conf/web.conf"
	printf 'user=db\n' > "$d/conf/db.conf"
	printf 'conf/app.conf\nconf/web.conf\n' > "$d/files.txt"
}

mission_learned() {
	printf '%s\t%s\n' \
		"find logs -name \"*.gz\" -mtime +30 -print0 | xargs -0 rm" "šalina rastus, ir su tarpais" \
		"find conf -name \"*.conf\" | xargs grep -l \"debug=yes\"" "kuriame faile yra žodis" \
		"xargs -I {} cp {} {}.bak < files.txt" "{} -- vardo vieta komandoje"
}

t1_text() {
	lc_say "Aplanke logs kaupiasi seni glaudinti žurnalai. Tie, kurie senesni nei 30 dienų, turi būti pašalinti, nauji -- likti. Vieno failo varde yra tarpas."
	lc_goal "Rask .gz failus, senesnius nei 30 dienų, su find ir pašalink juos per xargs rm."
}
t1_check() {
	local s=$LC_SANDBOX
	lc_line_has "xargs" || return 2
	[ ! -e "$s/logs/app-2026-09.gz" ] && [ ! -e "$s/logs/web report.gz" ] && [ -e "$s/logs/app-2026-12.gz" ]
}
t1_hint="RMSXbCB0YXJwbyB2YXJkZTogZmluZCBzdSAtcHJpbnQwLCB4YXJncyBzdSAtMC4="
t1_solution="ZmluZCBsb2dzIC1uYW1lICIqLmd6IiAtbXRpbWUgKzMwIC1wcmludDAgfCB4YXJncyAtMCBybQ=="
t1_done="Seni žurnalai pašalinti, net ir tas, kurio varde yra tarpas."

t2_text() {
	lc_say "Programa į žurnalą rašo per daug, nes viename .conf faile aplanke conf įjungta debug=yes. Reikia sužinoti, kuriame."
	lc_goal "Rask .conf failus su find, per xargs ieškok juose debug=yes (grep -l) ir įrašyk failo vardą: answer VARDAS"
}
t2_check() {
	lc_check_answer_folder web.conf
}
t2_hint="S29tYW5kYWkgZ3JlcCByZWlraWEgcGFyaW5rdGllcyAtbDogamkgacWhdmVkYSB0aWsgZmFpbMWzIHZhcmR1cy4="
t2_solution="ZmluZCBjb25mIC1uYW1lICIqLmNvbmYiIHwgeGFyZ3MgZ3JlcCAtbCAiZGVidWc9eWVzIiAgKHRhZGE6IGFuc3dlciBWQVJEQVMp"
t2_done="debug=yes yra faile web.conf."

t3_text() {
	lc_say "Prieš keičiant konfigūraciją reikia atsarginių kopijų. Faile files.txt surašyti failai, kuriuos keisi; kiekvienam reikia kopijos tame pačiame aplanke su plėtiniu .bak."
	lc_goal "Per xargs su -I {} nukopijuok kiekvieną files.txt failą į failą su plėtiniu .bak."
}
t3_check() {
	local s=$LC_SANDBOX
	lc_line_has "xargs" || return 2
	[ -f "$s/conf/app.conf.bak" ] && [ -f "$s/conf/web.conf.bak" ]
}
t3_hint="S29tYW5kb2plIGNwIHt9IHJlaWtpYSBwYXJhxaF5dGkgZHUga2FydHVzOiB7fSBpciB7fS5iYWsu"
t3_solution="eGFyZ3MgLUkge30gY3Age30ge30uYmFrIDwgZmlsZXMudHh0"
t3_done="Kopijos app.conf.bak ir web.conf.bak sukurtos."
