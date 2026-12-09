# Git A3 · Contrôle des sauvegardes d’Inscriptions

- URL de notre dépôt GitHub public
- Participant 1 · Nom : CHIBANE · Prénom : Eva · Compte GitHub : evzs
- Participant 2 · Nom : RASOANAIVO · Prénom : Rija · Compte GitHub : rija-rasoanaivo

## Partie 1 · Version figée à 11 h 50

### Q1 · Travail avec l’IA
Nous avons utilisé un assistant IA pour comprendre la consigne, répartir le travail et rédiger le script scripts/verifier-sauvegardes.sh ainsi que les trois tests de tests/test-controle.sh. Il nous a aussi aidés à diagnostiquer les erreurs de Git et du test.

Nous n'avons pas repris ses réponses sans les vérifier. Il nous a donné un script présenté comme déjà testé, mais la version que nous avions réellement récupérée n'acceptait le 4ᵉ argument que dans la validation du début: le bloc awk ignorait le journal des restaurations. Le test s'arrêtait en silence à son 4ᵉ cas à cause de set -eu et de grep -Fxq. Nous avons trouvé la cause en lisant notre script et la sortie de cat -A config/services-production.txt, puis nous avons corrigé et relancé les tests nous-mêmes.

Ce que nous avons gardé de l'IA: la structure de la correction (liste de fichiers passée à awk, lecture du journal des restaurations, clé identifiant + service). Ce que nous avons vérifié nous-mêmes: les résultats des commandes, les codes de retour et les textes exacts attendus par les tests.

### Q2 · Commits et pull request
Le travail est réparti en deux branches:

    controle/inscriptions (A): ajout de inscriptions dans config/services-production.txt et modification de scripts/verifier-sauvegardes.sh (commit 525466d, « Changement passage arguments »).

    tests/inscriptions (B): ajout des trois tests dans tests/test-controle.sh (commit 41b71d0), après fusion de la branche de A (commit a4df152).

    Commit f885201 sur tests/inscriptions: correction du script de A, qui ne traitait pas encore le journal des restaurations. (Eva C.)

    Merge vers main: 09d85d4

Chaque relecture s'est faite sur git diff avant le commit. 
Nous avons conservé l'historique d'origine: les tags v1.0.0 et v1.1.0 et les commits antérieurs sont inchangés.

### Q3 · Décision de livraison

- SHA du code testé : f885201
| Commande | Fichier de restauration | Résultat attendu | Code retour |
|---|---|---|---:|
| `bash tests/test-controle.sh` | Aucun | 6 lignes `OK` (3 cas historiques et 3 nouveaux) | `0` |
| `bash scripts/verifier-sauvegardes.sh config/services-production.txt journaux/nuit.tsv production journaux/restaurations-ok.tsv` | `journaux/restaurations-ok.tsv` | `inscriptions : RESTAURATION OK (INS-20261209-001)`<br>`GO : 3/3 sauvegardes OK (production)` | `0` |
| `bash scripts/verifier-sauvegardes.sh config/services-production.txt journaux/nuit.tsv production journaux/restaurations-absentes.tsv` | `journaux/restaurations-absentes.tsv` | `inscriptions : RESTAURATION ABSENTE (INS-20261209-001)`<br>`STOP : 2/3 sauvegardes OK (production)` | `1` |
| `bash scripts/verifier-sauvegardes.sh config/services-production.txt journaux/nuit.tsv production journaux/restaurations-echec.tsv` | `journaux/restaurations-echec.tsv` | `inscriptions : RESTAURATION ECHEC (INS-20261209-001)`<br>`STOP : 2/3 sauvegardes OK (production)` | `1` |

Les sauvegardes de nuit sont `portail : OK (00:50)`, `connexion : OK (01:07)` et `inscriptions : OK (01:15)`.

Décision : GO la livraison du contrôle. La nuit du 9 décembre 2026 est `GO` pour la production, avec la restauration réussie de l'identifiant `INS-20261209-001`. Les trois comportements attendus (GO, STOP sans preuve, STOP en échec) sont obtenus avec les codes 0, 1 et 1.

## Partie 2 · Reprise de notre fonctionnalité

- https://github.com/evzs/A3-S4-inscriptions-tp
3eb1040b3a88267398974c395a8f83ce35e3cc95
- https://github.com/evzs/A3-S4-inscriptions-tp/tree/incident

### Q4 · Hypothèse et reproduction

Nous supposons que le rapport annonce GO parce que le contrôle retient la restauration réussie en recette à 03:25, au lieu de celle échouée en production à 03:00, pour le même identifiant INS-20261209-001. Le contrôle pourrait donc sélectionner une preuve sans filtrer correctement l’environnement. Pour vérifier cette hypothèse, nous rejouerons le journal du ticket sur la version du matin en demandant l’environnement production
- Commande et résultat réellement observé sur la version du matin

Révision du matin testée : `3eb1040b3a88267398974c395a8f83ce35e3cc95`

Commande exécutée :
```bash
bash scripts/verifier-sauvegardes.sh config/services-production.txt journaux/nuit.tsv production journaux/restaurations-ticket.tsv
```

Résultat réellement observé :
```text
portail : OK (00:50)
connexion : OK (01:07)
inscriptions : OK (01:15)
inscriptions : RESTAURATION ECHEC (INS-20261209-001)
STOP : 2/3 sauvegardes OK (production)
Code de sortie : 1
```

### Q5 · Changement repris
- **Point de départ**: branche `incident` créée depuis `livraison-matin`
  (SHA figé `<SHA 11 h 50>`). Les changements du matin sont repris tels
  quels, sans modification: contrôle Inscriptions, quatrième argument,
  trois tests existants plus trois tests de restauration.
- **Ajouts de la partie 2**:
  - `<Prénom A>`: test montrant qu'une preuve de recette n'est pas
    retenue en production (commit `<SHA>`).
  - `<Prénom B>`: fonction `afficher_rapport` dans
    `scripts/afficher-rapport.sh`,


### Q6 · Décision pour l’équipe de garde

- **Ticket** (`journaux/restaurations-ticket.tsv`, environnement `production`):
  verdict STOP, code 1. Pour `INS-20261209-001`, la ligne de production
  indique un échec de restauration (03:00). La ligne de recette indique
  une réussite (03:25), mais elle ne compte pas pour la production.
- **Témoin sain** (`journaux/restaurations-temoin.tsv`):
  verdict GO, code 0, avec une restauration réussie en production pour
  `INS-20261209-001`.
- Version rejouée: `<SHA de incident>`, après réunion des deux contributions.
Nous ne lançons pas la restauration d'Inscriptions en production.
La preuve manquante est une restauration réussie de `INS-20261209-001`
dans l'environnement production. Le seul essai en production a échoué,
et la réussite concerne la recette.

## Vérification finale

- [ x ] Notre dépôt GitHub et ses branches s’ouvrent sans connexion.
- [ x ] LIVRABLE.md est sur main avec les deux parties et les six réponses.
- [ x ] Les SHA, la pull request et les résultats cités sont consultables.
- [ x ] La branche du matin pointe toujours sur le SHA figé à 11 h 50.
- [ x ] Le dépôt contient seulement des données fictives et des preuves du TP.
- [ x ] J’ai envoyé le lien avant 12 h 50 et conservé la référence du formulaire.


