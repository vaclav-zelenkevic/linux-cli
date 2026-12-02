# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111  # variables are read by lib/shell.sh; Lithuanian quotes are intentional
# Mission "touch" (LPIC-1 103.3). Student-facing text is Lithuanian; all names are English.
# Options and situations: agy research 2026-12-02, only options used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# A hint is one short sentence naming what is needed, e.g. „Reikia naudoti parinktį -p.“ -- never the full command.
MISSION_TITLE="Komanda touch"
MISSION_TASKS=3
MISSION_VERSION=1
MISSION_ORDER=30

# Time helper for the sandbox: a touch -t stamp N days ago (works with GNU and uutils touch).
_days_ago() { printf '%(%Y%m%d%H%M)T' $(($(printf '%(%s)T' -1) - $1 * 86400)); }

# Sandbox: $1 -- sandbox folder (~/practice/touch), $2 -- state folder.
mission_setup() {
	local d=$1
	mkdir -p "$d/app/logs"
	printf 'worker_processes 1;\n' > "$d/app/nginx.conf"
	touch -t "$(_days_ago 30)" "$d/app/nginx.conf"
}

# "Ką išmokai" list: command<TAB>short description.
mission_learned() {
	printf '%s\t%s\n' \
		"touch app.log" "sukuria tuščią failą" \
		"touch a.log b.log" "keli failai iš karto" \
		"touch nginx.conf" "atnaujina failo laiką"
}

t1_text() {
	lc_say "Programa nepasileidžia: jai reikia žurnalo failo app/logs/app.log, o pati jo nesukuria."
	lc_goal "Sukurk tuščią failą app/logs/app.log."
}
t1_check() {
	local s=$LC_SANDBOX
	lc_used touch || return; [ -f "$s/app/logs/app.log" ]
}
t1_hint="UmVpa2lhIG5hdWRvdGkga29tYW5kxIUgdG91Y2gu"
t1_solution="dG91Y2ggYXBwL2xvZ3MvYXBwLmxvZw=="
t1_done="Failas yra, programa gali rašyti žurnalą."

t2_text() {
	lc_say "Programuotojas prašo dar dviejų tuščių failų: app/logs/error.log ir app/logs/access.log."
	lc_goal "Sukurk abu failus viena komanda."
}
t2_check() {
	local s=$LC_SANDBOX
	lc_used touch || return; [ -f "$s/app/logs/error.log" ] && [ -f "$s/app/logs/access.log" ]
}
t2_hint="UmVpa2lhIHBhcmHFoXl0aSBhYnUgZmFpbMWzIGtlbGl1cy4="
t2_solution="dG91Y2ggYXBwL2xvZ3MvZXJyb3IubG9nIGFwcC9sb2dzL2FjY2Vzcy5sb2c="
t2_done="Abu failai sukurti."

t3_text() {
	lc_say "Stebėjimo sistema mano, kad failas app/nginx.conf pasenęs, nes jo data sena. Vadovas prašo nustatyti dabartinį laiką, turinio nekeičiant."
	lc_goal "Atnaujink failo app/nginx.conf laiką."
}
t3_check() {
	local s=$LC_SANDBOX
	lc_used touch || return; (( $(printf '%(%s)T' -1) - $(stat -c %Y "$s/app/nginx.conf") < 600 ))
}
t3_hint="UmVpa2lhIG5hdWRvdGkga29tYW5kxIUgdG91Y2gu"
t3_solution="dG91Y2ggYXBwL25naW54LmNvbmY="
t3_done="Failo data dabar šiandienos, turinys nepasikeitė."
