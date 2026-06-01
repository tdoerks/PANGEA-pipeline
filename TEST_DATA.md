# PANGEA Test Data Guide

This guide provides several options for downloading publicly available test data to validate the PANGEA pipeline.

## Quick Start (Recommended)

### Option 1: Pre-assembled Genomes (FASTEST ⚡)

**Best for:** Quick pipeline validation (~10 minutes)

```bash
# Install NCBI datasets CLI (if not already installed)
conda install -c conda-forge ncbi-datasets-cli

# Run the download script
bash test_data_easy.sh

# Run PANGEA
nextflow run main.nf \
    --input samplesheet_test.csv \
    --input_mode assemblies \
    --outdir test_results \
    --prokka_genus Staphylococcus \
    --prokka_species pseudintermedius \
    --amrfinder_organism Staphylococcus_pseudintermedius \
    -profile standard \
    -resume
```

### Option 2: Raw Sequencing Reads (COMPLETE TEST)

**Best for:** Testing full pipeline including QC and assembly (~1-2 hours)

```bash
# Install SRA toolkit (if not already installed)
conda install -c bioconda sra-tools

# Download raw reads
bash test_data_download.sh

# Run PANGEA full pipeline
nextflow run main.nf \
    --input samplesheet_test.csv \
    --outdir test_results \
    --prokka_genus Staphylococcus \
    --prokka_species pseudintermedius \
    --amrfinder_organism Staphylococcus_pseudintermedius \
    -profile standard \
    -resume
```

## Available Test Datasets

### Staphylococcus pseudintermedius (MRSP)

These are the target organism for PANGEA - methicillin-resistant strains isolated from dogs.

#### Pre-assembled Genomes

| Strain | Accession | Size | Source |
|--------|-----------|------|--------|
| HKU10-03 | GCF_000144955.1 | 2.6 Mb | Hong Kong isolate |
| NA45 | GCF_001027105.1 | 2.5 Mb | North America |
| ED99 | GCF_000748955.1 | 2.7 Mb | Reference strain |

**Advantages:**
- Fast download (~5 MB total)
- Quick processing (~10-15 min)
- Tests annotation, AMR, pangenome, and phylogeny

**Downloads with:**
```bash
bash test_data_easy.sh
```

#### Raw Sequencing Reads (BioProject PRJNA978491)

| Sample | SRA Accession | Read Count | Size |
|--------|---------------|------------|------|
| MRSP_test1 | SRR24792118 | ~500k | ~150 MB |
| MRSP_test2 | SRR24792119 | ~500k | ~150 MB |
| MRSP_test3 | SRR24792120 | ~500k | ~150 MB |

**Advantages:**
- Tests complete pipeline from raw reads
- Validates QC, trimming, and assembly steps
- More realistic workflow

**Downloads with:**
```bash
bash test_data_download.sh
```

### Alternative: Staphylococcus aureus

If you want a well-studied model organism with extensive public data:

```bash
# Download S. aureus reference genomes
datasets download genome taxon "Staphylococcus aureus" \
    --assembly-level complete \
    --reference \
    --filename s_aureus.zip

unzip s_aureus.zip
```

**Use with PANGEA:**
```bash
--prokka_genus Staphylococcus \
--prokka_species aureus \
--amrfinder_organism Staphylococcus_aureus
```

## Manual Download Options

### Using NCBI Website

