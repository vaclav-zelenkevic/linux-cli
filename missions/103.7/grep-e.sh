# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111,SC2016  # variables are read by lib/shell.sh; Lithuanian quotes are intentional; patterns are written literally
# Mission "grep-e" (LPIC-1 103.7): grep -E (|, {n}), grep -F, grep -Ec. Student-facing text is Lithuanian; all names are English.
# Options and situations: agy research 2026-12-14, only forms used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# Checks compare the output of the student's grep pipeline with a reference (lc_same_output),
# so every correct form is accepted; "answer" steps compare the number.
MISSION_TITLE="Išplėstinė paieška: grep -E ir -F"
MISSION_TASKS=4
MISSION_VERSION=1
MISSION_ORDER=40

# Sandbox: $1 -- sandbox folder (~/practice/grep-e), $2 -- state folder.
mission_setup() {
	local d=$1
	cat > "$d/app.log" <<'EOF'
2026-12-14 08:00:01 INFO Service started
2026-12-14 08:00:02 INFO Config loaded from /etc/shop/app.conf
2026-12-14 08:05:13 WARNING Disk usage 81%
2026-12-14 08:10:40 INFO Order 1041 saved
2026-12-14 08:12:07 ERROR Database timeout after 30 s
2026-12-14 08:12:08 INFO Retry 1
2026-12-14 08:12:38 ERROR Database timeout after 30 s
2026-12-14 08:13:00 INFO Database connection restored
2026-12-14 08:20:51 warning disk usage 86%
2026-12-14 08:31:02 INFO Order 1042 saved
2026-12-14 08:44:19 ERROR Payment gateway returned 502
2026-12-14 08:44:20 INFO Customer notified
2026-12-14 08:58:33 WARNING DISK usage 91%
2026-12-14 09:00:00 INFO Report sent
EOF
	cat > "$d/orders.txt" <<'EOF'
2026-12-01 LT-1041 Vilnius 3 vnt.
2026-12-01 LT-TEST bandomasis
2026-12-02 LT-1042 Kaunas 1 vnt.
2026-12-02 LT-12 senas formatas
2026-12-03 LT-A17 grąžinimas
2026-12-03 LT-10433 klaidingas
2026-12-04 LT-1044 Klaipėda 2 vnt.
2026-12-04 PL-2201 Varšuva 5 vnt.
EOF
	cat > "$d/access.log" <<'EOF'
10.0.0.15 GET /api/orders 200
ip-10-0-0-15 health check ok
10.0.0.15 POST /api/pay 502
10a0b0c15 scanner probe
10.0.0.7 GET /api/orders 200
10.0.0.15 GET /api/orders 200
EOF
	cat > "$d/auth.log" <<'EOF'
Dec 14 07:58:02 srv sshd[1810]: Accepted publickey for petras from 192.168.1.23 port 51522 ssh2
Dec 14 08:15:41 srv sshd[2234]: Failed password for root from 203.0.113.7 port 40112 ssh2
Dec 14 08:15:44 srv sshd[2234]: Failed password for root from 203.0.113.7 port 40112 ssh2
Dec 14 08:15:48 srv sshd[2234]: Failed password for root from 203.0.113.7 port 40112 ssh2
Dec 14 08:20:09 srv sshd[2251]: Invalid user admin from 198.51.100.42 port 33820
Dec 14 08:20:11 srv sshd[2251]: Failed password for invalid user admin from 198.51.100.42 port 33820 ssh2
Dec 14 08:31:17 srv sudo:   petras : TTY=pts/0 ; PWD=/home/petras ; USER=root ; COMMAND=/usr/bin/apt update
Dec 14 09:02:55 srv sshd[2410]: Accepted password for ona from 192.168.1.40 port 50210 ssh2
Dec 14 09:40:03 srv sshd[2533]: Invalid user test from 198.51.100.42 port 41000
Dec 14 09:40:05 srv sshd[2533]: Failed password for invalid user test from 198.51.100.42 port 41000 ssh2
EOF
}

