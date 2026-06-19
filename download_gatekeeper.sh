#!/bin/bash

# 1. Descargar el catálogo completo desde la API de Homebrew
curl -s "https://formulae.brew.sh/api/cask.json" | jq -c '.[] | select(
  (.deprecation_reason != null and (.deprecation_reason | ascii_downcase | contains("gatekeeper"))) or 
  (.disabled_reason != null and (.disabled_reason | ascii_downcase | contains("gatekeeper")))
)' | while read -r cask_json; do

  # 2. Extraer el nombre (token) y su primera letra
  token=$(echo "$cask_json" | jq -r '.token')
  first_letter=$(echo "$token" | cut -c1)

  echo "Descargando y saneando: $token"

  # 3. Descargar el archivo Ruby original
  curl -s "https://raw.githubusercontent.com/Homebrew/homebrew-cask/main/Casks/${first_letter}/${token}.rb" -o "Casks/${token}.rb"

  # 4. Limpieza segura con Perl (Evita archivos vacíos en macOS)
  if [ -f "Casks/${token}.rb" ]; then
    perl -i -ne 'print unless /deprecate!|disable!|deprecation_reason|disable_reason/' "Casks/${token}.rb"
  fi

done
