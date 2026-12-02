# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111  # variables are read by lib/shell.sh; Lithuanian quotes are intentional
# Mission "cpio" (LPIC-1 103.3). Student-facing text is Lithuanian; all names are English.
# Options and situations: agy research 2026-12-02, only options used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# A hint is one short sentence naming what is needed, e.g. „Reikia naudoti parinktį -p.“ -- never the full command.
MISSION_TITLE="Komanda cpio"
MISSION_TASKS=3
MISSION_VERSION=1
MISSION_ORDER=140

# Time helper for the sandbox: a touch -t stamp N days ago (works with GNU and uutils touch).
_days_ago() { printf '%(%Y%m%d%H%M)T' $(($(printf '%(%s)T' -1) - $1 * 86400)); }

# Sandbox: $1 -- sandbox folder (~/practice/cpio), $2 -- state folder.
mission_setup() {
	local d=$1
	mkdir -p "$d/srv/nginx/sites" "$d/srv/app" "$d/restore"
	printf 'worker_processes 1;\n' > "$d/srv/nginx/nginx.conf"
	printf 'server_name example;\n' > "$d/srv/nginx/sites/site.conf"
	printf 'port=8080\n' > "$d/srv/app/app.conf"
	printf 'x\n' > "$d/srv/app/app.log"
}

# "Ką išmokai" list: command<TAB>short description.
mission_learned() {
	printf '%s\t%s\n' \
		"find srv -name \"*.conf\" | cpio -o > confs.cpio" "archyvas iš find sąrašo" \
		"cpio -t < confs.cpio" "archyvo turinys" \
		"cpio -id < confs.cpio" "išskleidžia su aplankais"
}

t1_text() {
	lc_say "Reikia atsarginės visų .conf failų iš aplanko srv kopijos viename archyve confs.cpio. Failų sąrašą duoda find."
	lc_goal "Sudėk visus .conf failus iš srv į archyvą confs.cpio."
}
t1_check() {
	local s=$LC_SANDBOX
	lc_line_has "cpio" && lc_line_has "-o" || return 2; [ -s "$s/confs.cpio" ] && [ "$(cpio -it < "$s/confs.cpio" 2> /dev/null | grep -c '\.conf$')" -eq 3 ]
}
t1_hint="UmVpa2lhIG5hdWRvdGkgZmluZCwgfCBpciBjcGlvIC1vLg=="
t1_solution="ZmluZCBzcnYgLW5hbWUgIiouY29uZiIgfCBjcGlvIC1vID4gY29uZnMuY3Bpbw=="
t1_done="Archyve trys .conf failai."

t2_text() {
	lc_say "Prieš išskleidžiant reikia pažiūrėti, kas yra archyve."
	lc_goal "Parodyk archyvo confs.cpio turinį ir įrašyk, kiek failų jame: answer SKAIČIUS"
}
t2_check() {
	local s=$LC_SANDBOX
	lc_check_answer 3
}
t2_hint="UmVpa2lhIG5hdWRvdGkgY3BpbyAtdC4="
t2_solution="Y3BpbyAtdCA8IGNvbmZzLmNwaW8gICh0YWRhOiBhbnN3ZXIgU0tBScSMSVVTKQ=="
t2_done="Archyve trys failai."

t3_text() {
	lc_say "Failus reikia atkurti aplanke restore, ne ten, kur jie buvo."
	lc_goal "Išskleisk confs.cpio į aplanką restore."
}
t3_check() {
	local s=$LC_SANDBOX
	lc_line_has "cpio" || return 2; [ -f "$s/restore/srv/nginx/nginx.conf" ]
}
t3_hint="UmVpa2lhIG5hdWRvdGkgY3BpbyAtaWQgYXBsYW5rZSByZXN0b3JlLg=="
t3_solution="Y2QgcmVzdG9yZSAmJiBjcGlvIC1pZCA8IC4uL2NvbmZzLmNwaW8="
t3_done="Failai atkurti aplanke restore."
