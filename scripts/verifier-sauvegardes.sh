#!/usr/bin/env bash
set -u

if [[ $# -ne 3 && $# -ne 4 ]]; then
    printf 'Usage : bash %s INVENTAIRE JOURNAL ENVIRONNEMENT [JOURNAL_RESTAURATIONS]\n' "$0" >&2
    exit 2
fi

inventaire=$1
journal=$2
environnement=$3
restaurations=${4:-}
if [[ ! -r "$inventaire" || ! -r "$journal" ]]; then
    printf 'Inventaire ou journal illisible.\n' >&2
    exit 2
fi
if [[ -n "$restaurations" && ! -r "$restaurations" ]]; then
    printf 'Journal des restaurations illisible.\n' >&2
    exit 2
fi

fichiers=("$inventaire" "$journal")
if [[ -n "$restaurations" ]]; then
    fichiers+=("$restaurations")
fi

awk -F '\t' -v environnement="$environnement" -v restaurations="$restaurations" '
    FILENAME == ARGV[1] {
        if ($0 != "" && !($0 in attendu)) {
            attendu[$0] = 1
            ordre[++nombre] = $0
        }
        next
    }

    restaurations != "" && FILENAME == ARGV[3] {
        if ($2 == environnement) {
            cle = $3 SUBSEP $4
            if (!(cle in rheure) || $1 >= rheure[cle]) {
                rheure[cle] = $1
                rstatut[cle] = $5
            }
        }
        next
    }

    $3 in attendu && $2 == environnement {
        if (!($3 in heure) || $1 >= heure[$3]) {
            heure[$3] = $1
            statut[$3] = $4
            ident[$3] = $5
        }
    }

    END {
        if (nombre == 0) {
            print "Inventaire vide." > "/dev/stderr"
            exit 2
        }
        for (i = 1; i <= nombre; i++) {
            service = ordre[i]
            if (service in statut) {
                printf "%s : %s (%s)\n", service, statut[service], heure[service]
                if (service == "inscriptions") {
                    if (statut[service] == "OK") {
                        cle = service SUBSEP ident[service]
                        if (!(cle in rstatut)) {
                            printf "%s : RESTAURATION ABSENTE (%s)\n", service, ident[service]
                        } else if (rstatut[cle] != "OK") {
                            printf "%s : RESTAURATION %s (%s)\n", service, rstatut[cle], ident[service]
                        } else {
                            printf "%s : RESTAURATION OK (%s)\n", service, ident[service]
                            succes++
                        }
                    }
                } else if (statut[service] == "OK") {
                    succes++
                }
            } else {
                printf "%s : ABSENT\n", service
            }
        }
        printf "%s : %d/%d sauvegardes OK (%s)\n",
            succes == nombre ? "GO" : "STOP", succes, nombre, environnement
        exit (succes == nombre ? 0 : 1)
    }
' "${fichiers[@]}"
