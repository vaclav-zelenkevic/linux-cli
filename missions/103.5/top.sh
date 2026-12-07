# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111,SC2016  # variables are read by lib/shell.sh; Lithuanian quotes are intentional; sandbox scripts are written literally
# Mission "top" (LPIC-1 103.5): top -b -n 1 > file, top (interactive, q), free -h (available), uptime, nproc.
# Options and situations: agy research 2026-12-08, only forms used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
MISSION_TITLE="Sistemos apkrova: top, free, uptime"
MISSION_TASKS=5
MISSION_VERSION=1
MISSION_ORDER=20

# Sandbox: $1 -- sandbox folder (~/practice/top), $2 -- state folder.
mission_setup() {
	local d=$1
	printf '#!/bin/bash\n# Image converter stuck in a loop: uses a whole CPU core (stops after 20 minutes).\nend=$((SECONDS + 1200))\nwhile ((SECONDS < end)); do :; done\n' > "$d/img-convert"
	chmod +x "$d/img-convert"
}

# _daemon NAME: start the sandbox script NAME detached, unless it already runs.
_daemon() { pgrep -u "$USER" -x "$1" > /dev/null || (cd "$LC_SANDBOX" && setsid "./$1" > /dev/null 2>&1 &); }

# _to_mib VALUE: "2.8Gi", "2,8 Gi", "512Mi" -> MiB as an integer (empty if not a size).
_to_mib() {
	local v=${1//,/.} n u
	v=${v// /}
	[[ $v =~ ^([0-9]+(\.[0-9]+)?)([KMGT]?)i?B?$ ]] || return 1
	n=${BASH_REMATCH[1]} u=${BASH_REMATCH[3]}
	awk -v n="$n" -v u="$u" 'BEGIN { m = (u == "K") ? 1/1024 : (u == "G") ? 1024 : (u == "T") ? 1048576 : 1; printf "%d", n * m }'
}

mission_learned() {
	printf '%s\t%s\n' \
		"top -b -n 1 > top.txt" "vienas top vaizdas į failą" \
		"top, tada P / M / q" "rikiuoti pagal CPU / atmintį, išeiti" \
		"free -h" "atmintis; žiūrėk stulpelį available" \
		"uptime" "kiek laiko veikia, apkrova" \
		"nproc" "branduolių skaičius (palyginti su apkrova)"
}

t1_text() {
	lc_say "Serveris vakar buvo lėtas. Vadovas prašo prie gedimo aprašo pridėti, kaip sistema atrodo dabar."
	lc_goal "Išsaugok vieną top vaizdą faile top.txt."
}
t1_check() {
	local s=$LC_SANDBOX
	lc_used top || return
	lc_line_has ">" || return 1
	grep -q 'load average' "$s/top.txt" 2> /dev/null
}
t1_hint="UmVpa2lhIHRvcCBwYXJpbmvEjWnFsyAtYiBpciAtbiAxLg=="
t1_solution="dG9wIC1iIC1uIDEgPiB0b3AudHh0"
t1_done="Vaizdas faile: jį galima pridėti prie aprašo."

t2_text() {
	_daemon img-convert
	lc_say "Procesorius vėl apkrautas. Reikia gyvai pažiūrėti, kuris procesas jį apkrauna."
	lc_goal "Paleisk top, pažiūrėk, kas viršuje, išeik (q) ir įvesk: answer PROCESO_VARDAS."
}
t2_check() {
	local a
	a=$(lc_answer) || return 2
	[ "$a" = img-convert ] || return 1
	pkill -u "$USER" -x img-convert
	return 0
}
t2_hint="UmVpa2lhIGtvbWFuZG9zIHRvcDogZGF1Z2lhdXNpYSBDUFUgbmF1ZG9qYW50aXMgLS0gdmlyxaF1amUu"
t2_solution="dG9wICAodGFkYSBxIGlyIGFuc3dlciBpbWctY29udmVydCk="
t2_done="Rastas. Šį kartą jį sustabdė kolega."

t3_text() {
	lc_say "Prieš paleidžiant naują programą kolega klausia, kiek atminties ji dar galėtų gauti."
	lc_goal "Parodyk atmintį suprantamais vienetais ir įvesk stulpelio available reikšmę: answer REIKŠMĖ (pvz., answer 2.8Gi)."
}
t3_check() {
	local a want got
	a=$(lc_answer) || return 2
	got=$(_to_mib "$a") || return 1
	want=$(free -m | awk '/^Mem:/ { print $7 }')
	# free -h rounds, so allow 10 % (and at least 100 MiB).
	awk -v g="$got" -v w="$want" 'BEGIN { d = g - w; if (d < 0) d = -d; t = w / 10; if (t < 100) t = 100; exit !(d <= t) }'
}
t3_hint="UmVpa2lhIGtvbWFuZG9zIGZyZWUgLWg6IHN0dWxwZWxpcyBhdmFpbGFibGUu"
t3_solution="ZnJlZSAtaCAgKHRhZGE6IGFuc3dlciByZWlrxaFtxJcgacWhIHN0dWxwZWxpbyBhdmFpbGFibGUp"
t3_done="Tiek atminties programos dar gali gauti. Stulpelis free mažesnis: laisvą atmintį Linux naudoja failams."

t4_text() {
	lc_say "Kolega klausia, ar serveris naktį nebuvo perkrautas, ir kokia dabar apkrova."
	lc_goal "Parodyk, kiek laiko veikia sistema ir kokia apkrova."
}
t4_check() { lc_used uptime || return; [ "$LC_STATUS" -eq 0 ]; }
t4_hint="UmVpa2lhIGtvbWFuZG9zIHVwdGltZS4="
t4_solution="dXB0aW1l"
t4_done="Matai, kiek laiko veikia sistema, ir apkrovą per 1, 5 ir 15 minučių."

t5_text() {
	lc_say "Apkrova 1,9. Ar tai daug? Tai priklauso nuo to, kiek procesoriaus branduolių turi serveris."
	lc_goal "Sužinok branduolių skaičių ir įvesk: answer SKAIČIUS."
}
t5_check() {
	local a
	a=$(lc_answer) || return 2
	[ "$a" = "$(nproc)" ]
}
t5_hint="UmVpa2lhIGtvbWFuZG9zIG5wcm9jLg=="
t5_solution="bnByb2MgICh0YWRhOiBhbnN3ZXIgc2thacSNaXVzKQ=="
t5_done="Jei apkrova didesnė už branduolių skaičių, sistema perkrauta."
