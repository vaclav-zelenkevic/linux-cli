# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111  # variables are read by lib/shell.sh; Lithuanian quotes are intentional
# Mission "ls" (LPIC-1 103.3). Student-facing text is Lithuanian; all names are English.
# Options and situations chosen from a review of the most used ls options (agy research, 2026-12-02):
# -a, -l, -h, -S, -t, -d, -R; no globbing (separate mission), no -r (one new thing per step).
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# tN_done is the short outcome of the situation shown after success.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution).
# A hint must stand on its own: never refer to an earlier step (the student may not remember it).
# A hint is one short sentence naming what is needed, e.g. „Reikia naudoti parinktį -p.“ -- never the full command.
# mission_learned prints the "Ką išmokai" list (command<TAB>description).
# For every task N: tN_text, tN_check (0 ok, 1 wrong, 2 not an attempt), tN_hint, tN_solution, tN_done (optional).
# tN_hint and tN_solution are base64 so answers are not readable at a glance: printf %s 'text' | base64 -w0
# Text is wrapped automatically to the terminal width; one lc_say argument = one paragraph.
MISSION_TITLE="Komanda ls"
MISSION_TASKS=10
MISSION_VERSION=2
MISSION_ORDER=10

# Sandbox: $1 -- sandbox folder (~/practice/ls), $2 -- state folder.
# Sizes and dates are fixed so that the answers are the same on every computer.
# Big files are sparse (truncate): ls shows their size, but they take no disk space.
mission_setup() {
	local d=$1 s=$2 places=(2025 invoices 2026)
	local hidden=${places[RANDOM % ${#places[@]}]}
	mkdir -p "$d"/project "$d"/backups "$d"/logs "$d"/archive/2025/invoices "$d"/archive/2026
	printf '<h1>Įmonė</h1>\n' > "$d/project/index.html"
	printf 'body { margin: 0; }\n' > "$d/project/style.css"
	head -c 2048 /dev/zero > "$d/project/logo.png"
	: > "$d/project/.env"
	truncate -s 24M "$d/backups/db-monday.sql.gz"
	truncate -s 3M "$d/backups/site.tar.gz"
	truncate -s 4K "$d/backups/cfg.tar.gz"
	truncate -s 18M "$d/logs/nginx-error.log"
	truncate -s 2M "$d/logs/app.log"
	truncate -s 120K "$d/logs/auth.log"
	truncate -s 40K "$d/logs/cron.log"
	truncate -s 8K "$d/logs/mail.log"
	# touch -t with a time computed in bash: works with GNU and uutils touch alike.
	local now day=86400
	now=$(printf '%(%s)T' -1)
	touch -t "$(printf '%(%Y%m%d%H%M)T' $((now - 10 * day)))" "$d/logs/nginx-error.log"
	touch -t "$(printf '%(%Y%m%d%H%M)T' $((now - 6 * day)))" "$d/logs/app.log"
	touch -t "$(printf '%(%Y%m%d%H%M)T' $((now - 4 * day)))" "$d/logs/cron.log"
	touch -t "$(printf '%(%Y%m%d%H%M)T' $((now - 2 * day)))" "$d/logs/mail.log"
	touch -t "$(printf '%(%Y%m%d%H%M)T' $((now - 3600)))" "$d/logs/auth.log"
	printf 'Ataskaita\n' > "$d/archive/2025/report.txt"
	head -c 1024 /dev/zero > "$d/archive/2025/invoices/01.pdf"
	printf 'Planas\n' > "$d/archive/2026/plan.txt"
	printf 'DB_PASSWORD=change-me\n' > "$d/archive/$hidden/.env"
	printf '%s' "$hidden" | base64 > "$s/.t"
}

# "Ką išmokai" list shown at the end and in learn progress ls: command<TAB>short description.
mission_learned() {
	printf '%s\t%s\n' \
		"ls" "aplanko turinys" \
		"ls -a" "ir paslėpti failai" \
		"ls -l" "savininkas, dydis, data" \
		"ls -lh" "dydis K, M, G vienetais" \
		"ls -lhS" "didžiausi failai viršuje" \
		"ls -lt" "naujausi failai viršuje" \
		"ls -ld" "pats aplankas, ne jo turinys" \
		"ls -R" "ir poaplankių turinys"
}

# Step 5: accept 24M, 24m, 24MB.
t5_size_ok() {
	local a
	a=$(lc_answer) || return 2
	a=${a,,}
	[ "${a%b}" = 24m ]
}

# Step 10: accept the folder name or a path ending with it (2025/invoices, invoices/).
t10_folder_ok() {
	local a
	a=$(lc_answer) || return 2
	a=${a%/}
	[ "${a##*/}" = "$(base64 -d < "$LC_STATE/$LC_MISSION/.t")" ]
}

t1_text() {
	lc_say "Tavo pirma diena darbe. Vyresnysis administratorius prijungė tave prie serverio ir paprašė apsižvalgyti aplanke, kuriame dabar esi."
	lc_goal "Parodyk, kas yra šiame aplanke."
}
t1_check() { lc_check_ls "" "$LC_SANDBOX"; }
t1_hint="UmVpa2lhIG5hdWRvdGkga29tYW5kxIUgbHMu"
t1_solution="bHM="
t1_done="Čia yra keturi aplankai: archive, backups, logs ir project."

t2_text() {
	lc_say "Kolega prašo: „Pažiūrėk, kokie failai yra aplanke project su įmonės svetaine. Į patį aplanką neik.“"
	lc_goal "Parodyk aplanko project turinį."
}
t2_check() { lc_check_ls "" "$LC_SANDBOX/project"; }
t2_hint="UmVpa2lhIHBvIGxzIHBhcmHFoXl0aSBhcGxhbmtvIHZhcmTEhS4="
t2_solution="bHMgcHJvamVjdA=="
t2_done="Svetainę sudaro trys failai: index.html, style.css ir logo.png."

t3_text() {
	lc_say "Programuotojas sako, kad svetainė neranda nustatymų failo, kurio vardas prasideda tašku. Jis klausia, ar toks failas aplanke project yra."
	lc_goal "Rask paslėptą failą aplanke project ir įrašyk jo vardą taip: answer VARDAS"
}
t3_check() { lc_check_answer .env; }
t3_hint="UmVpa2lhIG5hdWRvdGkgcGFyaW5rdMSvIC1hLg=="
t3_solution="bHMgLWEgcHJvamVjdCAgKHRhZGE6IGFuc3dlciBWQVJEQVMp"
t3_done="Failas yra. Programuotojas toliau ieškos klaidos jame."

t4_text() {
	lc_say "Kolega nori pakeisti serverio vardą faile /etc/hostname, bet sistema jam neleidžia. Jis klausia, kam priklauso šis failas."
	lc_goal "Sužinok failo /etc/hostname savininką ir įrašyk jį taip: answer VARDAS"
}
t4_check() { lc_check_answer "$(stat -L -c %U /etc/hostname)"; }
t4_hint="UmVpa2lhIG5hdWRvdGkgcGFyaW5rdMSvIC1sLg=="
t4_solution="bHMgLWwgL2V0Yy9ob3N0bmFtZSAgKHRhZGE6IGFuc3dlciBWQVJEQVMp"
t4_done="Kolega turės kreiptis į šio failo savininką."

t5_text() {
	lc_say "Administratorius ruošiasi siųsti duomenų bazės kopiją db-monday.sql.gz į atsarginį serverį ir klausia, kiek megabaitų ji užima. Kopijos laikomos aplanke backups."
	lc_goal "Sužinok kopijos db-monday.sql.gz dydį ir įrašyk jį taip, kaip rodo ekranas: answer DYDIS"
}
t5_check() { t5_size_ok; }
t5_hint="UmVpa2lhIG5hdWRvdGkgcGFyaW5rdGlzIC1sIGlyIC1oLg=="
t5_solution="bHMgLWxoIGJhY2t1cHMgICh0YWRhOiBhbnN3ZXIgRFlESVMp"
t5_done="Dabar administratorius gali įvertinti, kiek užtruks siuntimas."

t6_text() {
	lc_say "Stebėjimo sistema praneša, kad aplanke logs žurnalai sparčiai auga. Vadovas klausia, kuris žurnalas didžiausias."
	lc_goal "Surūšiuok aplanko logs failus pagal dydį ir įrašyk didžiausio failo vardą: answer VARDAS"
}
t6_check() { lc_check_answer nginx-error.log; }
t6_hint="UmVpa2lhIG5hdWRvdGkgcGFyaW5rdGlzIC1saCBpciAtUy4="
t6_solution="bHMgLWxoUyBsb2dzICAodGFkYTogYW5zd2VyIFZBUkRBUyk="
t6_done="Vadovas žino, kurį žurnalą tikrinti pirmiausia."

t7_text() {
	lc_say "Prieš valandą sustojo svetainė. Vadovas klausia, kuris žurnalas aplanke logs keistas paskutinis: jame turėtų būti klaidos įrašas."
	lc_goal "Surūšiuok aplanko logs failus pagal keitimo laiką ir įrašyk naujausio failo vardą: answer VARDAS"
}
t7_check() { lc_check_answer auth.log; }
t7_hint="UmVpa2lhIG5hdWRvdGkgcGFyaW5rdGlzIC1sIGlyIC10Lg=="
t7_solution="bHMgLWx0IGxvZ3MgICh0YWRhOiBhbnN3ZXIgVkFSREFTKQ=="
t7_done="Dabar žinai, kuriame žurnale ieškoti klaidos."

t8_text() {
	lc_say "Kolega nori pamatyti paties aplanko /etc savininką ir leidimus. Bet kai jis bando, ekranas prisipildo šimtais failų, o jam reikia tik vienos eilutės."
	lc_goal "Parodyk vieną eilutę su paties aplanko /etc informacija."
}
t8_check() { lc_check_ls ld /etc; }
t8_hint="UmVpa2lhIG5hdWRvdGkgcGFyaW5rdGlzIC1sIGlyIC1kLg=="
t8_solution="bHMgLWxkIC9ldGM="
t8_done="Dabar kolega mato paties aplanko savininką ir leidimus."

t9_text() {
	lc_say "Aplanką archive reikia perkelti į kitą serverį. Prieš tai vadovas prašo viso sąrašo: visų poaplankių ir failų juose."
	lc_goal "Viena komanda parodyk aplanko archive ir visų jo poaplankių turinį."
}
t9_check() { lc_check_ls R "$LC_SANDBOX/archive"; }
t9_hint="UmVpa2lhIG5hdWRvdGkgcGFyaW5rdMSvIC1SLg=="
t9_solution="bHMgLVIgYXJjaGl2ZQ=="
t9_done="Turi viso archyvo sąrašą."

t10_text() {
	lc_say "Archyvą reikia išsiųsti klientui. Kolega prisimena, kad kažkuriame aplanko archive poaplankyje paliko paslėptą nustatymų failą .env. Siųsti jo negalima."
	lc_goal "Rask, kuriame aplanke yra failas .env, ir įrašyk to aplanko vardą: answer APLANKAS"
}
t10_check() { t10_folder_ok; }
t10_hint="UmVpa2lhIG5hdWRvdGkgcGFyaW5rdGlzIC1hIGlyIC1SLg=="
t10_solution="bHMgLWFSIGFyY2hpdmUgICh0YWRhOiBhbnN3ZXIgQVBMQU5LQVMp"
t10_done="Radai failą. Kolega jį ištrins prieš siųsdamas archyvą."
