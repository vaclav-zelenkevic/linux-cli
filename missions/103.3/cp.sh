# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111  # variables are read by lib/shell.sh; Lithuanian quotes are intentional
# Mission "cp" (LPIC-1 103.3). Student-facing text is Lithuanian; all names are English.
# Options and situations: agy research 2026-12-02, only options used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# A hint is one short sentence naming what is needed, e.g. „Reikia naudoti parinktį -p.“ -- never the full command.
MISSION_TITLE="Komanda cp"
MISSION_TASKS=5
MISSION_VERSION=1
MISSION_ORDER=50

# Time helper for the sandbox: a touch -t stamp N days ago (works with GNU and uutils touch).
_days_ago() { printf '%(%Y%m%d%H%M)T' $(($(printf '%(%s)T' -1) - $1 * 86400)); }

# Sandbox: $1 -- sandbox folder (~/practice/cp), $2 -- state folder.
mission_setup() {
	local d=$1
	mkdir -p "$d/config" "$d/site/css" "$d/backup"
	printf 'worker_processes 1;\n' > "$d/config/nginx.conf"
	printf 'port=8080\n' > "$d/config/app.conf"
	printf 'port=8000\n' > "$d/backup/app.conf"
	printf '<h1>Įmonė</h1>\n' > "$d/site/index.html"
	printf 'body { margin: 0; }\n' > "$d/site/css/style.css"
	touch -t "$(_days_ago 20)" "$d/site/index.html" "$d/site/css/style.css" "$d/site/css" "$d/site"
}

# "Ką išmokai" list: command<TAB>short description.
mission_learned() {
	printf '%s\t%s\n' \
		"cp nginx.conf nginx.conf.bak" "atsarginė kopija" \
		"cp app.conf backup/" "kopija į aplanką" \
		"cp -r site site-test" "aplankas su turiniu" \
		"cp -a site site-old" "tos pačios datos" \
		"cp -i app.conf backup/" "paklausia, ar perrašyti"
}

t1_text() {
	lc_say "Prieš keisdamas nginx nustatymus, vyresnysis administratorius visada daro atsarginę kopiją."
	lc_goal "Padaryk failo config/nginx.conf kopiją config/nginx.conf.bak."
}
t1_check() {
	local s=$LC_SANDBOX
	lc_used cp || return; cmp -s "$s/config/nginx.conf" "$s/config/nginx.conf.bak"
}
t1_hint="UmVpa2lhIG5hdWRvdGkga29tYW5kxIUgY3Au"
t1_solution="Y3AgY29uZmlnL25naW54LmNvbmYgY29uZmlnL25naW54LmNvbmYuYmFr"
t1_done="Kopija yra: jei kas nepavyks, grąžinsi seną failą."

t2_text() {
	lc_say "Kolegai reikia naujausio failo config/app.conf kopijos aplanke backup. Ten guli sena versija, kurią galima perrašyti."
	lc_goal "Nukopijuok config/app.conf į aplanką backup."
}
t2_check() {
	local s=$LC_SANDBOX
	lc_used cp || return; cmp -s "$s/config/app.conf" "$s/backup/app.conf"
}
t2_hint="UmVpa2lhIHBhc2t1dGluaXUgbnVyb2R5dGkgYXBsYW5rxIUgYmFja3VwLy4="
t2_solution="Y3AgY29uZmlnL2FwcC5jb25mIGJhY2t1cC8="
t2_done="Aplanke backup dabar nauja versija."

t3_text() {
	lc_say "Dizaineris prašo svetainės kopijos bandymams. Aplanke site yra failų ir poaplankių."
	lc_goal "Nukopijuok visą aplanką site į site-test."
}
t3_check() {
	local s=$LC_SANDBOX
	lc_used cp r || return; [ -e "$s/site-test" ]
}
t3_hint="UmVpa2lhIG5hdWRvdGkgcGFyaW5rdMSvIC1yLg=="
t3_solution="Y3AgLXIgc2l0ZSBzaXRlLXRlc3Q="
t3_done="Kopijoje yra visi failai ir poaplankiai."

t4_text() {
	lc_say "Prieš atnaujinimą vadovas prašo svetainės kopijos backup/site-old. Failų datos turi likti tos pačios, kad matytųsi, kada jie iš tikrųjų keisti."
	lc_goal "Nukopijuok aplanką site į backup/site-old su tomis pačiomis datomis."
}
t4_check() {
	local s=$LC_SANDBOX
	lc_used cp a || return; [ -e "$s/backup/site-old" ]
}
t4_hint="UmVpa2lhIG5hdWRvdGkgcGFyaW5rdMSvIC1hLg=="
t4_solution="Y3AgLWEgc2l0ZSBiYWNrdXAvc2l0ZS1vbGQ="
t4_done="Kopijos datos tos pačios kaip originalo."

t5_text() {
	lc_say "Failą config/app.conf reikia dar kartą nukopijuoti į backup, bet ten jau yra failas tuo pačiu vardu. Kolega prašo, kad komanda paklaustų, ar perrašyti."
	lc_goal "Nukopijuok config/app.conf į backup taip, kad komanda paklaustų. Atsakymą pasirink pats."
}
t5_check() {
	local s=$LC_SANDBOX
	lc_used cp i
}
t5_hint="UmVpa2lhIG5hdWRvdGkgcGFyaW5rdMSvIC1pLg=="
t5_solution="Y3AgLWkgY29uZmlnL2FwcC5jb25mIGJhY2t1cC8="
t5_done="Komanda paklausė, todėl failas nebus perrašytas netyčia."
