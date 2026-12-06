#!/bin/sh
# Exemplos de uso do ARA 307.
# Rode da raiz do projeto (depois de `make`):
#   sh examples/exemplos.sh

BIN=./bin/ara307

"$BIN" "media de 2, 4, 6, 8"
echo
"$BIN" "desvio padrao de 2, 4, 4, 4, 5, 5, 7, 9"
echo
"$BIN" "regressao de [1, 2, 3] e [2, 3, 4]"
echo
"$BIN" "raiz de x^2 - 4 entre 0 e 3"
echo
"$BIN" "integral de x^2 de 0 a 1"
echo
"$BIN" "probabilidade normal de 1.96"
