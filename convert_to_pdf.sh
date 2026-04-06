#!/bin/bash
#
# convert_to_pdf.sh - Convierte documentos Office (docx, xlsx, pptx) a PDF
# Uso: bash convert_to_pdf.sh [directorio]
#

set -euo pipefail

DIR="${1:-.}"

if [ ! -d "$DIR" ]; then
    echo "Error: '$DIR' no es un directorio válido." >&2
    exit 1
fi

converted=0
errors=0

while IFS= read -r -d '' file; do
    outdir="$(dirname "$file")"
    filename="$(basename "$file")"

    echo "Convirtiendo: $file"

    if libreoffice --headless --convert-to pdf --outdir "$outdir" "$file" > /dev/null 2>&1; then
        echo "  ✔ ${filename%.*}.pdf"
        converted=$((converted + 1))
    else
        echo "  ✘ Error al convertir: $filename" >&2
        errors=$((errors + 1))
    fi
done < <(find "$DIR" -type f \( -iname "*.docx" -o -iname "*.xlsx" -o -iname "*.pptx" \) -print0)

echo ""
echo "--- Resumen ---"
echo "Convertidos: $converted"
echo "Errores:     $errors"

if [ "$errors" -gt 0 ]; then
    exit 1
fi
