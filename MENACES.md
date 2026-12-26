# Ce qui peut arriver à La Tournée

Relu à chaque nouvelle porte, et au moins deux fois par an.

| Porte | Et si… | Grave ? | À la portée de tous ? | État |
| --- | --- | --- | --- | --- |
| Noter un repas déposé | un programme visitait le lien | **le pire** | oui, sans le vouloir | réparé : `test_regarder_un_lien_ne_change_rien` |
| `/calendrier.ics` | on n'était pas bénévole | oui | oui | réparé : `test_le_calendrier_ne_s_ouvre_pas_sans_jeton` |
| `/calendrier.ics` | un téléphone était perdu | oui | non | réparé : le calendrier ne dit plus ni l'adresse, ni la clé |
| Une page ajoutée demain | on oubliait de la fermer | oui | oui | réparé : tout est fermé, sauf une liste de quatre adresses |
| `/console` | on trouvait le code | oui | non | réparé : elle n'existe plus en service |
| Le mot de passe | il était écrit dans le code | oui | oui | réparé : tiré au hasard sur le serveur, le site ne démarre pas sans lui |
| Bibliothèques et image | elles avaient une faille connue | oui | oui | contrôlé à chaque envoi, et chaque lundi |
| Le serveur | une autre image prenait la place de la nôtre | oui | non | réparé : origine vérifiée, et une alerte si une image inconnue tourne |

## Ce que nous savons, et n'avons pas réparé

- Douze bénévoles partagent un mot de passe. On ne sait pas qui a noté une visite, et il faut le changer à chaque départ. Un nom par personne,
  avant le 01/03/2027.
- La liste dit où est la clé. Elle dira « demander à Samia », avant le 15/01/2027.
- Rien ne limite les essais de mot de passe. Accepté : il est tiré au hasard, sur 32 signes. À relire en juin 2027.
- Le veilleur vit sur la même machine que le site, et les sauvegardes aussi. Une copie ailleurs, avant le 01/02/2027.
