# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111  # variables are read by lib/shell.sh; Lithuanian quotes are intentional
# Mission "xz" (LPIC-1 103.3). Student-facing text is Lithuanian; all names are English.
# Options and situations: agy research 2026-12-02, only options used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# A hint is one short sentence naming what is needed, e.g. „Reikia naudoti parinktį -p.“ -- never the full command.
MISSION_TITLE="Komanda xz"
MISSION_TASKS=3
MISSION_VERSION=1
MISSION_ORDER=115

# Time helper for the sandbox: a touch -t stamp N days ago (works with GNU and uutils touch).
_days_ago() { printf '%(%Y%m%d%H%M)T' $(($(printf '%(%s)T' -1) - $1 * 86400)); }

# Sandbox: $1 -- sandbox folder (~/practice/xz), $2 -- state folder.
mission_setup() {
	local d=$1
	mkdir -p "$d/logs" "$d/db"
	for i in $(seq 1 2000); do printf 'archive line %d\n' "$i"; done > "$d/logs/archive.log"
	for i in $(seq 1 3000); do printf 'INSERT INTO t VALUES (%d);\n' "$i"; done > "$d/db/dump.sql"
	printf 'CREATE TABLE t (id int);\n' | xz -c > "$d/db/data.sql.xz"
}

# "Ką išmokai" list: command<TAB>short description.
mission_learned() {
	printf '%s	%s
' \
		"xz archive.log" "suglaudina, originalas pakeičiamas .xz" \
		"xz -k dump.sql" "suglaudina ir palieka originalą" \
		"unxz data.sql.xz" "išskleidžia .xz"
}

t1_text() {
	lc_say "Senas žurnalas logs/archive.log kasdien nebereikalingas, bet saugoti jį reikia kuo mažesnį. Nesuglaudinto originalo nereikia."
	lc_goal "Suglaudink logs/archive.log kuo mažesniu failu."
}
t1_check() {
	local s=$LC_SANDBOX
	lc_used xz || return; [ -f "$s/logs/archive.log.xz" ] && [ ! -e "$s/logs/archive.log" ]
}
t1_hint="UmVpa2lhIG5hdWRvdGkga29tYW5kxIUgeHou"
t1_solution="eHogbG9ncy9hcmNoaXZlLmxvZw=="
t1_done="Liko tik archive.log.xz."

t2_text() {
	lc_say "Duomenų bazės kopiją db/dump.sql reikia saugoti kuo mažesnę. Laikas nesvarbus, originalas turi likti."
	lc_goal "Suglaudink db/dump.sql kuo mažesniu failu ir palik originalą."
}
t2_check() {
	local s=$LC_SANDBOX
	# Only -k and the .xz file: if the student first forgot -k, the original is already gone.
	lc_used xz k || return; [ -f "$s/db/dump.sql.xz" ]
}
t2_hint="UmVpa2lhIG5hdWRvdGkgcGFyaW5rdMSvIC1rLg=="
t2_solution="eHogLWsgZGIvZHVtcC5zcWw="
t2_done="dump.sql.xz -- mažiausias suglaudintas failas."

t3_text() {
	lc_say "Tiekėjas atsiuntė duomenis faile db/data.sql.xz."
	lc_goal "Išskleisk db/data.sql.xz."
}
t3_check() {
	local s=$LC_SANDBOX
	{ lc_used unxz || lc_used xz d; } || return; [ -f "$s/db/data.sql" ]
}
t3_hint="UmVpa2lhIG5hdWRvdGkga29tYW5kxIUgdW54ei4="
t3_solution="dW54eiBkYi9kYXRhLnNxbC54eg=="
t3_done="Duomenys išskleisti."
