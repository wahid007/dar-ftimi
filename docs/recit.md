# Ce qui est arrivé

L'exercice du 14/12/2026. Une page, sans coupable. (Exemple : les heures sont inventées, les gestes et les réponses ont été rejoués.)

## En trois phrases

Une image inconnue a pris la place de la nôtre sur le serveur. Les bénévoles n'ont rien vu : elle se conduisait comme la vraie. Elle a tourné
22 minutes, et elle a pu lire la liste, le mot de passe et le jeton.

## Heure par heure

| Heure | Ce que j'ai vu | Ce que j'ai fait |
| --- | --- | --- |
| 20 h 09 | Le téléphone : « Tout marche. Mais un inconnu dit connaître notre serveur. » | Noté la phrase |
| 20 h 10 | Une alerte : « Une image inconnue est en marche. » | Lue trop vite, j'ai cru à une fausse alerte |
| 20 h 11 | | Arrêté `suivre`, gardé les traces |
| 20 h 14 | Le journal du site : rien d'étrange | Cherché une erreur qui n'existait pas, pendant six minutes |
| 20 h 20 | `docker ps` : `la-tournee-intrus` | Compris |
| 20 h 26 | | J'allais remettre notre image seule. La ligne 5 d'`INCIDENT.md` dit : tous les secrets avec |
| 20 h 31 | « le site a redémarré avec eux » | Appelé Samia |

## Ce qui a aidé

- L'alerte a sonné avant la fin du coup de téléphone.
- `INCIDENT.md` était imprimé.

## Ce que je change

- « Qu'est-ce qui tourne ? » devient la première question d'`INCIDENT.md`, avant le journal. Fait le soir même.
- `traces.sh` garde aussi le journal du serveur, pas seulement celui du site. Fait le 15/12/2026.
- La liste ne dira plus où est la clé, mais « demander à Samia ». Avec l'association, avant le 15/01/2027.
