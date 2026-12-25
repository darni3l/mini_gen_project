#!/usr/bin/env bash
# Telecharge les genomes listes dans genomes.tsv depuis le NCBI.
#
#   Usage : bash scripts/download_genomes.sh
#
# Les donnees ne sont PAS versionnees sur git (voir .gitignore) : ce script est
# ce qui rend l'analyse reproductible. Quiconque clone le depot relance ce
# script et obtient exactement les memes fichiers.
#
#   set -e : arrete le script des qu'une commande echoue
#   set -u : erreur si une variable non definie est utilisee
#   set -o pipefail : un echec au milieu d'un pipe n'est pas masque
set -euo pipefail

RAW_DIR="data/raw"
INCLUDE="genome,gbff,gff3,protein,cds,seq-report"

mkdir -p "$RAW_DIR"

# Charge genomes.tsv en memoire (lignes de commentaire et lignes vides exclues),
# plutot que de le lire dans un pipe : un pipe cree un sous-shell, dans lequel
# un "exit" n'arreterait pas le script principal.
mapfile -t LIGNES < <(grep -v '^#' genomes.tsv | grep -v '^[[:space:]]*$')

for ligne in "${LIGNES[@]}"; do
    IFS=$'\t' read -r name accession comment <<< "$ligne"

    target="$RAW_DIR/$name"

    if [ -d "$target/extracted/ncbi_dataset" ]; then
        echo ">>> $name ($accession) deja present, ignore."
        continue
    fi

    echo ">>> Telechargement de $name - $accession"
    echo "    $comment"
    mkdir -p "$target"

    datasets download genome accession "$accession" \
        --include "$INCLUDE" \
        --filename "$target/$name.zip"

    mkdir -p "$target/extracted"
    unzip -q -o "$target/$name.zip" -d "$target/extracted"

    # Verification d'integrite : chaque archive NCBI contient ses sommes MD5.
    if ( cd "$target/extracted" && md5sum -c --quiet md5sum.txt ); then
        echo "    MD5 : OK"
    else
        echo "    MD5 : ECHEC pour $name - fichier corrompu, relancer." >&2
        exit 1
    fi
done

echo
echo ">>> Tous les genomes sont dans $RAW_DIR. Fichiers cles :"
find "$RAW_DIR" \( -name "*.gbff" -o -name "protein.faa" \) | sort
