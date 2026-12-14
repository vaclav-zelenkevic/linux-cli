# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111,SC2016  # variables are read by lib/shell.sh; Lithuanian quotes are intentional; patterns are written literally
# Mission "regex" (LPIC-1 103.7): anchors ^ $, bracket expressions, empty lines. Student-facing text is Lithuanian; all names are English.
# Options and situations: agy research 2026-12-14, only forms used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# Checks compare the output of the student's grep pipeline with a reference (lc_same_output),
# so every correct form is accepted; "answer" steps compare the number.
MISSION_TITLE="Šablonai: ^ $ [ ]"
MISSION_TASKS=5
MISSION_VERSION=1
MISSION_ORDER=30

# Sandbox: $1 -- sandbox folder (~/practice/regex), $2 -- state folder.
mission_setup() {
	local d=$1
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
	# The root line is built with printf, so scanners do not take the file for a real /etc/passwd.
	printf 'root:%s:0:0:root:/root:/bin/bash\n' x > "$d/passwd.txt"
	cat >> "$d/passwd.txt" <<'EOF'
daemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin
operator:x:37:37:Operator:/root:/usr/sbin/nologin
www-data:x:33:33:www-data:/var/www:/usr/sbin/nologin
backup:x:34:34:backup:/var/backups:/usr/sbin/nologin
petras:x:1001:1001:Petras:/home/petras:/bin/bash
ona:x:1002:1002:Ona:/home/ona:/bin/bash
bashtest:x:1005:1005:Bash test:/home/bashtest:/bin/sh
kiosk:x:1003:1003:Kiosk:/home/kiosk:/bin/sh
rootkit-test:x:1004:1004:Test:/home/rootkit-test:/bin/sh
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
}

# "Ką išmokai" list: command<TAB>short description.
mission_learned() {
	printf '%s\t%s\n' \
		"grep -v '^#' sshd_config | grep -v '^\$'" "be komentarų ir tuščių eilučių" \
		"grep 'bash\$' passwd.txt" "eilutė baigiasi bash" \
		"grep '^root' passwd.txt" "eilutė prasideda root" \
		"grep 'LT-[0-9]' orders.txt" "po LT- eina skaitmuo" \
		"grep -c '^\$' sshd_config" "tuščių eilučių skaičius"
}

t1_text() {
	lc_say "Faile sshd_config daug komentarų ir tuščių eilučių. Kolega nori matyti tik tikrus nustatymus."
	lc_goal "Parodyk sshd_config be eilučių, kurios prasideda #, ir be tuščių eilučių."
}
t1_check() {
	lc_same_output "grep -v '^#' sshd_config | grep -v '^\$'"
}
t1_hint="UmVpa2lhIGR2aWVqxbMgZ3JlcCAtdjogdmllbmFzIC0tIGVpbHV0xJdzLCBwcmFzaWRlZGFuxI1pb3MgIywga2l0YXMgLS0gdHXFocSNaW9zIGVpbHV0xJdzICheJCku"
t1_solution="Z3JlcCAtdiAnXiMnIHNzaGRfY29uZmlnIHwgZ3JlcCAtdiAnXiQn"
t1_done="Liko tik veikiantys nustatymai."

t2_text() {
	lc_say "Faile passwd.txt -- serverio vartotojai. Vadovas klausia, kurie iš jų gali dirbti apvalkale bash."
	lc_goal "Parodyk passwd.txt eilutes, kurios baigiasi bash."
}
t2_check() {
	lc_same_output "grep 'bash\$' passwd.txt"
}
t2_hint="RWlsdXTEl3MgcGFiYWlnxIUgxb55bWkgxb5lbmtsYXMgJCDFoWFibG9ubyBnYWxlLg=="
t2_solution="Z3JlcCAnYmFzaCQnIHBhc3N3ZC50eHQ="
t2_done="Apvalkalą bash turi trys vartotojai."

t3_text() {
	lc_say "Reikia vartotojo root eilutės iš passwd.txt. Žodis root yra ir kitose eilutėse, bet root vartotojo eilutė juo prasideda."
	lc_goal "Parodyk tik tas passwd.txt eilutes, kurios prasideda root."
}
t3_check() {
	lc_same_output "grep '^root' passwd.txt"
}
t3_hint="RWlsdXTEl3MgcHJhZMW+acSFIMW+eW1pIMW+ZW5rbGFzIF4gxaFhYmxvbm8gcHJhZMW+aW9qZS4="
t3_solution="Z3JlcCAnXnJvb3QnIHBhc3N3ZC50eHQ="
t3_done="Rastos tik eilutės, kurios prasideda root."

t4_text() {
	lc_say "Faile orders.txt tikrų užsakymų kodai -- LT- ir skaičius. Bandomieji ir grąžinimai turi raidžių po LT-."
	lc_goal "Parodyk orders.txt eilutes, kuriose po LT- eina skaitmuo."
}
t4_check() {
	lc_same_output "grep 'LT-[0-9]' orders.txt"
}
t4_hint="VmllbsSFIHNrYWl0bWVuxK8gxb55bWkgWzAtOV0u"
t4_solution="Z3JlcCAnTFQtWzAtOV0nIG9yZGVycy50eHQ="
t4_done="Bandomieji užsakymai ir grąžinimai neparodyti."

t5_text() {
	lc_say "Prieš tvarkant sshd_config norima žinoti, kiek jame tuščių eilučių."
	lc_goal "Suskaičiuok tuščias sshd_config eilutes ir įvesk skaičių: answer SKAIČIUS."
}
t5_check() {
	lc_check_answer "$(grep -c '^$' "$LC_SANDBOX/sshd_config")"
}
t5_hint="VHXFocSNacSFIGVpbHV0xJkgxb55bWkgXiQ7IHNrYWnEjWnFsyBwYXJvZG8gZ3JlcCBwYXJpbmt0aXMgLWMu"
t5_solution="Z3JlcCAtYyAnXiQnIHNzaGRfY29uZmlnICAodGFkYTogYW5zd2VyIDQp"
t5_done="Tuščių eilučių -- 4."
