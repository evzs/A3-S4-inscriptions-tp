#!/usr/bin/env bash
set -eu

controle=scripts/verifier-sauvegardes.sh
inventaire=tests/fixtures/services-initial.txt

resultat=$(bash "$controle" "$inventaire" tests/fixtures/production-ok.tsv production)
printf '%s\n' "$resultat" | grep -Fxq 'GO : 2/2 sauvegardes OK (production)'
printf 'OK : les deux sauvegardes attendues sont présentes.\n'

code=0
resultat=$(bash "$controle" "$inventaire" tests/fixtures/production-incomplete.tsv production) || code=$?
[[ "$code" -eq 1 ]]
printf '%s\n' "$resultat" | grep -Fxq 'connexion : ABSENT'
printf '%s\n' "$resultat" | grep -Fxq 'STOP : 1/2 sauvegardes OK (production)'
printf 'OK : un service absent déclenche STOP.\n'

code=0
resultat=$(bash "$controle" "$inventaire" tests/fixtures/production-echec.tsv production) || code=$?
[[ "$code" -eq 1 ]]
printf '%s\n' "$resultat" | grep -Fxq 'connexion : ECHEC (01:07)'
printf '%s\n' "$resultat" | grep -Fxq 'STOP : 1/2 sauvegardes OK (production)'
printf 'OK : le dernier échec du service déclenche STOP.\n'


inventaire_prod=config/services-production.txt
nuit=journaux/nuit.tsv

resultat=$(bash "$controle" "$inventaire_prod" "$nuit" production journaux/restaurations-ok.tsv)
printf '%s\n' "$resultat" | grep -Fxq 'inscriptions : RESTAURATION OK (INS-20261209-001)'
printf '%s\n' "$resultat" | grep -Fxq 'GO : 3/3 sauvegardes OK (production)'
printf 'OK : une restauration réussie pour le bon identifiant donne GO.\n'

code=0
resultat=$(bash "$controle" "$inventaire_prod" "$nuit" production journaux/restaurations-absentes.tsv) || code=$?
[[ "$code" -eq 1 ]]
printf '%s\n' "$resultat" | grep -Fxq 'inscriptions : RESTAURATION ABSENTE (INS-20261209-001)'
printf '%s\n' "$resultat" | grep -Fxq 'STOP : 2/3 sauvegardes OK (production)'
printf 'OK : une preuve pour un autre identifiant donne STOP.\n'

code=0
resultat=$(bash "$controle" "$inventaire_prod" "$nuit" production journaux/restaurations-echec.tsv) || code=$?
[[ "$code" -eq 1 ]]
printf '%s\n' "$resultat" | grep -Fxq 'inscriptions : RESTAURATION ECHEC (INS-20261209-001)'
printf '%s\n' "$resultat" | grep -Fxq 'STOP : 2/3 sauvegardes OK (production)'
printf 'OK : une restauration en échec donne STOP.\n'

code=0
resultat=$(bash "$controle" config/services-production.txt journaux/nuit.tsv production journaux/restaurations-ticket.tsv) || code=$?
[[ "$code" -eq 1 ]]
printf '%s\n' "$resultat" | grep -Fxq 'inscriptions : RESTAURATION ECHEC (INS-20261209-001)'
printf '%s\n' "$resultat" | grep -Fxq 'STOP : 2/3 sauvegardes OK (production)'
printf 'OK : une preuve de recette ne remplace pas un échec en production.\n'
