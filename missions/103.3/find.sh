# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111  # variables are read by lib/shell.sh; Lithuanian quotes are intentional
# Mission "find" (LPIC-1 103.3). Student-facing text is Lithuanian; all names are English.
# Options and situations: agy research 2026-12-02, only options used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# A hint is one short sentence naming what is needed, e.g. „Reikia naudoti parinktį -p.“ -- never the full command.
MISSION_TITLE="Komanda find"
MISSION_TASKS=8
MISSION_VERSION=1
MISSION_ORDER=90

# Time helper for the sandbox: a touch -t stamp N days ago (works with GNU and uutils touch).
_days_ago() { printf '%(%Y%m%d%H%M)T' $(($(printf '%(%s)T' -1) - $1 * 86400)); }

# Sandbox: $1 -- sandbox folder (~/practice/find), $2 -- state folder.
mission_setup() {
	local d=$1
	mkdir -p "$d/srv/nginx/sites" "$d/srv/app" "$d/srv/tmp" "$d/srv/backup" "$d/srv/logs" "$d/srv/docs" "$d/conf-backup"
	printf 'worker_processes 1;\n' > "$d/srv/nginx/nginx.conf"
	printf 'server_name example;\n' > "$d/srv/nginx/sites/site.conf"
	printf 'port=8080\n' > "$d/srv/app/app.conf"
	printf 'x\n' > "$d/srv/tmp/a.tmp"
	printf 'x\n' > "$d/srv/tmp/b.tmp"
	printf '# README\n' > "$d/srv/docs/README.md"
	truncate -s 150M "$d/srv/backup/db.sql"
	printf 'x\n' > "$d/srv/logs/app-2026-10.log"
	printf 'x\n' > "$d/srv/logs/error.log"
	printf 'x\n' > "$d/srv/logs/app.log"
	touch -t "$(_days_ago 40)" "$d/srv/logs/app-2026-10.log"
	touch -t "$(_days_ago 3)" "$d/srv/logs/error.log"
}

# "Ką išmokai" list: command<TAB>short description.
mission_learned() {
	printf '%s\t%s\n' \
		"find srv -name \"site.conf\"" "kur yra failas" \
		"find srv -name \"*.conf\"" "visi .conf, ir poaplankiuose" \
		"find srv -type d" "tik aplankai" \
		"find srv -size +100M" "didesni nei 100 MB" \
		"find logs -mtime +30" "senesni nei 30 parų" \
		"find logs -mtime -1" "keisti per parą" \
		"find tmp -name \"*.tmp\" -delete" "pašalina rastus" \
		"find srv -name \"*.conf\" -exec cp {} dir/ \\;" "komanda kiekvienam rastam"
}

t1_text() {
	lc_say "Naujas kolega ieško failo site.conf. Jis kažkur aplanke srv, bet nežinoma, kuriame poaplankyje."
	lc_goal "Rask failą ir įrašyk aplanką, kuriame jis yra: answer APLANKAS"
}
t1_check() {
	local s=$LC_SANDBOX
	lc_check_answer_folder sites
}
t1_hint="UmVpa2lhIG5hdWRvdGkgc8SFbHlnxIUgLW5hbWUu"
t1_solution="ZmluZCBzcnYgLW5hbWUgInNpdGUuY29uZiIgICh0YWRhOiBhbnN3ZXIgQVBMQU5LQVMp"
t1_done="Failas yra aplanke srv/nginx/sites."

t2_text() {
	lc_say "Vadovas klausia, kiek .conf failų yra aplanke srv kartu su visais poaplankiais."
	lc_goal "Rask juos ir įrašyk skaičių: answer SKAIČIUS"
}
t2_check() {
	local s=$LC_SANDBOX
	lc_check_answer 3
}
t2_hint="UmVpa2lhIG5hdWRvdGkgLW5hbWUgIiouY29uZiIu"
t2_solution="ZmluZCBzcnYgLW5hbWUgIiouY29uZiIgICh0YWRhOiBhbnN3ZXIgU0tBScSMSVVTKQ=="
t2_done="Rasti trys .conf failai."

