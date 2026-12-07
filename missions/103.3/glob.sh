# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111  # variables are read by lib/shell.sh; Lithuanian quotes are intentional
# Mission "glob" (LPIC-1 103.3). Student-facing text is Lithuanian; all names are English.
# Options and situations: agy research 2026-12-02, only options used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# A hint is one short sentence naming what is needed, e.g. „Reikia naudoti parinktį -p.“ -- never the full command.
MISSION_TITLE="Failų vardų šablonai"
MISSION_TASKS=8
MISSION_VERSION=1
MISSION_ORDER=80

# Time helper for the sandbox: a touch -t stamp N days ago (works with GNU and uutils touch).
_days_ago() { printf '%(%Y%m%d%H%M)T' $(($(printf '%(%s)T' -1) - $1 * 86400)); }

# Sandbox: $1 -- sandbox folder (~/practice/glob), $2 -- state folder.
mission_setup() {
	local d=$1
	mkdir -p "$d/incoming" "$d/archive" "$d/logs" "$d/servers" "$d/backup" "$d/work"
	for f in app1.log app2.log app10.log error.log notes.txt; do printf 'x\n' > "$d/incoming/$f"; done
	for n in 01 02 03 04 05 06 07 08 09 10 11; do printf 'x\n' > "$d/logs/app-2026-12-$n.log"; done
	for n in 1 2 3 4 10; do printf 'listen 80;\n' > "$d/servers/web$n.conf"; done
	for f in a.tmp b.tmp c.tmp keep.txt; do printf 'x\n' > "$d/work/$f"; done
}

# "Ką išmokai" list: command<TAB>short description.
mission_learned() {
	printf '%s\t%s\n' \
		"ls *.log" "visi .log failai" \
		"ls app-0?.log" "lygiai vienas ženklas" \
		"cp web[1-3].conf backup/" "vienas ženklas iš intervalo" \
		"ls web[!1].conf" "išskyrus nurodytą" \
		"cp web4.conf{,.bak}" "kopija .bak, vardas -- vieną kartą" \
		"mkdir -p env/{dev,prod}" "keli aplankai viena komanda" \
		"rm work/*.tmp" "pirmiausia ls, tada rm"
}

t1_text() {
	lc_say "Vadovas prašo sąrašo: kokie .log failai yra aplanke incoming? Kiti failai jo nedomina."
	lc_goal "Parodyk tik aplanko incoming .log failus."
}
t1_check() {
	local s=$LC_SANDBOX
	lc_used ls || return; lc_line_has "*"
}
t1_hint="UmVpa2lhIG5hdWRvdGkgxaFhYmxvbsSFICoubG9nLg=="
t1_solution="bHMgaW5jb21pbmcvKi5sb2c="
t1_done="Matai tik .log failus."

t2_text() {
	lc_say "Visus .log failus iš aplanko incoming reikia perkelti į archive."
	lc_goal "Perkelk juos viena komanda."
}
t2_check() {
	local s=$LC_SANDBOX
	lc_used mv || return; lc_line_has "*" && ! compgen -G "$s/incoming/*.log" > /dev/null && [ -f "$s/archive/error.log" ]
}
t2_hint="UmVpa2lhIG5hdWRvdGkgbXYgc3UgxaFhYmxvbnUgKi5sb2cu"
t2_solution="bXYgaW5jb21pbmcvKi5sb2cgYXJjaGl2ZS8="
t2_done="Visi .log failai archyve, notes.txt liko vietoje."

t3_text() {
	lc_say "Kolega prašo pirmųjų devynių gruodžio dienų žurnalų: nuo app-2026-12-01.log iki app-2026-12-09.log. 10 ir 11 dienos nereikia."
	lc_goal "Parodyk aplanke logs tik tuos devynis žurnalus viena komanda."
}
t3_check() {
	local s=$LC_SANDBOX
	lc_used ls || return; lc_line_has "?" || lc_line_has "["
}
t3_hint="UmVpa2lhIG5hdWRvdGkga2xhdXN0dWvEhSA/Lg=="
t3_solution="bHMgbG9ncy9hcHAtMjAyNi0xMi0wPy5sb2c="
t3_done="Matai tik devynis žurnalus."

