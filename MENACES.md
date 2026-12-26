# Ce qui peut arriver à Dar Ftimi

Relu à chaque nouvelle porte, et au moins deux fois par an.

| Porte | Et si… | Grave ? | À la portée de tous ? | État |
| --- | --- | --- | --- | --- |
| `/reservations/:numero` | on changeait le numéro | oui | oui | réparé, avec un test |
| `/admin/export` | on n'était pas Nadia | oui | oui | réparé, avec un test |
| `/etat` | un inconnu la lisait | non | oui | réparé, avec un test |
| `/retrouver` | le nom contenait une commande | oui | oui | réparé, avec un test |
| Message pour Nadia | il contenait du code | oui | oui | réparé, avec un test |
| Bibliothèques et image | elles avaient une faille connue | oui | oui | réparé, contrôlé à chaque envoi |
| Mot de passe de Nadia | on le devinait | oui | oui | frein posé ; Nadia en choisit un autre cette semaine |
| Le compte de la base | une injection revenait | oui | non | un compte sans tous les droits, avant le 01/03/2027 |

## Ce que nous savons, et n'avons pas réparé

- Le compte de la base a tous les droits. Avant le 01/03/2027.
- Le frein compte par adresse : cent machines peuvent essayer cent fois plus. Accepté, le mot de passe est long.
- Le journal garde l'heure de chaque visite pendant quelques semaines. Nadia le sait.
