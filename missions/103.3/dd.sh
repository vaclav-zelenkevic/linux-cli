# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111  # variables are read by lib/shell.sh; Lithuanian quotes are intentional
# Mission "dd" (LPIC-1 103.3). Student-facing text is Lithuanian; all names are English.
# Options and situations: agy research 2026-12-02, only options used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# A hint is one short sentence naming what is needed, e.g. „Reikia naudoti parinktį -p.“ -- never the full command.
MISSION_TITLE="Komanda dd"
MISSION_TASKS=3
MISSION_VERSION=1
MISSION_ORDER=130

# Time helper for the sandbox: a touch -t stamp N days ago (works with GNU and uutils touch).
_days_ago() { printf '%(%Y%m%d%H%M)T' $(($(printf '%(%s)T' -1) - $1 * 86400)); }

# Sandbox: $1 -- sandbox folder (~/practice/dd), $2 -- state folder.
mission_setup() {
	local d=$1
	mkdir -p "$d/backup"
	head -c 1048576 /dev/urandom > "$d/disk.img"
}

# "Ką išmokai" list: command<TAB>short description.
mission_learned() {
	printf '%s\t%s\n' \
		"dd if=/dev/zero of=test.bin bs=1M count=10" "10 MB failas iš nulių" \
		"dd if=disk.img of=backup/disk.img" "tiksli atvaizdo kopija" \
		"dd if=disk.img of=mbr.bin bs=512 count=1" "pirmi 512 baitų (įkrovos sritis)"
}

t1_text() {
	lc_say "Programuotojas tikrina, ar svetainė priima didelius failus. Jam reikia lygiai 10 MB testinio failo test.bin, užpildyto nuliais."
	lc_goal "Sukurk 10 MB failą test.bin iš /dev/zero."
}
t1_check() {
	local s=$LC_SANDBOX
	lc_used dd || return; [ -f "$s/test.bin" ] && [ "$(stat -c %s "$s/test.bin")" -eq 10485760 ]
}
t1_hint="UmVpa2lhIG5hdWRvdGkgYnM9MU0gaXIgY291bnQ9MTAu"
t1_solution="ZGQgaWY9L2Rldi96ZXJvIG9mPXRlc3QuYmluIGJzPTFNIGNvdW50PTEw"
t1_done="Testinis failas paruoštas: lygiai 10 MB."

t2_text() {
	lc_say "Prieš bandymus reikia disko atvaizdo disk.img kopijos aplanke backup."
	lc_goal "Nukopijuok disk.img į backup/disk.img komanda dd."
}
t2_check() {
	local s=$LC_SANDBOX
	lc_used dd || return; cmp -s "$s/disk.img" "$s/backup/disk.img"
}
t2_hint="UmVpa2lhIG5hdWRvdGkgaWY9IGlyIG9mPS4="
t2_solution="ZGQgaWY9ZGlzay5pbWcgb2Y9YmFja3VwL2Rpc2suaW1n"
t2_done="Atvaizdo kopija tiksliai tokia pati."

t3_text() {
	lc_say "Disko pradžioje, pirmuose 512 baitų, yra įkrovos sritis. Vadovas prašo ją išsaugoti atskirai faile mbr.bin."
	lc_goal "Nukopijuok tik pirmus 512 baitų iš disk.img į mbr.bin."
}
t3_check() {
	local s=$LC_SANDBOX
	lc_used dd || return; [ -f "$s/mbr.bin" ] && [ "$(stat -c %s "$s/mbr.bin")" -eq 512 ] && cmp -s -n 512 "$s/disk.img" "$s/mbr.bin"
}
t3_hint="UmVpa2lhIG5hdWRvdGkgYnM9NTEyIGlyIGNvdW50PTEu"
t3_solution="ZGQgaWY9ZGlzay5pbWcgb2Y9bWJyLmJpbiBicz01MTIgY291bnQ9MQ=="
t3_done="Įkrovos srities kopija išsaugota."
