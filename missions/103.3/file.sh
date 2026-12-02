# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111  # variables are read by lib/shell.sh; Lithuanian quotes are intentional
# Mission "file" (LPIC-1 103.3). Student-facing text is Lithuanian; all names are English.
# Options and situations: agy research 2026-12-02, only options used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# A hint is one short sentence naming what is needed, e.g. „Reikia naudoti parinktį -p.“ -- never the full command.
MISSION_TITLE="Komanda file"
MISSION_TASKS=3
MISSION_VERSION=1
MISSION_ORDER=100

# Time helper for the sandbox: a touch -t stamp N days ago (works with GNU and uutils touch).
_days_ago() { printf '%(%Y%m%d%H%M)T' $(($(printf '%(%s)T' -1) - $1 * 86400)); }

# Sandbox: $1 -- sandbox folder (~/practice/file), $2 -- state folder.
mission_setup() {
	local d=$1
	mkdir -p "$d/incoming" "$d/downloads"
	printf 'Atsarginė kopija\n' | gzip -c > "$d/incoming/backup_01"
	printf 'archyvas\n' | bzip2 -c > "$d/incoming/package.tar.gz"
	printf 'Pastabos\n' > "$d/downloads/notes.txt"
	printf 'id,name\n1,Jonas\n' > "$d/downloads/data.csv"
	cp "$(type -P true)" "$d/downloads/photo.jpg"
}

# "Ką išmokai" list: command<TAB>short description.
mission_learned() {
	printf '%s\t%s\n' \
		"file backup_01" "kas tai per failas" \
		"file package.tar.gz" "ar plėtinys sako tiesą" \
		"file downloads/*" "visų failų tipai"
}

t1_text() {
	lc_say "Į aplanką incoming kažkas įkėlė failą backup_01 be plėtinio. Niekas nežino, kas tai."
	lc_goal "Sužinok, koks tai failas, ir įrašyk pirmą žodį, kurį parodo komanda: answer ŽODIS"
}
t1_check() {
	local s=$LC_SANDBOX
	lc_check_answer gzip
}
t1_hint="UmVpa2lhIG5hdWRvdGkga29tYW5kxIUgZmlsZS4="
t1_solution="ZmlsZSBpbmNvbWluZy9iYWNrdXBfMDEgICh0YWRhOiBhbnN3ZXIgxb1PRElTKQ=="
t1_done="Tai glaudintas gzip failas."

t2_text() {
	lc_say "Archyvas incoming/package.tar.gz neišsiskleidžia: tar rodo klaidą."
	lc_goal "Patikrink, koks tai failas iš tikrųjų, ir įrašyk pirmą žodį: answer ŽODIS"
}
t2_check() {
	local s=$LC_SANDBOX
	lc_check_answer bzip2
}
t2_hint="UmVpa2lhIG5hdWRvdGkga29tYW5kxIUgZmlsZS4="
t2_solution="ZmlsZSBpbmNvbWluZy9wYWNrYWdlLnRhci5neiAgKHRhZGE6IGFuc3dlciDFvU9ESVMp"
t2_done="Plėtinys klaidino: tai bzip2 failas."

t3_text() {
	lc_say "Aplanke downloads vienas failas atrodo kaip nuotrauka, bet antivirusinė programa sako, kad tai programa."
	lc_goal "Patikrink visų downloads failų tipus viena komanda ir įrašyk, kuris failas yra programa: answer VARDAS"
}
t3_check() {
	local s=$LC_SANDBOX
	lc_check_answer photo.jpg
}
t3_hint="UmVpa2lhIG5hdWRvdGkgZmlsZSBzdSDFvnZhaWfFvmR1dGUgKi4="
t3_solution="ZmlsZSBkb3dubG9hZHMvKiAgKHRhZGE6IGFuc3dlciBWQVJEQVMp"
t3_done="photo.jpg -- programa, ne nuotrauka."
