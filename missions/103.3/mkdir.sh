# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111  # variables are read by lib/shell.sh; Lithuanian quotes are intentional
# Mission "mkdir" (LPIC-1 103.3). Student-facing text is Lithuanian; all names are English.
# Options and situations: agy research 2026-12-02, only options used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# A hint is one short sentence naming what is needed, e.g. „Reikia naudoti parinktį -p.“ -- never the full command.
MISSION_TITLE="Komanda mkdir"
MISSION_TASKS=3
MISSION_VERSION=1
MISSION_ORDER=20

# Time helper for the sandbox: a touch -t stamp N days ago (works with GNU and uutils touch).
_days_ago() { printf '%(%Y%m%d%H%M)T' $(($(printf '%(%s)T' -1) - $1 * 86400)); }

# Sandbox: $1 -- sandbox folder (~/practice/mkdir), $2 -- state folder.
mission_setup() {
	local d=$1
	mkdir -p "$d"
}

# "Ką išmokai" list: command<TAB>short description.
mission_learned() {
	printf '%s\t%s\n' \
		"mkdir backup" "sukuria aplanką" \
		"mkdir dev test prod" "keli aplankai iš karto" \
		"mkdir -p app/config" "visas kelias, net jei app nėra"
}

t1_text() {
	lc_say "Komanda pradeda naują projektą. Vadovas prašo aplanko atsarginėms kopijoms."
	lc_goal "Sukurk aplanką backup."
}
t1_check() {
	local s=$LC_SANDBOX
	lc_used mkdir || return; [ -d "$s/backup" ]
}
t1_hint="UmVpa2lhIG5hdWRvdGkga29tYW5kxIUgbWtkaXIu"
t1_solution="bWtkaXIgYmFja3Vw"
t1_done="Aplankas backup sukurtas."

t2_text() {
	lc_say "Testuotojams reikia trijų aplankų: dev, test ir prod."
	lc_goal "Sukurk visus tris aplankus viena komanda."
}
t2_check() {
	local s=$LC_SANDBOX
	lc_used mkdir || return; [ -d "$s/dev" ] && [ -d "$s/test" ] && [ -d "$s/prod" ]
}
t2_hint="UmVpa2lhIHBhcmHFoXl0aSB2aXN1cyB0cmlzIHZhcmR1cy4="
t2_solution="bWtkaXIgZGV2IHRlc3QgcHJvZA=="
t2_done="Trys aplankai sukurti viena komanda."

t3_text() {
	lc_say "Naujai programai reikia aplankų app/config ir app/logs. Aplanko app dar nėra."
	lc_goal "Sukurk app/config ir app/logs viena komanda."
}
t3_check() {
	local s=$LC_SANDBOX
	lc_used mkdir p || return; [ -d "$s/app/config" ] && [ -d "$s/app/logs" ]
}
t3_hint="UmVpa2lhIG5hdWRvdGkgcGFyaW5rdMSvIC1wLg=="
t3_solution="bWtkaXIgLXAgYXBwL2NvbmZpZyBhcHAvbG9ncw=="
t3_done="Sukurta visa struktūra kartu su aplanku app."