t3_text() {
	lc_say "Rengiama dokumentacija. Reikia tik aplanko srv poaplankių sąrašo, be failų."
	lc_goal "Parodyk tik aplankus, esančius aplanke srv."
}
t3_check() {
	local s=$LC_SANDBOX
	lc_used find || return; lc_line_has "-type d"
}
t3_hint="UmVpa2lhIG5hdWRvdGkgc8SFbHlnxIUgLXR5cGUgZC4="
t3_solution="ZmluZCBzcnYgLXR5cGUgZA=="
t3_done="Matai visą aplankų struktūrą."

t4_text() {
	lc_say "Diske mažai vietos. Vadovas klausia, kuris failas aplanke srv didesnis nei 100 MB."
	lc_goal "Rask jį ir įrašyk failo vardą: answer VARDAS"
}
t4_check() {
	local s=$LC_SANDBOX
	lc_check_answer db.sql
}
t4_hint="UmVpa2lhIG5hdWRvdGkgc8SFbHlnxIUgLXNpemUgKzEwME0u"
t4_solution="ZmluZCBzcnYgLXR5cGUgZiAtc2l6ZSArMTAwTSAgKHRhZGE6IGFuc3dlciBWQVJEQVMp"
t4_done="Šį failą verta perkelti į kitą diską."

t5_text() {
	lc_say "Žurnalai, senesni nei 30 dienų, perkeliami į archyvą. Vadovas klausia, kuris žurnalas aplanke srv/logs toks senas."
	lc_goal "Rask jį ir įrašyk failo vardą: answer VARDAS"
}
t5_check() {
	local s=$LC_SANDBOX
	lc_check_answer app-2026-10.log
}
t5_hint="UmVpa2lhIG5hdWRvdGkgc8SFbHlnxIUgLW10aW1lICszMC4="
t5_solution="ZmluZCBzcnYvbG9ncyAtbXRpbWUgKzMwICAodGFkYTogYW5zd2VyIFZBUkRBUyk="
t5_done="Šį žurnalą galima archyvuoti."

t6_text() {
	lc_say "Svetainė sutriko prieš valandą. Vadovas klausia, kuris žurnalas aplanke srv/logs keistas per paskutinę parą."
	lc_goal "Rask jį ir įrašyk failo vardą: answer VARDAS"
}
t6_check() {
	local s=$LC_SANDBOX
	lc_check_answer app.log
}
t6_hint="UmVpa2lhIG5hdWRvdGkgc8SFbHlnxIUgLW10aW1lIC0xLg=="
t6_solution="ZmluZCBzcnYvbG9ncyAtbXRpbWUgLTEgICh0YWRhOiBhbnN3ZXIgVkFSREFTKQ=="
t6_done="Dabar žinai, kurį žurnalą tikrinti."

t7_text() {
	lc_say "Aplanke srv/tmp liko laikini .tmp failai. Kitų failų liesti negalima."
	lc_goal "Pirmiausia pažiūrėk, ką rasi, tada pašalink .tmp failus aplanke srv/tmp viena find komanda."
}
t7_check() {
	local s=$LC_SANDBOX
	lc_used find || return; { lc_line_has "-delete" || lc_line_has "-exec"; } && ! compgen -G "$s/srv/tmp/*.tmp" > /dev/null
}
t7_hint="UmVpa2lhIG5hdWRvdGkgdmVpa3NtxIUgLWRlbGV0ZS4="
t7_solution="ZmluZCBzcnYvdG1wIC1uYW1lICIqLnRtcCIgLWRlbGV0ZQ=="
t7_done="Laikini failai pašalinti."

t8_text() {
	lc_say "Prieš atnaujinimą reikia surinkti visus .conf failus iš srv į vieną aplanką conf-backup."
	lc_goal "Nukopijuok visus .conf failus iš srv į conf-backup viena find komanda."
}
t8_check() {
	local s=$LC_SANDBOX
	lc_used find || return; lc_line_has "-exec" && [ "$(compgen -G "$s/conf-backup/*.conf" | wc -l)" -eq 3 ]
}
t8_hint="UmVpa2lhIG5hdWRvdGkgdmVpa3NtxIUgLWV4ZWMu"
t8_solution="ZmluZCBzcnYgLW5hbWUgIiouY29uZiIgLWV4ZWMgY3Age30gY29uZi1iYWNrdXAvIFw7"
t8_done="Visi trys .conf failai vienoje vietoje."
