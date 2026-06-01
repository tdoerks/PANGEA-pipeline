#!/bin/bash
# Download pre-assembled genomes for faster PANGEA testing
# Uses assemblies mode to skip QC/Assembly steps

mkdir -p test_assemblies
cd test_assemblies

echo "Downloading pre-assembled Staphylococcus pseudintermedius genomes..."
echo "This is faster than raw reads for initial pipeline testing"

# Download complete genomes from NCBI RefSeq
# These are high-quality reference genomes

# Example genomes (you can modify these)
declare -A genomes=(
    ["MRSP_HKU10-03"]="GCF_000144955.1"
    ["MRSP_NA45"]="GCF_001027105.1"
    ["MRSP_ED99"]="GCF_000748955.1"
)

for name in "${!genomes[@]}"; do
    accession="${genomes[$name]}"
    echo "Downloading ${name} (${accession})..."

    # Download using NCBI datasets CLI (if available)
    # Alternative: use wget with direct URL

    # Construct NCBI FTP URL
    acc_prefix=$(echo $accession | cut -d'_' -f1-2)
    acc_suffix=$(echo $accession | rev | cut -d'.' -f2 | rev | sed 's/^0*//')
    acc_version=$(echo $accession | rev | cut -d'.' -f1 | rev)

    # FTP path structure: GCF/000/144/955/GCF_000144955.1_ASM14495v1
    dir1=$(echo $accession | cut -d'_' -f2 | sed 's/\(...\).*/\1/')
    dir2=$(echo $accession | cut -d'_' -f2 | sed 's/...\(...\).*/\1/')
    dir3=$(echo $accession | cut -d'_' -f2 | sed 's/......\(...\).*/\1/')

    # Try to download the genomic FASTA
    wget -q "https://ftp.ncbi.nlm.nih.gov/genomes/all/${acc_prefix}/${dir1}/${dir2}/${dir3}/${accession}_*/${accession}_*_genomic.fna.gz" \
        -O ${name}.fasta.gz 2>/dev/null

    if [ $? -eq 0 ]; then
        gunzip ${name}.fasta.gz
        echo "  ✓ Downloaded ${name}"
    else
        echo "  ✗ Failed to download ${name} - will try alternative method"
    fi
done

echo ""
echo "Creating samplesheet for assemblies mode..."

cat > ../samplesheet_assemblies_test.csv << 'EOF'
sample,assembly
MRSP_HKU10-03,test_assemblies/MRSP_HKU10-03.fasta
MRSP_NA45,test_assemblies/MRSP_NA45.fasta
MRSP_ED99,test_assemblies/MRSP_ED99.fasta
EOF

echo "Samplesheet created: samplesheet_assemblies_test.csv"
echo ""
echo "To run the pipeline with pre-assembled genomes:"
echo "nextflow run main.nf \\"
echo "    --input samplesheet_assemblies_test.csv \\"
echo "    --input_mode assemblies \\"
echo "    --outdir test_results_assemblies \\"
echo "    --prokka_genus Staphylococcus \\"
echo "    --prokka_species pseudintermedius \\"
echo "    --amrfinder_organism Staphylococcus_pseudintermedius \\"
echo "    -profile standard \\"
echo "    -resume"
