# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111  # variables are read by lib/shell.sh; Lithuanian quotes are intentional
# Mission "input" (LPIC-1 103.4): < and here-document. Student-facing text is Lithuanian; all names are English.
# Forms and situations: agy research 2026-12-06 (two rounds), only forms used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# Checks look at the resulting files first and at the command line only where the file cannot show the form.
MISSION_TITLE="Įvestis iš failo: < ir <<EOF"
MISSION_TASKS=3
MISSION_VERSION=1
MISSION_ORDER=40

# Sandbox: $1 -- sandbox folder (~/practice/input), $2 -- state folder.
mission_setup() {
	local d=$1
	printf 'host=db01\r\nport=5432\r\nuser=shop\r\n' > "$d/windows.txt"
	printf 'anna\njonas\npetras\nruta\ntomas\n' > "$d/users.txt"
}

mission_learned() {
	printf '%s\t%s\n' \
		"tr -d '\\r' < windows.txt > unix.txt" "failas kaip stdin" \
		"cat > app.conf <<EOF ... EOF" "failas iš kelių eilučių" \
		"wc -l < users.txt > count.txt" "tik skaičius, be failo vardo"
}

t1_text() {
	lc_say "Kolega atsiuntė failą windows.txt, sukurtą „Windows“ kompiuteryje. Eilučių gale yra nematomas ženklas \\r, todėl programa failo neperskaito."
	lc_goal "Pašalink ženklus \\r su komanda tr -d '\\r' ir išsaugok rezultatą faile unix.txt. Komanda tr failo vardo nepriima: failą jai reikia paduoti kaip įvestį."
}
t1_check() {
	local s=$LC_SANDBOX
	lc_line_has "tr " || return 2
	lc_line_has "<" && [ -s "$s/unix.txt" ] && ! grep -q $'\r' "$s/unix.txt" && [ "$(wc -l < "$s/unix.txt")" -eq 3 ]
}
t1_hint="RmFpbMSFIGtvbWFuZGFpIHRyIHBhZHVvayBzdSA8LCByZXp1bHRhdMSFIGnFoXNhdWdvayBzdSA+Lg=="
t1_solution="dHIgLWQgJ1xyJyA8IHdpbmRvd3MudHh0ID4gdW5peC50eHQ="
t1_done="Failas unix.txt be „Windows“ eilučių pabaigų."

t2_text() {
	lc_say "Reikia naujo konfigūracijos failo app.conf su dviem eilutėmis: port=8080 ir host=localhost. Redaktoriaus nenaudok: failą sukurk viena komanda, kaip daroma diegimo instrukcijose."
	lc_goal "Sukurk app.conf su cat ir <<EOF: įvesk abi eilutes, o pabaigoje -- EOF atskiroje eilutėje."
}
t2_check() {
	local s=$LC_SANDBOX
	lc_line_has "app.conf" || return 2
	lc_line_has "<<" || return 1
	grep -qx 'port=8080' "$s/app.conf" 2> /dev/null && grep -qx 'host=localhost' "$s/app.conf" && [ "$(wc -l < "$s/app.conf")" -eq 2 ]
}
t2_hint="UHJhZMSXayBjYXQgPiBhcHAuY29uZiA8PEVPRiwgdGFkYSBkdmkgZWlsdXTEl3MgaXIgRU9GLg=="
t2_solution="Y2F0ID4gYXBwLmNvbmYgPDxFT0YgICAoRW50ZXIsIHBvcnQ9ODA4MCwgRW50ZXIsIGhvc3Q9bG9jYWxob3N0LCBFbnRlciwgRU9GLCBFbnRlcik="
t2_done="Failas sukurtas be redaktoriaus."

t3_text() {
	lc_say "Scenarijui reikia žinoti, kiek vardų yra faile users.txt. Faile count.txt turi būti tik skaičius, be failo vardo."
	lc_goal "Suskaičiuok users.txt eilutes su wc -l ir įrašyk tik skaičių į count.txt."
}
t3_check() {
	local s=$LC_SANDBOX
	lc_line_has "wc" || return 2
	lc_line_has "<" || return 1
	[ "$(tr -d ' \n' < "$s/count.txt" 2> /dev/null)" = 5 ]
}
t3_hint="S2FpIGZhaWxhcyBwYWR1b2RhbWFzIHBlciA8LCB3YyBmYWlsbyB2YXJkbyBuZWnFoXZlZGEu"
t3_solution="d2MgLWwgPCB1c2Vycy50eHQgPiBjb3VudC50eHQ="
t3_done="Faile count.txt -- tik skaičius 5."
