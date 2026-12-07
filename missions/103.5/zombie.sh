# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111,SC2016  # variables are read by lib/shell.sh; Lithuanian quotes are intentional; sandbox scripts are written literally
# Mission "zombie" (LPIC-1 103.5): a zombie (state Z), its PPID, kill -9 does not help, killing the parent does.
# Student-facing text is Lithuanian; all names are English.
# Options and situations: agy research 2026-12-08; zombie made by hand, as on the slide „Zombis procesas“.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# ./app is a buggy program: it starts a child and never waits for it, so the child stays a zombie
# until app ends (app stops by itself after 1 hour).
MISSION_TITLE="Zombis procesas"
MISSION_TASKS=4
MISSION_VERSION=1
MISSION_ORDER=70

# Sandbox: $1 -- sandbox folder (~/practice/zombie), $2 -- state folder.
mission_setup() {
	local d=$1
	printf '#!/usr/bin/python3\n# Buggy program: the child ends at once, the parent never reads its exit status.\nimport os, time\nif os.fork() == 0:\n    os._exit(0)\ntime.sleep(3600)\n' > "$d/app"
	chmod +x "$d/app"
}

# _zombie: PID of the student's zombie (state Z), if any.
_zombie() { ps -u "$USER" -o pid=,stat= | awk '$2 ~ /^Z/ { print $1; exit }'; }
# _app: PID of the student's ./app.
_app() { pgrep -u "$USER" -x app | head -n 1; }

mission_learned() {
	printf '%s\t%s\n' \
		"ps -o pid,ppid,stat,cmd" "būsena Z ir [vardas] <defunct> -- zombis" \
		"kill -9 ZOMBIO_PID" "nepadeda: zombis jau baigėsi" \
		"kill TĖVINIO_PID" "tėvinis baigiasi, zombį sutvarko systemd"
}

t1_text() {
	lc_say "Kolega pastebėjo, kad top viršuje rodo „1 zombie“. Įtariama programa ./app, kurią reikia paleisti ir patikrinti."
	lc_goal "Paleisk ./app fone, tada surask zombio PID ir įvesk: answer PID."
}
t1_check() {
	local a z
	a=$(lc_answer) || return 2
	z=$(_zombie)
	[ -n "$z" ] && [ "$a" = "$z" ]
}
t1_hint="UmVpa2lhIHBzIHN1IHN0dWxwZWxpdSBzdGF0OiBpZcWha29rIGLFq3Nlbm9zIFou"
t1_solution="cHMgLW8gcGlkLHBwaWQsc3RhdCxjbWQgICh0YWRhOiBhbnN3ZXIgem9tYmlvIFBJRCk="
t1_done="Zombis rastas: būsena Z, vardas laužtiniuose skliaustuose, <defunct>."

t2_text() {
	lc_say "Kolega siūlo zombį tiesiog nutraukti signalu 9."
	lc_goal "Nusiųsk zombiui signalą 9 ir patikrink, ar jis dingo."
}
t2_check() {
	lc_used kill || return
	lc_line_has "9" || lc_line_has "KILL" || return 1
	sleep 0.3
	[ -n "$(_zombie)" ]
}
t2_hint="UmVpa2lhIGtpbGwgLTkgc3Ugem9tYmlvIFBJRC4="
t2_solution="a2lsbCAtOSBaT01CSU9fUElEICAoUElEIHJvZG8gcHMgLW8gcGlkLHBwaWQsc3RhdCxjbWQp"
t2_done="Zombis liko: jis jau baigėsi, todėl signalų nebegauna."

t3_text() {
	lc_say "Zombį gali sutvarkyti tik jo tėvinis procesas. Reikia sužinoti, kuris tai."
	lc_goal "Surask zombio tėvinio proceso numerį (PPID) ir įvesk: answer PPID."
}
t3_check() {
	local a z
	a=$(lc_answer) || return 2
	z=$(_zombie)
	[ -n "$z" ] && [ "$a" = "$(ps -o ppid= -p "$z" | tr -d ' ')" ]
}
t3_hint="UmVpa2lhIHBzIHN1IHN0dWxwZWxpdSBwcGlkLg=="
t3_solution="cHMgLW8gcGlkLHBwaWQsc3RhdCxjbWQgICh0YWRhOiBhbnN3ZXIgem9tYmlvIFBQSUQp"
t3_done="Tėvinis procesas -- ./app: būtent jis neperskaitė vaikinio proceso pabaigos."

t4_text() {
	lc_say "Programos ./app autorius klaidą ištaisys vėliau. Kol kas zombį reikia pašalinti."
	lc_goal "Nutrauk zombio tėvinį procesą ir patikrink, ar zombis dingo."
}
t4_check() {
	[[ $LC_LINE == kill* || $LC_LINE == pkill* || $LC_LINE == killall* ]] || return 2
	sleep 0.3
	[ -z "$(_app)" ] && [ -z "$(_zombie)" ]
}
t4_hint="UmVpa2lhIGtpbGwgc3UgdMSXdmluaW8gcHJvY2VzbyBQSUQu"
t4_solution="a2lsbCBQUElEICAoUFBJRCByb2RvIHBzIC1vIHBpZCxwcGlkLHN0YXQsY21kKQ=="
t4_done="Tėvinis baigėsi, systemd perėmė zombį ir jį sutvarkė."