1. Go to [NCBI SRA](https://www.ncbi.nlm.nih.gov/sra)
2. Search: `Staphylococcus pseudintermedius[Organism] AND biomol_genomic[PROP]`
3. Select samples and download using:
   - **SRA Toolkit** (command-line)
   - **Aspera** (faster transfers)
   - **Cloud storage** (AWS, GCP)

### Using SRA Explorer

1. Go to [SRA Explorer](https://sra-explorer.info/)
2. Search BioProject: `PRJNA978491`
3. Select samples and get download commands

### Using ENA (European Nucleotide Archive)

```bash
# Download from ENA (alternative to SRA)
wget ftp://ftp.sra.ebi.ac.uk/vol1/fastq/SRR247/018/SRR24792118/SRR24792118_1.fastq.gz
wget ftp://ftp.sra.ebi.ac.uk/vol1/fastq/SRR247/018/SRR24792118/SRR24792118_2.fastq.gz
```

## Validation

After downloading test data, validate it before running the pipeline:

```bash
# Check FASTQ integrity
gunzip -t test_data/*.fastq.gz

# Check FASTA format
grep -c "^>" test_assemblies/*.fasta

# Check file sizes (should not be 0)
ls -lh test_data/ test_assemblies/
```

## Expected Results

### From Pre-assembled Genomes (3 samples)

**Runtime:** ~10-15 minutes on standard laptop

**Outputs:**
```
test_results/
├── annotation/          # 3 annotated genomes
│   └── {sample}/
│       └── *.gff
├── amrfinder/           # AMR gene predictions
│   └── {sample}_amr.tsv
├── pangenome/           # Core/accessory gene matrix
│   ├── gene_presence_absence.csv
│   └── core_gene_alignment.aln
└── phylogeny/           # Phylogenetic tree
    └── *.treefile
```

### From Raw Reads (3 samples)

**Runtime:** ~1-2 hours on 8 cores

**Additional Outputs:**
```
test_results/
├── qc/                  # Quality reports
│   └── multiqc/
├── trimmed_reads/       # Quality-filtered reads
├── assemblies/          # De novo assemblies
└── checkm/              # Assembly quality metrics
```

## Troubleshooting

### SRA Toolkit Installation Issues

```bash
# Using conda
conda install -c bioconda sra-tools

# Or using homebrew (Mac)
brew install sratoolkit

# Or download binary from NCBI
# https://github.com/ncbi/sra-tools/wiki/02.-Installing-SRA-Toolkit
```

### NCBI Datasets CLI Installation

```bash
# Using conda (recommended)
conda install -c conda-forge ncbi-datasets-cli

# Or download binary
curl -o datasets 'https://ftp.ncbi.nlm.nih.gov/pub/datasets/command-line/v2/linux-amd64/datasets'
chmod +x datasets
```

### Download Failures

If downloads fail:

1. **Check internet connection**
2. **Use ENA instead of NCBI SRA** (often faster in Europe)
3. **Try smaller dataset** (single sample first)
4. **Use `--max-size` flag** to limit file sizes

```bash
# Limit download size
fasterq-dump SRR24792118 --split-files --max-size 100000000  # 100MB limit
```

### Space Requirements

- **Raw reads (3 samples):** ~500 MB compressed, ~2 GB uncompressed
- **Assemblies (3 genomes):** ~10 MB total
- **Pipeline outputs:** ~500 MB - 2 GB depending on mode

## Additional Resources

### Public Datasets

- **NCBI BioProject Browser:** https://www.ncbi.nlm.nih.gov/bioproject/
- **ENA:** https://www.ebi.ac.uk/ena/browser/
- **SRA Explorer:** https://sra-explorer.info/
- **PATRIC:** https://www.patricbrc.org/ (bacterial genomes)

### S. pseudintermedius Studies with Public Data

1. **BioProject PRJNA978491** - Methicillin resistance study (2024)
2. **BioProject PRJNA1153484** - Global phylogenomics (2024)
3. **BioProject PRJNA679199** - Healthy dog skin microbiome
4. **BioProject PRJNA634326** - Pyoderma cases vs healthy dogs

### Organism-Specific Parameters

For different Staphylococcus species:

```bash
# S. pseudintermedius (MRSP)
--prokka_genus Staphylococcus \
--prokka_species pseudintermedius \
--amrfinder_organism Staphylococcus_pseudintermedius

# S. aureus (MRSA)
--prokka_genus Staphylococcus \
--prokka_species aureus \
--amrfinder_organism Staphylococcus_aureus

# S. epidermidis
--prokka_genus Staphylococcus \
--prokka_species epidermidis \
--amrfinder_organism Staphylococcus_epidermidis
```

## Questions?

See the main [README.md](README.md) and [docs/usage.md](docs/usage.md) for more information.
