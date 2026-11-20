![Chaîne](https://github.com/votre-nom/dar-ftimi-securite/actions/workflows/chaine.yml/badge.svg)

# Dar Ftimi

Le site d'une maison d'hôtes à Tozeur : on y demande une chambre, Nadia lit les demandes.

Cette maison est inventée, pour apprendre. Aucune vraie donnée, aucun vrai mot de passe dans ce dépôt.

## Vérifier le code

```bash
docker build --target essais .
```

## Lancer le site

```bash
docker build -t dar-ftimi .
docker run --rm -p 127.0.0.1:3000:3000 -e ADMIN_MOT_DE_PASSE=essai dar-ftimi
```

Puis <http://localhost:3000>.

## La maison d'essai

```bash
bash outils/maison.sh
```
