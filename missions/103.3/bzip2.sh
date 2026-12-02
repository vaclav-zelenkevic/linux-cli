# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111  # variables are read by lib/shell.sh; Lithuanian quotes are intentional
# Mission "bzip2" (LPIC-1 103.3). Student-facing text is Lithuanian; all names are English.
# Options and situations: agy research 2026-12-02, only options used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# A hint is one short sentence naming what is needed, e.g. „Reikia naudoti parinktį -p.“ -- never the full command.
MISSION_TITLE="Komanda bzip2"
MISSION_TASKS=3
MISSION_VERSION=1
MISSION_ORDER=112

# Time helper for the sandbox: a touch -t stamp N days ago (works with GNU and uutils touch).
_days_ago() { printf '%(%Y%m%d%H%M)T' $(($(printf '%(%s)T' -1) - $1 * 86400)); }

# Sandbox: $1 -- sandbox folder (~/practice/bzip2), $2 -- state folder.
mission_setup() {
	local d=$1
	mkdir -p "$d/logs"
	for i in $(seq 1 2000); do printf 'old line %d\n' "$i"; done > "$d/logs/old.log"
	for i in $(seq 1 3000); do printf '10.0.0.%d - GET / 200\n' $((i % 250)); done > "$d/logs/access.log"
	printf 'error: disk full\n' | bzip2 -c > "$d/logs/error.log.bz2"
}

# "Ką išmokai" list: command<TAB>short description.
mission_learned() {
	printf '%s\t%s\n' \
		"bzip2 old.log" "suglaudina; originalas pakeičiamas .bz2" \
		"bzip2 -k access.log" "suglaudina ir palieka originalą" \
		"bunzip2 error.log.bz2" "išskleidžia .bz2"
}

t1_text() {
	lc_say "Senesni įmonės archyvai saugomi .bz2 formatu. Žurnalą logs/old.log reikia suglaudinti tuo pačiu formatu; originalo nereikia."
	lc_goal "Suglaudink logs/old.log į .bz2 failą."
}
t1_check() {
	local s=$LC_SANDBOX
	lc_used bzip2 || return; [ -f "$s/logs/old.log.bz2" ] && [ ! -e "$s/logs/old.log" ]
}
t1_hint="UmVpa2lhIG5hdWRvdGkga29tYW5kxIUgYnppcDIu"
t1_solution="YnppcDIgbG9ncy9vbGQubG9n"
t1_done="Liko tik old.log.bz2."

t2_text() {
	lc_say "Žurnalą logs/access.log reikia išsiųsti .bz2 formatu, bet serveryje jis turi likti."
	lc_goal "Suglaudink logs/access.log į .bz2 ir palik originalą."
}
t2_check() {
	local s=$LC_SANDBOX
	# Only -k and the .bz2 file: if the student first forgot -k, the original is already gone.
	lc_used bzip2 k || return; [ -f "$s/logs/access.log.bz2" ]
}
t2_hint="UmVpa2lhIG5hdWRvdGkgcGFyaW5rdMSvIC1rLg=="
t2_solution="YnppcDIgLWsgbG9ncy9hY2Nlc3MubG9n"
t2_done="Turi abu: access.log ir access.log.bz2."

t3_text() {
	lc_say "Iš seno archyvo gautas žurnalas logs/error.log.bz2. Reikia jį perskaityti."
	lc_goal "Išskleisk logs/error.log.bz2."
}
t3_check() {
	local s=$LC_SANDBOX
	{ lc_used bunzip2 || lc_used bzip2 d; } || return; [ -f "$s/logs/error.log" ]
}
t3_hint="UmVpa2lhIG5hdWRvdGkga29tYW5kxIUgYnVuemlwMi4="
t3_solution="YnVuemlwMiBsb2dzL2Vycm9yLmxvZy5iejI="
t3_done="Žurnalas išskleistas."
