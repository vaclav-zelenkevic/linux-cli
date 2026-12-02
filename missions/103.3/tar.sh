# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111  # variables are read by lib/shell.sh; Lithuanian quotes are intentional
# Mission "tar" (LPIC-1 103.3). Student-facing text is Lithuanian; all names are English.
# Options and situations: agy research 2026-12-02, only options used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# A hint is one short sentence naming what is needed, e.g. „Reikia naudoti parinktį -p.“ -- never the full command.
MISSION_TITLE="Komanda tar"
MISSION_TASKS=5
MISSION_VERSION=2
MISSION_ORDER=120

# Time helper for the sandbox: a touch -t stamp N days ago (works with GNU and uutils touch).
_days_ago() { printf '%(%Y%m%d%H%M)T' $(($(printf '%(%s)T' -1) - $1 * 86400)); }

# Sandbox: $1 -- sandbox folder (~/practice/tar), $2 -- state folder.
mission_setup() {
	local d=$1
	mkdir -p "$d/nginx/sites" "$d/staging" "$d/docs" "$d/release/config" "$d/release/bin"
	printf 'worker_processes 1;\n' > "$d/nginx/nginx.conf"
	printf 'server_name example;\n' > "$d/nginx/sites/site.conf"
	for i in $(seq 1 200); do printf 'Dokumentacijos eilutė %d\n' "$i"; done > "$d/docs/manual.txt"
	printf 'port=9000\n' > "$d/release/config/server.conf"
	printf 'app\n' > "$d/release/bin/app"
	printf '# Release 2.0\n' > "$d/release/README.md"
	(cd "$d" && tar -cJf release.tar.xz release && rm -r release)
}

# "Ką išmokai" list: command<TAB>short description.
mission_learned() {
	printf '%s\t%s\n' \
		"tar -czf nginx.tar.gz nginx/" "glaudintas archyvas" \
		"tar -tf release.tar.xz" "turinys prieš išskleidžiant" \
		"tar -xf release.tar.xz" "išskleidžia čia" \
		"tar -xf release.tar.xz -C staging/" "išskleidžia į kitą aplanką" \
		"tar -cJf docs.tar.xz docs/" ".xz archyvas (mažesnis)"
}

t1_text() {
	lc_say "Prieš nginx atnaujinimą vyresnysis administratorius prašo viso aplanko nginx atsarginės kopijos viename glaudintame faile."
	lc_goal "Sudėk aplanką nginx į archyvą nginx-backup.tar.gz."
}
t1_check() {
	local s=$LC_SANDBOX
	lc_used tar || return; [ -f "$s/nginx-backup.tar.gz" ] && tar -tzf "$s/nginx-backup.tar.gz" 2> /dev/null | grep -q "nginx.conf"
}
t1_hint="UmVpa2lhIG5hdWRvdGkgcGFyaW5rdGlzIC1jemYu"
t1_solution="dGFyIC1jemYgbmdpbngtYmFja3VwLnRhci5neiBuZ2lueC8="
t1_done="Visa nginx konfigūracija viename faile."

t2_text() {
	lc_say "Tiekėjas atsiuntė release.tar.xz. Prieš išskleidžiant reikia pažiūrėti, kas jame yra."
	lc_goal "Peržiūrėk archyvo turinį ir įrašyk konfigūracijos failo vardą: answer VARDAS"
}
t2_check() {
	local s=$LC_SANDBOX
	lc_check_answer server.conf
}
t2_hint="UmVpa2lhIG5hdWRvdGkgcGFyaW5rdGlzIC10Zi4="
t2_solution="dGFyIC10ZiByZWxlYXNlLnRhci54eiAgKHRhZGE6IGFuc3dlciBWQVJEQVMp"
t2_done="Archyvas tvarkingas, galima išskleisti."

t3_text() {
	lc_say "Kolega nori pats peržiūrėti naujos versijos failus. Jis prašo išskleisti release.tar.xz čia pat, aplanke, kuriame esi."
	lc_goal "Išskleisk release.tar.xz į aplanką, kuriame esi."
}
t3_check() {
	local s=$LC_SANDBOX
	lc_used tar || return; [ -f "$s/release/config/server.conf" ]
}
t3_hint="UmVpa2lhIG5hdWRvdGkgcGFyaW5rdGlzIC14Zi4="
t3_solution="dGFyIC14ZiByZWxlYXNlLnRhci54eg=="
t3_done="Failai išskleisti į aplanką release."

t4_text() {
	lc_say "Naują versiją reikia išbandyti aplanke staging, kad nesugadintum veikiančios."
	lc_goal "Išskleisk release.tar.xz į aplanką staging."
}
t4_check() {
	local s=$LC_SANDBOX
	lc_used tar || return; [ -f "$s/staging/release/config/server.conf" ]
}
t4_hint="UmVpa2lhIG5hdWRvdGkgcGFyaW5rdGlzIC14ZiBpciAtQy4="
t4_solution="dGFyIC14ZiByZWxlYXNlLnRhci54eiAtQyBzdGFnaW5nLw=="
t4_done="Nauja versija aplanke staging."

t5_text() {
	lc_say "Dokumentaciją docs reikia išsiųsti klientui kuo mažesniu archyvu."
	lc_goal "Sudėk aplanką docs į archyvą docs.tar.xz."
}
t5_check() {
	local s=$LC_SANDBOX
	lc_used tar || return; [ -f "$s/docs.tar.xz" ] && xz -t "$s/docs.tar.xz" 2> /dev/null
}
t5_hint="UmVpa2lhIG5hdWRvdGkgcGFyaW5rdGlzIC1jSmYu"
t5_solution="dGFyIC1jSmYgZG9jcy50YXIueHogZG9jcy8="
t5_done="Archyvas mažesnis nei su gzip."
