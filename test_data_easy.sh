#!/bin/bash
# EASIEST METHOD: Download test data using NCBI Datasets CLI
# Install datasets CLI: conda install -c conda-forge ncbi-datasets-cli

set -euo pipefail

echo "=== PANGEA Pipeline Test Data Setup ==="
echo ""

# Check if datasets is installed
if ! command -v datasets &> /dev/null; then
    echo "ERROR: NCBI datasets CLI not found!"
    echo "Install with: conda install -c conda-forge ncbi-datasets-cli"
    echo "Or download from: https://www.ncbi.nlm.nih.gov/datasets/docs/v2/download-and-install/"
    exit 1
fi

echo "Step 1: Downloading Staphylococcus pseudintermedius assemblies from NCBI..."
echo ""

# Download 5 S. pseudintermedius genomes using datasets CLI
mkdir -p test_assemblies
cd test_assemblies

# Download using accession numbers
datasets download genome accession \
    GCF_000144955.1 \
    GCF_001027105.1 \
    GCF_000748955.1 \
    --filename sp_genomes.zip

echo "Step 2: Extracting genomes..."
unzip -q sp_genomes.zip

# Organize files
echo "Step 3: Organizing files..."
for dir in ncbi_dataset/data/GCF_*/; do
    accession=$(basename "$dir")
    fasta_file="${dir}/${accession}_*_genomic.fna"

    if ls $fasta_file 1> /dev/null 2>&1; then
        # Get a friendly name from the dataset catalog
        cp $fasta_file "../${accession}.fasta"
        echo "  ✓ Extracted ${accession}"
    fi
done

cd ..

# Create samplesheet
echo "Step 4: Creating samplesheet..."
cat > samplesheet_test.csv << 'EOF'
sample,assembly
MRSP_HKU10,test_assemblies/GCF_000144955.1.fasta
MRSP_NA45,test_assemblies/GCF_001027105.1.fasta
MRSP_ED99,test_assemblies/GCF_000748955.1.fasta
EOF

# Cleanup
rm -rf test_assemblies/ncbi_dataset test_assemblies/README.md test_assemblies/sp_genomes.zip

echo ""
echo "=== Setup Complete! ==="
echo ""
echo "Test data downloaded:"
ls -lh test_assemblies/*.fasta
echo ""
echo "Ready to run PANGEA pipeline:"
echo ""
echo "nextflow run main.nf \\"
echo "    --input samplesheet_test.csv \\"
echo "    --input_mode assemblies \\"
echo "    --outdir test_results \\"
echo "    --prokka_genus Staphylococcus \\"
echo "    --prokka_species pseudintermedius \\"
echo "    --amrfinder_organism Staphylococcus_pseudintermedius \\"
echo "    -profile standard \\"
echo "    -resume"
