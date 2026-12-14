# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111,SC2016  # variables are read by lib/shell.sh; Lithuanian quotes are intentional; patterns are written literally
# Mission "grep" (LPIC-1 103.7): grep with -i, -v, -c, -n, -w. Student-facing text is Lithuanian; all names are English.
# Options and situations: agy research 2026-12-14, only forms used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# Checks compare the output of the student's grep pipeline with a reference (lc_same_output),
# so every correct form is accepted; "answer" steps compare the number.
MISSION_TITLE="Paieška faile: grep"
MISSION_TASKS=6
MISSION_VERSION=1
MISSION_ORDER=10

# Sandbox: $1 -- sandbox folder (~/practice/grep), $2 -- state folder.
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
	cat > "$d/sshd_config" <<'EOF'
# Serverio srv01 SSH nustatymai
# Pakeitimai: 2026-12-10 (petras)

Include /etc/ssh/sshd_config.d/*.conf

# Tinklas
Port 2222
#ListenAddress 0.0.0.0

# Prisijungimas
PermitRootLogin no
#MaxAuthTries 6
PasswordAuthentication no
PubkeyAuthentication yes

# Kita
X11Forwarding no
#PrintMotd yes
Subsystem sftp /usr/lib/openssh/sftp-server
EOF
	cat > "$d/logins.txt" <<'EOF'
2026-12-14 07:55 login ana
2026-12-14 08:02 login diana
2026-12-14 08:10 login anatolijus
2026-12-14 08:40 logout diana
2026-12-14 09:15 login joana
2026-12-14 12:30 logout ana
EOF
}

# "Ką išmokai" list: command<TAB>short description.
mission_learned() {
	printf '%s\t%s\n' \
		"grep ERROR app.log" "eilutės su šablonu" \
		"grep -i disk app.log" "raidės nesvarbu" \
		"grep -v INFO app.log" "eilutės be šablono" \
		"grep -c 'Failed password' auth.log" "kiek eilučių" \
		"grep -n PermitRootLogin sshd_config" "su eilutės numeriu" \
		"grep -w ana logins.txt" "tik visas žodis"
}

t1_text() {
	lc_say "Naktį parduotuvės programa veikė su klaidomis. Žurnale app.log klaidų eilutės pažymėtos žodžiu ERROR."
	lc_goal "Parodyk tik tas app.log eilutes, kuriose yra ERROR."
}
t1_check() {
	lc_same_output "grep ERROR app.log"
}
t1_hint="UmVpa2lhIGdyZXA6IHBpcm1hIMWhYWJsb25hcyBFUlJPUiwgcG8gam8gZmFpbGFzLg=="
t1_solution="Z3JlcCBFUlJPUiBhcHAubG9n"
t1_done="Rodomos tik klaidos, kitų eilučių nėra."

t2_text() {
	lc_say "Programa apie diską rašo įvairiai: Disk, disk, DISK. Vadovas nori matyti visus įspėjimus apie diską."
	lc_goal "Parodyk visas app.log eilutes su žodžiu disk, nesvarbu, kokiomis raidėmis."
}
t2_check() {
	lc_same_output "grep -i disk app.log"
}
t2_hint="UmVpa2lhIGdyZXAgcGFyaW5rdGllcywga3VyaSBuZWtyZWlwaWEgZMSXbWVzaW8gxK8gZGlkxb5pxIVzaWFzIGlyIG1hxb7EhXNpYXMgcmFpZGVzLg=="
t2_solution="Z3JlcCAtaSBkaXNrIGFwcC5sb2c="
t2_done="Su -i rastos visos trys eilutės."

t3_text() {
	lc_say "Žurnale app.log daugiausia įprastų INFO įrašų. Juos reikia paslėpti, kad liktų tik tai, kas svarbu."
	lc_goal "Parodyk visas app.log eilutes, kuriose NĖRA INFO."
}
t3_check() {
	lc_same_output "grep -v INFO app.log"
}
t3_hint="UmVpa2lhIGdyZXAgcGFyaW5rdGllcywga3VyaSBwYXJvZG8gZWlsdXRlcyBiZSDFoWFibG9uby4="
t3_solution="Z3JlcCAtdiBJTkZPIGFwcC5sb2c="
t3_done="Liko tik įspėjimai ir klaidos."

t4_text() {
	lc_say "Saugumo specialistas klausia, kiek kartų serveryje buvo neteisingai įvestas slaptažodis. Tokios eilutės žurnale auth.log turi žodžius Failed password."
	lc_goal "Suskaičiuok auth.log eilutes su Failed password ir įvesk skaičių: answer SKAIČIUS."
}
t4_check() {
	lc_check_answer "$(grep -c 'Failed password' "$LC_SANDBOX/auth.log")"
}
t4_hint="UmVpa2lhIGdyZXAgcGFyaW5rdGllcywga3VyaSB2aWV0b2ogZWlsdcSNacWzIHBhcm9kbyBqxbMgc2thacSNacWzLiDFoGFibG9uxIUgc3UgdGFycHUgcmHFoXlrIHRhcnAga2FidcSNacWzLg=="
t4_solution="Z3JlcCAtYyAnRmFpbGVkIHBhc3N3b3JkJyBhdXRoLmxvZyAgKHRhZGE6IGFuc3dlciA1KQ=="
t4_done="Neteisingų slaptažodžių -- 5."

t5_text() {
	lc_say "Reikia pakeisti nustatymą PermitRootLogin faile sshd_config. Redaktoriuje patogu iš karto pereiti į reikiamą eilutę."
	lc_goal "Sužinok, kelintoje sshd_config eilutėje yra PermitRootLogin, ir įvesk numerį: answer NUMERIS."
}
t5_check() {
	lc_check_answer "$(grep -n '^PermitRootLogin' "$LC_SANDBOX/sshd_config" | cut -d: -f1)"
}
t5_hint="UmVpa2lhIGdyZXAgcGFyaW5rdGllcywga3VyaSBwcmllxaEgZWlsdXTEmSBwYXJvZG8gam9zIG51bWVyxK8u"
t5_solution="Z3JlcCAtbiBQZXJtaXRSb290TG9naW4gc3NoZF9jb25maWcgICh0YWRhOiBhbnN3ZXIgMTEp"
t5_done="PermitRootLogin -- 11 eilutėje."

t6_text() {
	lc_say "Faile logins.txt -- prisijungimai prie kasos sistemos. Reikia rasti, kada dirbo vartotoja ana, bet ne diana, joana ar anatolijus."
	lc_goal "Parodyk logins.txt eilutes, kuriose ana yra atskiras žodis."
}
t6_check() {
	lc_same_output "grep -w ana logins.txt"
}
t6_hint="UmVpa2lhIGdyZXAgcGFyaW5rdGllcywga3VyaSByYW5kYSB0aWsgdmlzxIUgxb5vZMSvLg=="
t6_solution="Z3JlcCAtdyBhbmEgbG9naW5zLnR4dA=="
t6_done="Su -w rastas tik vartotojas ana."
