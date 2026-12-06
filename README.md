# linux-cli

„Linux“ komandų mokymasis tikrame terminale. Tu dirbi savo virtualiojoje mašinoje, o `learn` po kiekvienos komandos pasako, ar pavyko, ir, jei reikia, padeda.

## Įdiegimas (vieną kartą)

```bash
git clone https://github.com/vaclav-zelenkevic/linux-cli.git ~/linux-cli
~/linux-cli/install.sh
source ~/.profile
```

## Naudojimas

| Komanda | Ką daro |
|---|---|
| `learn` | meniu: tęsti, temos, pažanga (rodyklės ir Enter); baigus užduotį grįžtama į meniu |
| `learn list` | temos, tavo pažanga ir kita užduotis (tekstu) |
| `learn 103.3` | temos užduotys |
| `learn ls` | pradėti arba tęsti užduotį „ls“ |
| `learn ls --reset` | pradėti užduotį iš naujo |
| `learn 103.3 --reset` | visą temą pradėti iš naujo (paklaus patvirtinimo) |
| `learn progress` arba `learn ?` | tavo pažanga |
| `learn progress ls` | užduoties žingsniai ir tavo komandos |
| `learn update` | atsisiųsti naujas užduotis |
| `learn name` | pakeisti vardą (arba mokytojo duotą kodą) |
| `learn send` | išsiųsti rezultatus mokytojui dabar |

Užduoties metu: `hint` (užuomina, antrą kartą -- komanda), `task` (dar kartą parodo žingsnį), `progress` (pažanga), `skip` (praleisti žingsnį), `answer ATSAKYMAS`, `exit` (baigti; progresas išsaugomas).

VM lange užduoties metu šriftas automatiškai padidinamas, o baigus -- grąžinamas.

`learn` nereikalauja `sudo`. Mokytojui siunčiama tik: vardas (arba kodas), kompiuterio vardas, užduotis ir žingsnių skaičius. Nieko daugiau. Dirbama tik aplanke `~/practice`, progresas saugomas `~/.linux-cli`.
