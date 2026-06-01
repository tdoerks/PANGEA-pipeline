#!/bin/bash
# Download test data for PANGEA pipeline
# Staphylococcus pseudintermedius samples from BioProject PRJNA978491

# Create test data directory
mkdir -p test_data
cd test_data

echo "Downloading Staphylococcus pseudintermedius test samples..."
echo "These are small samples for pipeline testing"

# Download 3 sample pairs using SRA toolkit
# These are from the methicillin resistance study (2024)

samples=(
    "SRR24792118"
    "SRR24792119"
    "SRR24792120"
)

# Option 1: Using fasterq-dump (faster, requires SRA toolkit)
for sample in "${samples[@]}"; do
    echo "Downloading ${sample}..."
    fasterq-dump ${sample} --split-files --threads 4

    # Compress the files
    gzip ${sample}_1.fastq &
    gzip ${sample}_2.fastq &
done

wait

echo "Download complete!"
echo "Creating samplesheet..."

# Create samplesheet
cat > samplesheet_test.csv << 'EOF'
sample,fastq_1,fastq_2
MRSP_test1,test_data/SRR24792118_1.fastq.gz,test_data/SRR24792118_2.fastq.gz
MRSP_test2,test_data/SRR24792119_1.fastq.gz,test_data/SRR24792119_2.fastq.gz
MRSP_test3,test_data/SRR24792120_1.fastq.gz,test_data/SRR24792120_2.fastq.gz
EOF

echo "Samplesheet created: samplesheet_test.csv"
echo ""
echo "To run the pipeline with this test data:"
echo "nextflow run main.nf \\"
echo "    --input samplesheet_test.csv \\"
echo "    --outdir test_results \\"
echo "    --prokka_genus Staphylococcus \\"
echo "    --prokka_species pseudintermedius \\"
echo "    --amrfinder_organism Staphylococcus_pseudintermedius \\"
echo "    -profile standard \\"
echo "    -resume"
