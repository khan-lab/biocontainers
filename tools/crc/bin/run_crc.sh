#!/usr/bin/env bash
set -euo pipefail

# Wrapper for CRC inside the container.
# Forwards all arguments to crc.
#
# Usage: run_crc.sh -e ENHANCER_TABLE -g GENOME -c CHROM_DIR -o OUTPUT -n NAME -s SUBPEAKS [options]
#
# Example:
#   run_crc.sh -e /data/SE_REGION_TO_GENE_symbols.txt -g HG38 -c /genome/chroms \
#       -s /data/peaks.bed -o /out/crc -n sample1

if [[ $# -eq 0 ]]; then
    echo "Usage: run_crc.sh -e ENHANCER_TABLE -g GENOME -c CHROM_DIR -o OUTPUT -n NAME -s SUBPEAKS [options]"
    echo ""
    echo "CRC – core regulatory circuitry mapping from super-enhancers"
    echo ""
    echo "  -e  ROSE2 SE REGION_TO_GENE table with gene symbols"
    echo "  -g  Genome build: HG19, HG38, MM10 or RN6"
    echo "  -c  Folder with one FASTA per chromosome (<chrom>.fa, 50 bases per line)"
    echo "  -s  Peak BED file (motifs are searched in the peaks inside each SE)"
    echo ""
    echo "See: https://github.com/linlabcode/CRC"
    exit 0
fi

exec crc "$@"