# "Ką išmokai" list: command<TAB>short description.
mission_learned() {
	printf '%s\t%s\n' \
		"grep -E 'ERROR|WARNING' app.log" "viena ar kita" \
		"grep -Ew 'LT-[0-9]{4}' orders.txt" "lygiai 4 skaitmenys" \
		"grep -F '10.0.0.15' access.log" "tikslus tekstas, taškas -- tikras" \
		"grep -Ec 'Failed|Invalid' auth.log" "kiek eilučių su vienu ar kitu"
}

t1_text() {
	lc_say "Rytinei ataskaitai reikia visų problemų iš app.log: ir įspėjimų WARNING, ir klaidų ERROR."
	lc_goal "Parodyk app.log eilutes, kuriose yra ERROR arba WARNING."
}
t1_check() {
	lc_same_output "grep -E 'ERROR|WARNING' app.log"
}
t1_hint="UmVpa2lhIGdyZXAgLUUgaXIgxb5lbmtsbyB8IHRhcnAgZHZpZWrFsyDFvm9kxb5pxbMuIMWgYWJsb27EhSByYcWheWsgdGFycCBrYWJ1xI1pxbMu"
t1_solution="Z3JlcCAtRSAnRVJST1J8V0FSTklORycgYXBwLmxvZw=="
t1_done="Viena komanda rado ir klaidas, ir įspėjimus."

t2_text() {
	lc_say "Tikras užsakymo kodas -- LT- ir lygiai keturi skaitmenys. Faile orders.txt yra ir senų, trumpesnių, ir klaidingų, ilgesnių kodų."
	lc_goal "Parodyk orders.txt eilutes, kuriose kodas -- LT- ir lygiai 4 skaitmenys (ne 2 ir ne 5)."
}
t2_check() {
	lc_same_output "grep -Ew 'LT-[0-9]{4}' orders.txt"
}
t2_hint="UmVpa2lhIGdyZXAgLUUsIGthcnRvamltbyB7NH0gaXIgcGFyaW5rdGllcyAtdywga2FkIHBlbmt0YXMgc2thaXRtdW8gbmV0aWt0xbMu"
t2_solution="Z3JlcCAtRXcgJ0xULVswLTldezR9JyBvcmRlcnMudHh0"
t2_done="Rasti trys tikri užsakymai."

t3_text() {
	lc_say "Reikia visų užklausų iš adreso 10.0.0.15. Faile access.log yra ir panašių įrašų: ip-10-0-0-15, 10a0b0c15."
	lc_goal "Parodyk access.log eilutes, kuriose tiksliai yra 10.0.0.15 (taškai -- tikri taškai)."
}
t3_check() {
	lc_same_output "grep -F '10.0.0.15' access.log"
}
t3_hint="UmVpa2lhIGdyZXAgcGFyaW5rdGllcywgc3Uga3VyaWEgxaFhYmxvbmFzIHlyYSBwYXByYXN0YXMgdGVrc3RhcywgYXJiYSBcLiB2aWV0b2ogdGHFoWtvLg=="
t3_solution="Z3JlcCAtRiAnMTAuMC4wLjE1JyBhY2Nlc3MubG9n"
t3_done="Taškas šablone -- bet koks ženklas; -F jį paverčia tikru tašku."

t4_text() {
	lc_say "Saugumo ataskaitai reikia žinoti, kiek buvo įtartinų bandymų prisijungti: eilutės su Failed arba Invalid žurnale auth.log."
	lc_goal "Suskaičiuok auth.log eilutes su Failed arba Invalid ir įvesk skaičių: answer SKAIČIUS."
}
t4_check() {
	lc_check_answer "$(grep -Ec 'Failed|Invalid' "$LC_SANDBOX/auth.log")"
}
t4_hint="UmVpa2lhIGdyZXAgLUUgc3UgfCBpciBwYXJpbmt0aWVzLCBrdXJpIHBhcm9kbyBlaWx1xI1pxbMgc2thacSNacWzLg=="
t4_solution="Z3JlcCAtRWMgJ0ZhaWxlZHxJbnZhbGlkJyBhdXRoLmxvZyAgKHRhZGE6IGFuc3dlciA3KQ=="
t4_done="Įtartinų bandymų -- 7."
