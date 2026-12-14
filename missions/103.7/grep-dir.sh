# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111,SC2016  # variables are read by lib/shell.sh; Lithuanian quotes are intentional; patterns are written literally
# Mission "grep-dir" (LPIC-1 103.7): grep -r, -l, -n, -A and 2>/dev/null. Student-facing text is Lithuanian; all names are English.
# Options and situations: agy research 2026-12-14, only forms used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# Checks compare the output of the student's grep pipeline with a reference (lc_same_output),
# so every correct form is accepted; "answer" steps compare the number.
MISSION_TITLE="Paieška aplanke ir eilutės aplink"
MISSION_TASKS=4
MISSION_VERSION=1
MISSION_ORDER=20

# Sandbox: $1 -- sandbox folder (~/practice/grep-dir), $2 -- state folder.
mission_setup() {
	local d=$1
	mkdir -p "$d/conf/web" "$d/conf/db" "$d/conf/app/old"
	printf 'listen 8080\nserver_name shop.local\nroot /srv/shop\n' > "$d/conf/web/site.conf"
	printf 'port = 5432\nmax_connections = 200\nshared_buffers = 1GB\n' > "$d/conf/db/db.conf"
	printf 'db_host = 10.0.0.15\ndb_port = 5432\napi_port = 9000\nlog_level = info\n' > "$d/conf/app/app.conf"
	printf 'db_host = 10.0.0.12\ndb_port = 5433\n' > "$d/conf/app/old/app.conf.bak"
	cat > "$d/import.log" <<'EOF'
2026-12-14 10:00:01 INFO Import started
2026-12-14 10:00:04 INFO File clients.csv opened
2026-12-14 10:00:05 ERROR Import failed
  File import.py, line 41, in read_row
  ValueError: bad date 2026-13-01
2026-12-14 10:00:06 INFO Import stopped
2026-12-14 10:05:00 INFO Backup started
2026-12-14 10:09:12 INFO Backup done
EOF
}

# "Ką išmokai" list: command<TAB>short description.
mission_learned() {
	printf '%s\t%s\n' \
		"grep -rl max_connections conf/" "kuriuose failuose yra" \
		"grep -rn 5432 conf/" "failas, eilutė ir tekstas" \
		"grep -A 2 ERROR import.log" "radinys ir 2 eilutės po jo" \
		"grep -rl Port /etc/ssh/ 2>/dev/null" "be klaidų apie teises"
}

t1_text() {
	lc_say "Aplanke conf daug programų nustatymų failų. Reikia pakeisti max_connections, bet niekas neprisimena, kuriame faile jis yra."
	lc_goal "Parodyk tik vardus tų aplanko conf failų, kuriuose yra max_connections."
}
t1_check() {
	lc_same_output "grep -rl max_connections conf"
}
t1_hint="UmVpa2lhIGdyZXAgc3UgZHZpZW0gcGFyaW5rdGltaXM6IGllxaFrb3RpIHZpc2FtZSBhcGxhbmtlIGlyIHJvZHl0aSB0aWsgZmFpbMWzIHZhcmR1cy4="
t1_solution="Z3JlcCAtcmwgbWF4X2Nvbm5lY3Rpb25zIGNvbmYv"
t1_done="Nustatymas -- faile conf/db/db.conf."

t2_text() {
	lc_say "Duomenų bazė persikelia į kitą prievadą. Reikia rasti visus nustatymus, kuriuose minimas dabartinis prievadas 5432."
	lc_goal "Parodyk visas aplanko conf eilutes su 5432: su failo vardu ir eilutės numeriu."
}
t2_check() {
	lc_same_output "grep -rn 5432 conf"
}
t2_hint="UmVpa2lhIGdyZXAsIGt1cmlzIGllxaFrbyB2aXNhbWUgYXBsYW5rZSBpciBwYXJvZG8gZWlsdcSNacWzIG51bWVyaXVzLg=="
t2_solution="Z3JlcCAtcm4gNTQzMiBjb25mLw=="
t2_done="Rastos dvi vietos -- abi reikės pakeisti."

t3_text() {
	lc_say "Duomenų importas nepavyko. Žurnale import.log po eilutės su ERROR programa užrašė dvi eilutes su priežastimi."
	lc_goal "Parodyk import.log eilutę su ERROR ir dvi eilutes po jos."
}
t3_check() {
	lc_same_output "grep -A 2 ERROR import.log"
}
t3_hint="UmVpa2lhIGdyZXAgcGFyaW5rdGllcywga3VyaSBwYXJvZG8gZWlsdXRlcyBwbyByYWRpbmlvLCBpciBqxbMgc2thacSNaWF1cy4="
t3_solution="Z3JlcCAtQSAyIEVSUk9SIGltcG9ydC5sb2c="
t3_done="Priežastis matyti: bloga data faile."

t4_text() {
	lc_say "Reikia sužinoti, kuriuose aplanko /etc/ssh failuose minimas Port. Kai kurių failų paprastas vartotojas skaityti negali, o klaidų pranešimai užgožia rezultatą."
	lc_goal "Parodyk /etc/ssh failų, kuriuose yra Port, vardus be klaidų pranešimų ekrane."
}
t4_check() {
	lc_line_has "2>/dev/null" || { lc_same_output "grep -rl Port /etc/ssh"; [ $? -eq 2 ] && return 2; return 1; }
	lc_same_output "grep -rl Port /etc/ssh"
}
t4_hint="S2xhaWTFsyBzcmF1dMSFICgyKSBudWtyZWlwayDEryAvZGV2L251bGwu"
t4_solution="Z3JlcCAtcmwgUG9ydCAvZXRjL3NzaC8gMj4vZGV2L251bGw="
t4_done="Klaidos paslėptos, liko tik failų vardai."
