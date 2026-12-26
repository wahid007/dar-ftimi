# Ce que chaque porte a refusé

Une porte que l'on n'a jamais vue fermée n'existe pas.

| Porte | Ce que j'ai envoyé | Ce qu'elle a répondu | Lien |
| --- | --- | --- | --- |
| Essais | `/tournees` au lieu de `/tournee` : la liste s'ouvrait à tous | « Il faut le mot de passe » ne passe plus | [demande nº 2](https://github.com/wahid007/la-tournee/pull/2) |
| `main` fermée | La fusion de cette même demande | GitHub refuse la fusion | [demande nº 2](https://github.com/wahid007/la-tournee/pull/2) |
| Secrets | Une clé inventée, puis un commit « Oups » qui l'efface | 1 secret trouvé, dans l'histoire | [demande nº 4](https://github.com/wahid007/la-tournee/pull/4) |
| Code | Le mode de l'atelier, laissé par Skander | Alerte grave, `py/flask-debug`. Fermée par la réparation | [demande nº 5](https://github.com/wahid007/la-tournee/pull/5) |
| Image | Werkzeug 3.0.1, la version de Skander | CVE-2024-34069, grave, réparée en 3.0.3 | [demande nº 7](https://github.com/wahid007/la-tournee/pull/7) |
| Origine, sur le serveur | La toute première version, sans signature | « Origine non prouvée, je ne lance pas » | Journal de `suivre-la-tournee`, 10/12/2026 |
| L'heure | Une version envoyée à 11 h 20 | Prise à 14 h, à la première minute | Journal de `suivre-la-tournee`, 11/12/2026 |

Failles graves réparables dans l'image : 2 avant, 0 après.
