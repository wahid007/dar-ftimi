# Ce que je protège

Écrit par : Yosra (exemple de rendu)
Date : 02/12/2026

## 1. L'application

- **La Tournée** dit à douze bénévoles à qui porter un repas, où, et comment entrer. À 14 h, l'association téléphone aux personnes que personne n'a vues.
- Skander l'a écrite, et l'a donnée à l'association, qui me demande de la reprendre. J'ai son accord écrit.
- Ma maison tournera sur mon ordinateur, avec cinq visites inventées.

## 2. Qui perd quoi ?

| Si les données… | Qui est touché, et comment ? |
| --- | --- |
| **sortent** | Cinq personnes âgées, chez elles : on sait qu'elles vivent seules, et où est la clé |
| **sont fausses** | La personne qui attend. Notée « vue », personne ne la cherche avant le lendemain |
| **manquent** | Douze bénévoles dans la rue, à midi. Une liste imprimée les dépanne |

Le pire des trois : **fausses**. Samia l'a dit en premier. Une liste volée se voit un jour ; une visite notée par erreur, jamais.

## 3. Les portes

Essayées le 01/12/2026, sur `localhost`. Le tableau complet est dans `MENACES.md`.

| Porte | Et si… | Ce que j'ai vu | Grave ? |
| --- | --- | --- | --- |
| `/depose/1` | un programme visitait le lien | `curl` suffit : la visite passe à « Déposé » | le pire |
| `/calendrier.ics` | on n'était pas bénévole | 200, sans mot de passe, avec l'adresse et la clé | oui |
| `/console` | on la cherchait | La console de l'atelier répond, avec un code à neuf chiffres | oui |
| Mot de passe | on lisait le code | `bizerte`, écrit dans `application.py` | oui |

## 4. Ce que la chaîne refusera

1. Un changement qui casse un essai. Le premier essai ajouté : regarder un lien ne change rien.
2. Un secret, même effacé depuis : le dépôt sera public.
3. Une faille grave qui a déjà sa réparation.
4. Sur le serveur, une image que la chaîne n'a pas signée.
5. **Le nôtre : aucune nouvelle version entre 11 h et 14 h.**

Elle préviendra seulement, sans bloquer, quand une faille n'a pas encore de réparation. Je la regarde le lundi.

## 5. La première étape, et la suite

- Le premier jour : un titre changé dans mon éditeur arrive tout seul sur la page. Des essais, une image, un serveur qui vient la chercher. Rien de plus.
- Ensuite : fermer `main`, les secrets, puis tout de suite le code, parce que le pire malheur s'y trouve. Les bibliothèques et la signature après.
- Je laisse de côté, exprès : Kubernetes (une coupure de deux minutes est acceptable), un compte par bénévole (utile, mais c'est un autre projet), le robot qui visite le site.
