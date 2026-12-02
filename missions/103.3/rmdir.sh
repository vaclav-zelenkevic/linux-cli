# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111  # variables are read by lib/shell.sh; Lithuanian quotes are intentional
# Mission "rmdir" (LPIC-1 103.3). Student-facing text is Lithuanian; all names are English.
# Options and situations: agy research 2026-12-02, only options used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# A hint is one short sentence naming what is needed, e.g. „Reikia naudoti parinktį -p.“ -- never the full command.
MISSION_TITLE="Komanda rmdir"
MISSION_TASKS=3
MISSION_VERSION=1
MISSION_ORDER=40

# Time helper for the sandbox: a touch -t stamp N days ago (works with GNU and uutils touch).
_days_ago() { printf '%(%Y%m%d%H%M)T' $(($(printf '%(%s)T' -1) - $1 * 86400)); }

# Sandbox: $1 -- sandbox folder (~/practice/rmdir), $2 -- state folder.
mission_setup() {
	local d=$1
	mkdir -p "$d/old-release" "$d/tmp1" "$d/tmp2" "$d/old-data"
	printf 'id,name\n1,Jonas\n' > "$d/old-data/data.csv"
}

# "Ką išmokai" list: command<TAB>short description.
mission_learned() {
	printf '%s\t%s\n' \
		"rmdir old-release" "pašalina tuščią aplanką" \
		"rmdir tmp1 tmp2" "keli tušti aplankai" \
		"rmdir old-data" "netuščias -- klaida, duomenys saugūs"
}

t1_text() {
	lc_say "Senas leidimo aplankas old-release tuščias ir nebereikalingas."
	lc_goal "Pašalink aplanką old-release komanda, kuri šalina tik tuščius aplankus."
}
t1_check() {
	local s=$LC_SANDBOX
	lc_used rmdir || return; [ ! -d "$s/old-release" ]
}
t1_hint="UmVpa2lhIG5hdWRvdGkga29tYW5kxIUgcm1kaXIu"
t1_solution="cm1kaXIgb2xkLXJlbGVhc2U="
t1_done="Aplankas pašalintas."

t2_text() {
	lc_say "Po testų liko du tušti aplankai: tmp1 ir tmp2."
	lc_goal "Pašalink abu viena komanda."
}
t2_check() {
	local s=$LC_SANDBOX
	lc_used rmdir || return; [ ! -d "$s/tmp1" ] && [ ! -d "$s/tmp2" ]
}
t2_hint="UmVpa2lhIHBhcmHFoXl0aSBhYnUgYXBsYW5rxbMgdmFyZHVzLg=="
t2_solution="cm1kaXIgdG1wMSB0bXAy"
t2_done="Abu aplankai pašalinti."

t3_text() {
	lc_say "Kolega klausia, ar ta pačia komanda galima pašalinti ir aplanką old-data. Jame yra duomenų failas."
	lc_goal "Pabandyk pašalinti old-data ta pačia komanda. Ar aplankas liko? Įrašyk: answer taip arba answer ne"
}
t3_check() {
	local s=$LC_SANDBOX
	lc_check_answer taip
}
t3_hint="UmVpa2lhIHBhbGVpc3RpIHJtZGlyIGlyIHBhdGlrcmludGkgc3UgbHMu"
t3_solution="cm1kaXIgb2xkLWRhdGEgICh0YWRhOiBhbnN3ZXIgdGFpcCk="
t3_done="Aplankas liko: duomenys saugūs."
