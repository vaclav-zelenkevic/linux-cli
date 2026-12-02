# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111  # variables are read by lib/shell.sh; Lithuanian quotes are intentional
# Mission "mv" (LPIC-1 103.3). Student-facing text is Lithuanian; all names are English.
# Options and situations: agy research 2026-12-02, only options used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# A hint is one short sentence naming what is needed, e.g. „Reikia naudoti parinktį -p.“ -- never the full command.
MISSION_TITLE="Komanda mv"
MISSION_TASKS=4
MISSION_VERSION=1
MISSION_ORDER=60

# Time helper for the sandbox: a touch -t stamp N days ago (works with GNU and uutils touch).
_days_ago() { printf '%(%Y%m%d%H%M)T' $(($(printf '%(%s)T' -1) - $1 * 86400)); }

# Sandbox: $1 -- sandbox folder (~/practice/mv), $2 -- state folder.
mission_setup() {
	local d=$1
	mkdir -p "$d/docs" "$d/enabled" "$d/config" "$d/new"
	printf 'Ataskaita\n' > "$d/report-draft.txt"
	printf 'server_name example;\n' > "$d/site.conf"
	printf 'ssl on;\n' > "$d/ssl.conf"
	printf 'port=8000\n' > "$d/config/app.conf"
	printf 'port=8080\n' > "$d/new/app.conf"
}

# "Ką išmokai" list: command<TAB>short description.
mission_learned() {
	printf '%s\t%s\n' \
		"mv draft.txt final.txt" "pervadina" \
		"mv final.txt docs/" "perkelia į aplanką" \
		"mv a.conf b.conf enabled/" "perkelia kelis failus" \
		"mv -i new/app.conf config/" "paklausia, ar perrašyti"
}

t1_text() {
	lc_say "Ataskaita report-draft.txt baigta. Vadovas prašo ją vadinti report-final.txt."
	lc_goal "Pervadink report-draft.txt į report-final.txt."
}
t1_check() {
	local s=$LC_SANDBOX
	lc_used mv || return; [ ! -e "$s/report-draft.txt" ] && [ -f "$s/report-final.txt" ]
}
t1_hint="UmVpa2lhIG5hdWRvdGkga29tYW5kxIUgbXYu"
t1_solution="bXYgcmVwb3J0LWRyYWZ0LnR4dCByZXBvcnQtZmluYWwudHh0"
t1_done="Failas pervadintas, senu vardu jo nebėra."

t2_text() {
	lc_say "Baigtos ataskaitos laikomos aplanke docs."
	lc_goal "Perkelk report-final.txt į aplanką docs."
}
t2_check() {
	local s=$LC_SANDBOX
	lc_used mv || return; [ -f "$s/docs/report-final.txt" ] && [ ! -e "$s/report-final.txt" ]
}
t2_hint="UmVpa2lhIHBhc2t1dGluaXUgbnVyb2R5dGkgYXBsYW5rxIUgZG9jcy8u"
t2_solution="bXYgcmVwb3J0LWZpbmFsLnR4dCBkb2NzLw=="
t2_done="Ataskaita dabar aplanke docs."

t3_text() {
	lc_say "Svetainės nustatymai site.conf ir ssl.conf turi būti aplanke enabled."
	lc_goal "Perkelk abu failus į enabled viena komanda."
}
t3_check() {
	local s=$LC_SANDBOX
	lc_used mv || return; [ -f "$s/enabled/site.conf" ] && [ -f "$s/enabled/ssl.conf" ]
}
t3_hint="UmVpa2lhIHBhc2t1dGluaXUgbnVyb2R5dGkgYXBsYW5rxIUgZW5hYmxlZC8u"
t3_solution="bXYgc2l0ZS5jb25mIHNzbC5jb25mIGVuYWJsZWQv"
t3_done="Abu failai perkelti."

t4_text() {
	lc_say "Kolega atsiuntė naują new/app.conf. Aplanke config jau yra app.conf, todėl komanda turi paklausti, ar perrašyti."
	lc_goal "Perkelk new/app.conf į config taip, kad komanda paklaustų."
}
t4_check() {
	local s=$LC_SANDBOX
	lc_used mv i
}
t4_hint="UmVpa2lhIG5hdWRvdGkgcGFyaW5rdMSvIC1pLg=="
t4_solution="bXYgLWkgbmV3L2FwcC5jb25mIGNvbmZpZy8="
t4_done="Komanda paklausė, ar perrašyti failą."
