# Mini-projet préparatoire — Le châssis PHA chez les cyanobactéries

Projet préparatoire au stage CyaPHAii (CEA/Genoscope, février 2027).

**Question posée** : quelles souches de cyanobactéries possèdent, dans leur
génome, un jeu complet de gènes de biosynthèse des PHA (polyhydroxyalcanoates) ?

Une précision de méthode qui vaut pour tout le dépôt : trouver un gène homologue
par similarité de séquence est une **prédiction**, pas une preuve de fonction.
Ce travail sert à prioriser des candidats, pas à conclure qu'une souche produit
du PHA. Seule l'expérimentation tranche.

## Ouvrir l'environnement de travail

Ce dépôt contient un *devcontainer* : une description de l'environnement Linux
dans lequel le code doit tourner. GitHub Codespaces le lit et construit
automatiquement une machine avec les bons outils installés.

1. Sur la page GitHub du dépôt : bouton vert **Code** → onglet **Codespaces** →
   **Create codespace on main**.
2. Attendre la construction. Le premier démarrage prend 5 à 10 minutes, le temps
   que conda installe l'environnement. Les suivants sont quasi immédiats.
3. Un terminal s'ouvre, avec l'environnement `genomics` déjà activé.

Vérification que tout est en place :

```bash
datasets --version
blastn -version
python -c "import Bio; print(Bio.__version__)"
```

**Important** : arrêter le codespace après chaque séance (menu en bas à gauche →
*Stop current codespace*). Le quota gratuit est de 120 heures-cœur par mois, soit
environ 60 heures sur une machine à 2 cœurs, décomptées tant que le codespace
tourne, même inutilisé.

## Récupérer les données

Les génomes ne sont pas versionnés dans git — un dépôt n'est pas fait pour
stocker des séquences. Ils se retéléchargent en une commande :

```bash
bash scripts/download_genomes.sh
```

Le script lit `genomes.tsv`, télécharge chaque assemblage depuis le NCBI,
décompresse les archives et vérifie les sommes MD5. Il ignore les génomes déjà
présents, donc le relancer ne coûte rien.

Pour ajouter une souche au jeu de données, ajouter une ligne à `genomes.tsv` et
relancer le script.

## Génomes de référence

| Nom court | Accession | Souche | Rôle |
| --- | --- | --- | --- |
| `synechocystis` | GCF_000009725.1 | *Synechocystis* sp. PCC 6803 | Référence positive, voie PHB caractérisée |
| `synechococcus` | GCF_000012525.1 | *Synechococcus elongatus* PCC 7942 | Statut PHA à vérifier, pas à présumer |
| `arthrospira` | GCF_026000695.1 | *Limnospira (Arthrospira) platensis* NIES-39 | Référence positive, PhaC de classe III |

Les trois sont des assemblages **RefSeq** (préfixe `GCF_`), donc annotés par le
même pipeline NCBI. C'est une condition nécessaire pour comparer des génomes
entre eux : une annotation hétérogène produit des différences qui viennent de
l'annotation, pas de la biologie.

*Limnospira platensis* est le nom actuel de la souche anciennement nommée
*Arthrospira platensis* NIES-39. Les deux désignent le même organisme.

## Organisation des dossiers

```
.devcontainer/   description de l'environnement Codespaces
scripts/         scripts d'analyse, un par étape
data/raw/        génomes téléchargés (non versionné)
results/         tableaux et figures produits (non versionné)
genomes.tsv      liste des assemblages à télécharger
environment.yml  dépendances conda
```

## Gènes cibles

Séquences de référence de *Synechocystis* sp. PCC 6803, point de départ des
recherches d'homologues :

| Gène | Locus tag historique | Locus tag RefSeq | Protéine | Fonction |
| --- | --- | --- | --- | --- |
| `phaE` | slr1829 | SGL_RS06265 | WP_010872059.1 | PHA synthase, seconde sous-unité (classe III) |
| `phaC` | slr1830 | SGL_RS06270 | WP_041425936.1 | PHA synthase, sous-unité catalytique |
| `phaA` | slr1993 | SGL_RS08620 | WP_223211359.1 | β-cétothiolase |
| `phaB` | slr1994 | SGL_RS08625 | WP_010872512.1 | Acétoacétyl-CoA réductase (NADPH) |

Les synthases de classe III ne sont actives qu'en association PhaE-PhaC, d'où la
nécessité de chercher les deux.

Les gènes forment deux paires adjacentes à deux endroits distincts du
chromosome, et non un opéron unique : `slr1829`-`slr1830` d'un côté,
`slr1993`-`slr1994` de l'autre. Cette synténie partielle est un signal utile
pour juger de la crédibilité d'un candidat chez une autre souche.

### Attention aux identifiants

RefSeq a renuméroté les gènes de *Synechocystis*. Les identifiants historiques
attribués par Kazusa (`slrXXXX`, `sllXXXX`), ceux qu'emploie toute la
littérature, se trouvent dans le qualifier `old_locus_tag` du fichier GenBank,
tandis que `locus_tag` porte les identifiants NCBI (`SGL_RS...`). Une recherche
qui n'interroge que `locus_tag` ne trouvera donc aucun gène cité dans un
article. Tout tableau de résultats doit porter les deux.