t4_text() {
	lc_say "Į atsarginį aplanką reikia nukopijuoti tik serverių web1, web2 ir web3 nustatymus. web4 ir web10 nereikia."
	lc_goal "Nukopijuok servers/web1.conf, web2.conf ir web3.conf į backup viena komanda."
}
t4_check() {
	local s=$LC_SANDBOX
	lc_used cp || return; lc_line_has "[" || return 1
	[ -f "$s/backup/web1.conf" ] && [ -f "$s/backup/web2.conf" ] && [ -f "$s/backup/web3.conf" ] || return 1
	# Check what the sources expand to, not whether backup/ is clean: files left there by an
	# earlier wrong attempt (e.g. cp servers/web* backup/) must not block the right command.
	local -a words; local w f got=""
	read -ra words <<< "$LC_LINE"
	for w in "${words[@]:1}"; do
		[[ $w == -* ]] && continue
		while IFS= read -r f; do
			[[ ${f##*/} == web*.conf ]] && got+="${f##*/} "
		done < <(compgen -G "$w")
	done
	[ "$got" = "web1.conf web2.conf web3.conf " ]
}
t4_hint="UmVpa2lhIG5hdWRvdGkgbGF1xb50aW5pdXMgc2tsaWF1c3R1cyBbMS0zXS4="
t4_solution="Y3Agc2VydmVycy93ZWJbMS0zXS5jb25mIGJhY2t1cC8="
t4_done="Aplanke backup tik trys failai."

t5_text() {
	lc_say "Serveris web1 išjungiamas. Kolegai reikia kitų serverių failų web2.conf, web3.conf ir web4.conf sąrašo."
	lc_goal "Parodyk aplanke servers visus web?.conf failus, išskyrus web1.conf, viena komanda."
}
t5_check() {
	local s=$LC_SANDBOX
	lc_used ls || return; lc_line_has "[!"
}
t5_hint="UmVpa2lhIG5hdWRvdGkgWyExXS4="
t5_solution="bHMgc2VydmVycy93ZWJbITFdLmNvbmY="
t5_done="Matai web2, web3 ir web4."

t6_text() {
	lc_say "Prieš keisdamas servers/web4.conf, padaryk jo kopiją web4.conf.bak."
	lc_goal "Padaryk kopiją servers/web4.conf.bak, failo kelią rašydamas tik vieną kartą."
}
t6_check() {
	local s=$LC_SANDBOX
	lc_used cp || return; lc_line_has "{" && [ -f "$s/servers/web4.conf.bak" ]
}
t6_hint="UmVpa2lhIG5hdWRvdGkgeywuYmFrfS4="
t6_solution="Y3Agc2VydmVycy93ZWI0LmNvbmZ7LC5iYWt9"
t6_done="Kopija sukurta."

t7_text() {
	lc_say "Programai reikia trijų aplinkų aplankų: env/dev, env/stage ir env/prod."
	lc_goal "Sukurk visus tris viena komanda, žodį env rašydamas tik vieną kartą."
}
t7_check() {
	local s=$LC_SANDBOX
	lc_used mkdir || return; lc_line_has "{" && [ -d "$s/env/dev" ] && [ -d "$s/env/stage" ] && [ -d "$s/env/prod" ]
}
t7_hint="UmVpa2lhIG5hdWRvdGkgcmllc3Rpbml1cyBza2xpYXVzdHVzIHt9Lg=="
t7_solution="bWtkaXIgLXAgZW52L3tkZXYsc3RhZ2UscHJvZH0="
t7_done="Sukurti trys aplankai."

t8_text() {
	lc_say "Aplanke work reikia pašalinti visus laikinus .tmp failus. Failą keep.txt būtina palikti."
	lc_goal "Pašalink visus .tmp failus aplanke work viena komanda."
}
t8_check() {
	local s=$LC_SANDBOX
	lc_used rm || return; lc_line_has "*" && ! compgen -G "$s/work/*.tmp" > /dev/null && [ -f "$s/work/keep.txt" ]
}
t8_hint="UmVpa2lhIG5hdWRvdGkgcm0gc3UgxaFhYmxvbnUgKi50bXAu"
t8_solution="cm0gd29yay8qLnRtcA=="
t8_done="Laikini failai pašalinti, keep.txt liko."
