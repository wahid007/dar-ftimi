# Livrer Dar Ftimi

Écrit par : Salma
Date : 25 décembre 2026

## 1. La chaîne, en cinq lignes

1. On travaille sur une branche, et on ouvre une demande de fusion.
2. Une machine neuve relit le style et lance les essais, avec une vraie base de données.
3. Une autre construit l'image, l'allume, réserve une chambre et vérifie que Nadia la voit.
4. Après la fusion, l'image est rangée avec un numéro. La chaîne attend une personne.
5. Cette personne dit oui, et le serveur de Nadia prend l'image dans la minute.

## 2. Proposer un changement

Sur sa machine, la même vérification que la chaîne : `docker build --target essais .`

```bash
git switch main && git pull
git switch -c ma-branche
# … le changement …
docker build --target essais .
git add . && git commit -m "Ce que ça change, en une phrase"
git push
gh pr create --fill
bash outils/attendre.sh
gh pr merge --squash --delete-branch
```

## 3. Accepter une livraison

Salma, ou Inès si Salma est absente. Pas la personne qui a écrit le changement, si l'autre est là.

`bash outils/livraison.sh` montre ce qui change pour Nadia. Trois questions avant de répondre :

- Est-ce que je comprends chaque ligne de cette liste ?
- Serai-je encore là dans une heure ?
- Vers quelle version reviendrait-on ? (`journalctl -u suivre-dar-ftimi.service -o cat | grep "En service" | tail -2`, sur le serveur)

On dit non un vendredi après 16 heures, la veille d'une fête, ou si Nadia attend un groupe. On ne perd rien : l'image reste rangée. Mais on répond **le jour même** : une demande oubliée bloque la file.

## 4. Revenir à la version d'avant

Dans le navigateur, sans terminal :

1. Le dépôt, **Deployments**, `production` : l'avant-dernière mise en service réussie. Son passage porte le numéro à noter.
2. **Actions**, **Revenir**, **Run workflow** : le numéro, et la raison en une phrase.
3. Le passage attend : **Review deployments**, cocher `production`, **Approve and deploy**.

Une livraison attendait déjà un accord ? La refuser d'abord : le retour attend derrière elle. `livraison.sh` le fait tout seul.

Avec un terminal :

```bash
gh workflow run revenir.yml -f version=NUMÉRO -f raison="Ce que voit Nadia"
bash outils/livraison.sh accepter "Retour demandé par Nadia"
```

Le site revient dans la minute. **Ensuite**, annuler le changement dans `main` avec `git revert`, sinon la faute revient à la prochaine fusion.

Je l'ai essayé le 25 décembre 2026 : un peu plus d'une minute entre la demande et le retour du site. Le passage est dans **Actions**, **Revenir**.

Ce qui ne revient pas : la base de données. Pour elle, voir la sauvegarde de la formation « Docker ».

## 5. Qui a le droit de quoi

| Travail | Ses droits | Pourquoi |
| --- | --- | --- |
| `essais` | Lire le code | Il lance les bibliothèques des autres : il ne doit rien pouvoir écrire |
| `image` | Lire le code, ranger une image | Il range après l'essai, seulement depuis `main` |
| `livrer` | Déplacer une étiquette | Il ne lance pas de code du dépôt, et attend un accord |
| `revenir` | Déplacer une étiquette | Comme `livrer`, avec le même accord |

Aucun secret dans GitHub. Les mots de passe de Nadia sont nés sur le serveur, dans `/srv/dar-ftimi/secrets`.

## 6. Mes choix

1. **Le serveur vient chercher.** J'ai refusé la connexion SSH depuis GitHub : il aurait fallu ouvrir une porte et confier une clé. On attend une minute de plus, cela me va.
2. **Un accord, même quand je suis seule.** J'ai refusé la livraison automatique après chaque fusion. Dix secondes de lecture évitent de livrer un vendredi soir par habitude.
3. **Un seul numéro, celui du passage.** J'ai refusé les versions 1.2.0 : personne n'installe Dar Ftimi, et choisir un numéro serait un geste de plus.

## Ce que cette chaîne ne voit pas encore

Une bibliothèque avec une faille connue passerait sans un mot. Et personne n'est prévenu si le site s'arrête la nuit.
