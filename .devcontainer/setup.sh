#!/usr/bin/env bash
# Cree l'environnement conda "genomics" a la creation du codespace.
# Ne s'execute qu'une fois, pas a chaque ouverture.
set -euo pipefail

echo ">>> Creation de l'environnement conda 'genomics' (5 a 10 minutes)..."
conda env create -f environment.yml

# "conda activate" n'est pas un programme mais une fonction shell : elle n'existe
# qu'une fois charge le bloc d'initialisation que "conda init" ecrit dans
# ~/.bashrc. Ce bloc doit donc etre en place AVANT notre ligne d'activation,
# sinon bash tente d'activer l'environnement avant de savoir comment faire.
conda init bash

# Supprime une eventuelle ligne d'activation deja presente, puis la remet a la
# fin du fichier, donc apres le bloc ecrit par conda init. L'ordre des lignes
# d'un fichier de configuration shell compte autant que leur contenu.
sed -i '/^conda activate genomics$/d' ~/.bashrc
echo "conda activate genomics" >> ~/.bashrc

echo ">>> Termine. Verification des versions :"
# shellcheck disable=SC1091
source "$(conda info --base)/etc/profile.d/conda.sh"
conda activate genomics
datasets --version
blastn -version | head -1
python -c "import Bio; print('biopython', Bio.__version__)"
