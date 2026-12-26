# La sécurité de La Tournée

Écrit par : Yosra (exemple de rendu)
Date : 26/12/2026

## Ce que l'on protège

Une liste de personnes âgées qui vivent seules, leur adresse, et la façon d'entrer. Si elle sort, on sait où aller. Si elle est fausse, une
personne tombée attend jusqu'au lendemain : **c'est le pire**. Si elle manque à midi, une liste imprimée la remplace.

## Du commit au serveur

1. Une demande est ouverte. Rien n'entre dans `main` autrement.
2. **Essais** : huit, dont six refont une attaque qui a marché un jour.
3. **Secrets** : toute l'histoire du dépôt est fouillée.
4. **Code** : l'analyse de GitHub bloque un défaut grave.
5. **Image** : construite, essayée dans une vraie maison, puis contrôlée. Une faille grave qui a sa réparation bloque.
6. L'image est rangée, avec son inventaire et la signature de la chaîne.
7. Le serveur vient la chercher, sauf entre 11 h et 14 h. Sans signature, il refuse. Si elle ne démarre pas, il remet la précédente.

Chaque porte a refusé quelque chose : `docs/preuves.md`.

## Vérifier que l'image vient de nous

Avec Docker seulement. La réponse doit être `code 0` :

```bash
docker run --rm ghcr.io/sigstore/cosign/cosign:v3.1.7 verify-attestation --type slsaprovenance1 \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com \
  --certificate-identity https://github.com/wahid007/la-tournee/.github/workflows/chaine.yml@refs/heads/main \
  ghcr.io/wahid007/la-tournee:production > /dev/null; echo "code $?"
```

## Deux choix, et ce que j'ai refusé

1. **Compose plutôt que Kubernetes.** Une machine, douze bénévoles, une liste imprimée en secours. Une coupure de deux minutes la nuit ne gêne
   personne. Kubernetes aurait demandé plus de mémoire, et une personne de plus pour le comprendre.
2. **L'image officielle de Python plutôt qu'une image sans terminal.** Elle pèse un peu plus lourd. Elle passe la porte, et l'équipe n'a qu'une
   seule chose à suivre.

## Signaler un problème

Onglet **Security** du dépôt, « Report a vulnerability ». Nous répondons sous une semaine. N'essayez que votre propre copie, sur `localhost`.
