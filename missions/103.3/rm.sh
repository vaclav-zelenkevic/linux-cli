# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111  # variables are read by lib/shell.sh; Lithuanian quotes are intentional
# Mission "rm" (LPIC-1 103.3). Student-facing text is Lithuanian; all names are English.
# Options and situations: agy research 2026-12-02, only options used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# A hint is one short sentence naming what is needed, e.g. „Reikia naudoti parinktį -p.“ -- never the full command.
MISSION_TITLE="Komanda rm"
MISSION_TASKS=5
MISSION_VERSION=2
MISSION_ORDER=70

# Time helper for the sandbox: a touch -t stamp N days ago (works with GNU and uutils touch).
_days_ago() { printf '%(%Y%m%d%H%M)T' $(($(printf '%(%s)T' -1) - $1 * 86400)); }

# Sandbox: $1 -- sandbox folder (~/practice/rm), $2 -- state folder.
mission_setup() {
	local d=$1
	mkdir -p "$d/release-old/bin" "$d/cache/img"
	printf 'debug\n' > "$d/debug.tmp"
	printf 'test\n' > "$d/test1.log"
	printf 'test\n' > "$d/test2.log"
	printf 'v1\n' > "$d/release-old/README.md"
	printf 'app\n' > "$d/release-old/bin/app"
	head -c 4096 /dev/zero > "$d/cache/data.bin"
	head -c 2048 /dev/zero > "$d/cache/img/logo.png"
	chmod 444 "$d/cache/data.bin" "$d/cache/img/logo.png"
}

# "Ką išmokai" list: command<TAB>short description.
mission_learned() {
	printf '%s\t%s\n' \
		"rm debug.tmp" "pašalina failą" \
		"rm -f app.lock" "be klaidos, jei failo nėra" \
		"rm -i a.log b.log" "klausia prieš kiekvieną" \
		"rm -r release-old" "aplankas su turiniu" \
		"rm -rf cache" "be klausimų -- atsargiai!"
}

t1_text() {
	lc_say "Testai baigti. Liko laikinas failas debug.tmp."
	lc_goal "Pašalink failą debug.tmp."
}
t1_check() {
	local s=$LC_SANDBOX
	lc_used rm || return; [ ! -e "$s/debug.tmp" ]
}
t1_hint="UmVpa2lhIG5hdWRvdGkga29tYW5kxIUgcm0u"
t1_solution="cm0gZGVidWcudG1w"
t1_done="Failas pašalintas. Atkurti jo nebegalima."

t2_text() {
	lc_say "Skriptas po kiekvieno paleidimo šalina failą app.lock. Kartais šio failo jau nebūna, tada rm rodo klaidą ir skriptas sustoja."
	lc_goal "Pašalink failą app.lock taip, kad nebūtų klaidos, net jei failo nėra."
}
t2_check() {
	local s=$LC_SANDBOX
	lc_used rm f || return; [ "$LC_STATUS" -eq 0 ]
}
t2_hint="UmVpa2lhIG5hdWRvdGkgcGFyaW5rdMSvIC1mLg=="
t2_solution="cm0gLWYgYXBwLmxvY2s="
t2_done="Klaidos nėra, nors failo nebuvo."

t3_text() {
	lc_say "Reikia pašalinti test1.log ir test2.log. Kolega prašo, kad prieš kiekvieną failą būtų paklausta."
	lc_goal "Pašalink abu failus taip, kad komanda paklaustų prieš kiekvieną."
}
t3_check() {
	local s=$LC_SANDBOX
	lc_used rm i
}
t3_hint="UmVpa2lhIG5hdWRvdGkgcGFyaW5rdMSvIC1pLg=="
t3_solution="cm0gLWkgdGVzdDEubG9nIHRlc3QyLmxvZw=="
t3_done="Komanda paklausė prieš kiekvieną failą."

t4_text() {
	lc_say "Senas leidimas release-old nebereikalingas. Aplanke yra failų ir poaplankių."
	lc_goal "Pašalink release-old su visu turiniu."
}
t4_check() {
	local s=$LC_SANDBOX
	lc_used rm r || return; [ ! -d "$s/release-old" ]
}
t4_hint="UmVpa2lhIG5hdWRvdGkgcGFyaW5rdMSvIC1yLg=="
t4_solution="cm0gLXIgcmVsZWFzZS1vbGQ="
t4_done="Aplankas pašalintas su visu turiniu."

t5_text() {
	lc_say "Aplankas cache užima vietą. Kai kurie failai jame apsaugoti nuo rašymo, todėl komanda klausinėja. Vadovas prašo pašalinti viską be klausimų."
	lc_goal "Pašalink aplanką cache su visu turiniu taip, kad komanda nieko neklaustų."
}
t5_check() {
	local s=$LC_SANDBOX
	lc_used rm rf || return; [ ! -d "$s/cache" ]
}
t5_hint="UmVpa2lhIG5hdWRvdGkgcGFyaW5rdGlzIC1yIGlyIC1mLg=="
t5_solution="cm0gLXJmIGNhY2hl"
t5_done="Aplankas pašalintas."
