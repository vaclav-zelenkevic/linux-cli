# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111  # variables are read by lib/shell.sh; Lithuanian quotes are intentional
# Mission "gzip" (LPIC-1 103.3). Student-facing text is Lithuanian; all names are English.
# Options and situations: agy research 2026-12-02, only options used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# A hint is one short sentence naming what is needed, e.g. „Reikia naudoti parinktį -p.“ -- never the full command.
MISSION_TITLE="Komanda gzip"
MISSION_TASKS=3
MISSION_VERSION=2
MISSION_ORDER=110

# Time helper for the sandbox: a touch -t stamp N days ago (works with GNU and uutils touch).
_days_ago() { printf '%(%Y%m%d%H%M)T' $(($(printf '%(%s)T' -1) - $1 * 86400)); }

# Sandbox: $1 -- sandbox folder (~/practice/gzip), $2 -- state folder.
mission_setup() {
	local d=$1
	mkdir -p "$d/logs"
	for i in $(seq 1 3000); do printf '10.0.0.%d - GET /index.html 200\n' $((i % 250)); done > "$d/logs/access.log"
	for i in $(seq 1 2000); do printf 'old line %d\n' "$i"; done > "$d/logs/old.log"
	printf 'error: disk full\n' | gzip -c > "$d/logs/error.log.gz"
}

# "Ką išmokai" list: command<TAB>short description.
mission_learned() {
	printf '%s\t%s\n' \
		"gzip old.log" "suglaudina, originalas pakeičiamas" \
		"gzip -k access.log" "suglaudina ir palieka originalą" \
		"gunzip error.log.gz" "išskleidžia .gz"
}

t1_text() {
	lc_say "Žurnalas logs/old.log užima vietą. Vadovas prašo jį suglaudinti; nesuglaudinto originalo nereikia."
	lc_goal "Suglaudink logs/old.log."
}
t1_check() {
	local s=$LC_SANDBOX
	lc_used gzip || return; [ -f "$s/logs/old.log.gz" ] && [ ! -e "$s/logs/old.log" ]
}
t1_hint="UmVpa2lhIG5hdWRvdGkga29tYW5kxIUgZ3ppcC4="
t1_solution="Z3ppcCBsb2dzL29sZC5sb2c="
t1_done="Liko tik old.log.gz."

t2_text() {
	lc_say "Žurnalą logs/access.log reikia išsiųsti paštu, bet serveryje jis turi likti."
	lc_goal "Suglaudink logs/access.log ir palik originalą."
}
t2_check() {
	local s=$LC_SANDBOX
	# Only -k and the .gz file: if the student first forgot -k, the original is already gone.
	lc_used gzip k || return; [ -f "$s/logs/access.log.gz" ]
}
t2_hint="UmVpa2lhIG5hdWRvdGkgcGFyaW5rdMSvIC1rLg=="
t2_solution="Z3ppcCAtayBsb2dzL2FjY2Vzcy5sb2c="
t2_done="Turi abu: access.log ir access.log.gz."

t3_text() {
	lc_say "Kolega atsiuntė suglaudintą žurnalą logs/error.log.gz. Reikia jį perskaityti."
	lc_goal "Išskleisk logs/error.log.gz."
}
t3_check() {
	local s=$LC_SANDBOX
	{ lc_used gunzip || lc_used gzip d; } || return; [ -f "$s/logs/error.log" ]
}
t3_hint="UmVpa2lhIG5hdWRvdGkga29tYW5kxIUgZ3VuemlwLg=="
t3_solution="Z3VuemlwIGxvZ3MvZXJyb3IubG9nLmd6"
t3_done="Žurnalas išskleistas, galima skaityti."
