# shellcheck shell=bash
# shellcheck disable=SC2034,SC1111,SC2016  # variables are read by lib/shell.sh; Lithuanian quotes are intentional
# Mission "subst" (LPIC-1 103.4): command substitution $(...). Student-facing text is Lithuanian; all names are English.
# Forms and situations: agy research 2026-12-06 (two rounds), only forms used at work.
# A step describes a work situation (lc_say) and the goal (lc_goal): no theory, never the command.
# After the 1st wrong attempt a tiny hint (tN_hint), after the 2nd the command (tN_solution); both base64.
# A hint must stand on its own: never refer to an earlier step.
# Checks look at the resulting files first and at the command line only where the file cannot show the form.
MISSION_TITLE="Rezultatas komandos viduje"
MISSION_TASKS=3
MISSION_VERSION=1
MISSION_ORDER=70

# Sandbox: $1 -- sandbox folder (~/practice/subst), $2 -- state folder.
mission_setup() {
	local d=$1
	mkdir -p "$d/conf"
	printf 'port=5432\n' > "$d/conf/db.conf"
	printf 'port=8080\n' > "$d/app.conf"
}

mission_learned() {
	printf '%s\t%s\n' \
		"tar -czf conf-\$(date +%F).tar.gz conf/" "data archyvo varde" \
		"echo \"Kernel: \$(uname -r)\" >> report.txt" "rezultatas tekste" \
		"cp app.conf app.conf.\$(date +%F)" "kopija su data"
}

# _dated PREFIX SUFFIX: a file named PREFIX<today or yesterday>SUFFIX exists (a run may cross midnight).
_dated() {
	local s=$LC_SANDBOX today yesterday
	today=$(date +%F); yesterday=$(date -d yesterday +%F 2> /dev/null || echo none)
	[ -e "$s/$1$today$2" ] || [ -e "$s/$1$yesterday$2" ]
}

t1_text() {
	lc_say "Kasdien daroma aplanko conf kopija. Kad kopijos nesusimaišytų, archyvo varde turi būti šiandienos data, pvz., conf-2026-12-06.tar.gz. Datos ranka nerašyk."
	lc_goal "Sukurk archyvą conf-DATA.tar.gz iš aplanko conf; datą įrašyk su \$(date +%F)."
}
t1_check() {
	lc_used tar || return
	lc_line_has '$(' && _dated conf- .tar.gz
}
t1_hint="RGF0xIUgxK8gdmFyZMSFIMSvcmHFoW8gJChkYXRlICslRiku"
t1_solution="dGFyIC1jemYgY29uZi0kKGRhdGUgKyVGKS50YXIuZ3ogY29uZi8="
t1_done="Archyvo varde -- šiandienos data."

t2_text() {
	lc_say "Rengi serverio ataskaitą report.txt. Joje turi būti eilutė su branduolio versija, pvz., „Kernel: 6.8.0-45-generic“. Versiją turi įrašyti pati komanda uname -r."
	lc_goal "Failo report.txt gale pridėk eilutę „Kernel: VERSIJA“; versiją įrašyk su \$(uname -r)."
}
t2_check() {
	local s=$LC_SANDBOX
	{ lc_used echo || lc_used printf; } || return
	lc_line_has '$(' && grep -qF "Kernel: $(uname -r)" "$s/report.txt" 2> /dev/null
}
t2_hint="VGVrc3TEhSByYcWheWsgZHZpZ3Vib3NlIGthYnV0xJdzZTogdmllbmd1Ym9zZSAkKCApIG5ldmVpa2lhLg=="
t2_solution="ZWNobyAiS2VybmVsOiAkKHVuYW1lIC1yKSIgPj4gcmVwb3J0LnR4dA=="
t2_done="Ataskaitoje -- tikra branduolio versija."

t3_text() {
	lc_say "Prieš keičiant app.conf reikia jo kopijos, kurios varde būtų data, pvz., app.conf.2026-12-06."
	lc_goal "Nukopijuok app.conf į app.conf.DATA; datą įrašyk su \$(date +%F)."
}
t3_check() {
	lc_used cp || return
	lc_line_has '$(' && _dated app.conf. ""
}
t3_hint="TmF1am8gZmFpbG8gdmFyZGUgcGFyYcWheWsgYXBwLmNvbmYuJChkYXRlICslRiku"
t3_solution="Y3AgYXBwLmNvbmYgYXBwLmNvbmYuJChkYXRlICslRik="
t3_done="Kopija su data paruošta."
