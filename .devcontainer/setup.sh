#!/usr/bin/env bash
# Cree l'environnement conda "genomics" a la creation du codespace.
# Ne s'execute qu'une fois, pas a chaque ouverture.
set -euo pipefail

echo ">>> Creation de l'environnement conda 'genomics' (5 a 10 minutes)..."
conda env create -f environment.yml

# Active automatiquement l'environnement a chaque ouverture d'un terminal.
grep -q "conda activate genomics" ~/.bashrc || echo "conda activate genomics" >> ~/.bashrc

echo ">>> Termine. Verification des versions :"
# shellcheck disable=SC1091
source "$(conda info --base)/etc/profile.d/conda.sh"
conda activate genomics
datasets --version
blastn -version | head -1
python -c "import Bio; print('biopython', Bio.__version__)"
