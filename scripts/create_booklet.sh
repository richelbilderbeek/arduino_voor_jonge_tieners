#!/bin/bash
#
# Create an A5 booklet from a PDF:
# two pages side by side on landscape A4, in booklet order,
# so that the printed sheets can be folded into a booklet.
#
# Usage:
#
#   ./create_booklet.sh [input PDF] [output PDF]
#
# For example:
#
#   ./create_booklet.sh boek_1.pdf boekje_1.pdf
#
# Requires 'pdfinfo' (from 'poppler-utils')
# and 'pdfjam' (from 'texlive-extra-utils')

if [[ "$#" -ne 2 ]]; then
  echo "Error: need exactly two arguments: [input PDF] [output PDF]"
  exit 1
fi

input_pdf=$1
output_pdf=$2

if [[ ! -f "$input_pdf" ]]; then
  echo "Error: input PDF '$input_pdf' not found"
  exit 1
fi

n_pages=$(pdfinfo "$input_pdf" | grep "^Pages:" | awk '{print $2}')

# Round up to a multiple of 4, as each sheet holds 4 pages
n_padded=$(( (n_pages + 3) / 4 * 4 ))

# Page number, or a blank page if beyond the last page
page() {
  if [[ "$1" -le "$n_pages" ]]; then
    echo "$1"
  else
    echo "{}"
  fi
}

# Booklet order, for each sheet:
#   front: last, first
#   back:  second, second-to-last
order=""
for (( i = 0; i < n_padded / 4; i++ )); do
  order="$order,$(page $(( n_padded - 2 * i ))),$(page $(( 2 * i + 1 )))"
  order="$order,$(page $(( 2 * i + 2 ))),$(page $(( n_padded - 2 * i - 1 )))"
done
order=${order#,}

pdfjam --nup 2x1 --landscape --a4paper --outfile "$output_pdf" "$input_pdf" "$order"
