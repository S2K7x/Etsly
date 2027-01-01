#!/bin/sh
# Assemble des captures : sh outils/mosaique.sh sortie.png colonnes a.png b.png …
O=$1; C=$2; shift 2; N=$#; L=$(( (N + C - 1) / C )); I=""; F=""; K=0
for f in "$@"; do I="$I -i $f"; F="$F[$K:v]scale=360:-1[v$K];"; K=$((K+1)); done
T=""; K=0; while [ $K -lt $N ]; do T="$T[v$K]"; K=$((K+1)); done
P=""; K=0; while [ $K -lt $N ]; do X=$((K%C*370)); Y=$((K/C*730)); P="$P${P:+|}${X}_${Y}"; K=$((K+1)); done
ffmpeg -loglevel error -y $I -filter_complex "$F${T}xstack=inputs=$N:layout=$P:fill=black" -frames:v 1 "$O"
