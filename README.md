# PANGEA Pipeline

**Pangenome and Genealogy Engine for bactEria**

A Nextflow pipeline for comparative genomics analysis of bacterial isolates, combining assembly, annotation, pangenome analysis, and phylogenetic inference.

## Pipeline Overview

PANGEA performs comprehensive comparative genomics analysis through the following steps:

```
Raw Reads → QC → Trimming → Assembly → Annotation → Pangenome Analysis → Phylogeny
                                    ↓
                              AMR Detection
```

### Key Features

- **Flexible Input**: Start from raw reads, assemblies, or GFF files
- **Quality Control**: FastQC and MultiQC reporting
- **De novo Assembly**: SPAdes with quality assessment (CheckM)
- **Annotation**: Prokka for rapid genome annotation
- **AMR Detection**: AMRFinderPlus for antimicrobial resistance genes
- **Pangenome Analysis**: Roary for core and accessory genome identification
- **Phylogenetics**: MAFFT alignment and IQ-TREE for maximum likelihood phylogeny
- **HPC Ready**: Optimized for SLURM clusters (Beocat configuration included)
- **Reproducible**: Container-based execution with Singularity/Apptainer

## Quick Start

### Prerequisites

- Nextflow >= 23.04.0
- Singularity/Apptainer OR Docker
- For Beocat: Access to Kansas State University HPC cluster

### Installation

```bash
# Clone the repository
git clone https://github.com/tdoerks/PANGEA-pipeline.git
cd PANGEA-pipeline

# Test the pipeline (stub run)
nextflow run main.nf -profile standard,docker -stub
```

### Testing with Public Data

Get started with publicly available test data:

```bash
# Quick test with pre-assembled genomes (10 minutes)
bash test_data_easy.sh
nextflow run main.nf --input samplesheet_test.csv --input_mode assemblies --outdir test_results -profile standard

# Full pipeline test with raw reads (1-2 hours)
bash test_data_download.sh
nextflow run main.nf --input samplesheet_test.csv --outdir test_results -profile standard
```

See [TEST_DATA.md](TEST_DATA.md) for detailed information on test datasets.

### Running the Pipeline

#### 1. Prepare your samplesheet

Create a CSV file with your samples:

**For raw reads (`--input_mode reads`):**
```csv
sample,fastq_1,fastq_2
Sample1,/path/to/Sample1_R1.fastq.gz,/path/to/Sample1_R2.fastq.gz
Sample2,/path/to/Sample2_R1.fastq.gz,/path/to/Sample2_R2.fastq.gz
```

**For assemblies (`--input_mode assemblies`):**
```csv
sample,assembly
Sample1,/path/to/Sample1.fasta
Sample2,/path/to/Sample2.fasta
```

**For GFF files (`--input_mode gff`):**
```csv
sample,gff
Sample1,/path/to/Sample1.gff
Sample2,/path/to/Sample2.gff
```

#### 2. Run the pipeline

**On Beocat:**
```bash
nextflow run main.nf \
    --input samplesheet.csv \
    --outdir results \
    -profile beocat
```

**Locally with Docker:**
```bash
nextflow run main.nf \
    --input samplesheet.csv \
    --outdir results \
    -profile docker
```

**With Singularity:**
```bash
nextflow run main.nf \
    --input samplesheet.csv \
    --outdir results \
    -profile singularity
```

## Pipeline Parameters

### Required

| Parameter | Description |
|-----------|-------------|
| `--input` | Path to samplesheet CSV file |
| `--outdir` | Output directory for results |

### Input Options

| Parameter | Default | Description |
|-----------|---------|-------------|
| `--input_mode` | `reads` | Input type: `reads`, `assemblies`, or `gff` |

### QC & Trimming

| Parameter | Default | Description |
|-----------|---------|-------------|
| `--min_length` | `50` | Minimum read length after trimming |
| `--avg_quality` | `20` | Minimum average read quality |
| `--skip_fastqc` | `false` | Skip FastQC step |
| `--skip_trimming` | `false` | Skip trimming step |

### Assembly

| Parameter | Default | Description |
|-----------|---------|-------------|
| `--spades_mode` | `isolate` | SPAdes mode: `isolate` or `meta` |
| `--skip_checkm` | `false` | Skip CheckM quality assessment |

### Annotation

| Parameter | Default | Description |
|-----------|---------|-------------|
| `--prokka_kingdom` | `Bacteria` | Kingdom for Prokka |
| `--prokka_genus` | `null` | Genus name (optional) |
| `--prokka_species` | `null` | Species name (optional) |

### AMR Detection

| Parameter | Default | Description |
|-----------|---------|-------------|
| `--skip_amrfinder` | `false` | Skip AMRFinder analysis |
| `--amrfinder_organism` | `null` | Organism for AMRFinder (e.g., `Staphylococcus_aureus`) |

### Pangenome Analysis

| Parameter | Default | Description |
|-----------|---------|-------------|
| `--roary_identity` | `95` | Minimum % identity for BLASTp |
| `--roary_core_definition` | `99` | % of isolates for core gene |

### Phylogenetics

| Parameter | Default | Description |
|-----------|---------|-------------|
| `--skip_phylogeny` | `false` | Skip tree construction |
| `--iqtree_bootstrap` | `1000` | Bootstrap replicates |
| `--iqtree_model` | `MFP` | Substitution model (ModelFinder) |

### Resources

| Parameter | Default | Description |
|-----------|---------|-------------|
| `--max_cpus` | `40` | Maximum CPUs per process |
| `--max_memory` | `128.GB` | Maximum memory |
| `--max_time` | `48.h` | Maximum runtime per process |

## Output Structure

```
results/
├── qc/
│   ├── fastqc/              # FastQC reports
│   └── multiqc/             # MultiQC aggregate report
├── trimmed_reads/           # Trimmed FASTQ files
├── assemblies/              # SPAdes assemblies
│   └── {sample}/
│       ├── scaffolds.fasta
│       └── contigs.fasta
├── checkm/                  # CheckM quality reports
├── annotation/              # Prokka annotations
│   └── {sample}/
│       ├── {sample}.gff
│       ├── {sample}.gbk
│       └── ...
├── amrfinder/               # AMR gene detection
│   ├── {sample}_amr.tsv
│   └── {sample}_amr.fasta
├── pangenome/               # Roary outputs
│   ├── gene_presence_absence.csv
│   ├── core_gene_alignment.aln
│   └── summary_statistics.txt
├── phylogeny/               # IQ-TREE outputs
│   ├── *.treefile           # Phylogenetic tree
│   └── *.iqtree             # Analysis report
└── pipeline_info/           # Execution reports
    ├── execution_report.html
    └── execution_timeline.html
```

## Example Use Cases

### MRSP Comparative Genomics

Analyze Methicillin-resistant *Staphylococcus pseudintermedius* isolates:

```bash
nextflow run main.nf \
    --input mrsp_samples.csv \
    --outdir mrsp_results \
    --prokka_genus Staphylococcus \
    --prokka_species pseudintermedius \
    --amrfinder_organism Staphylococcus_pseudintermedius \
    -profile beocat
```

### Quick Pangenome from Assemblies

Skip assembly and annotation, analyze existing GFF files:

```bash
nextflow run main.nf \
    --input assemblies.csv \
    --input_mode assemblies \
    --outdir results \
    --skip_checkm \
    -profile beocat
```

### Core Genome Phylogeny Only

Use pre-annotated genomes:

```bash
nextflow run main.nf \
    --input annotations.csv \
    --input_mode gff \
    --outdir phylogeny_results \
    -profile beocat
```

## Citing PANGEA

If you use PANGEA in your research, please cite:

```
Doerksen, T. PANGEA: Pangenome and Genealogy Engine for bactEria.
GitHub: https://github.com/tdoerks/PANGEA-pipeline
```

## Credits

PANGEA was developed by Tyler Doerksen at Kansas State University.

The pipeline integrates the following excellent tools:
- [FastQC](https://www.bioinformatics.babraham.ac.uk/projects/fastqc/)
- [MultiQC](https://multiqc.info/)
- [Trimmomatic](http://www.usadellab.org/cms/?page=trimmomatic)
- [SPAdes](https://github.com/ablab/spades)
- [CheckM](https://github.com/Ecogenomics/CheckM)
- [Prokka](https://github.com/tseemann/prokka)
- [AMRFinderPlus](https://github.com/ncbi/amr)
- [Roary](https://sanger-pathogens.github.io/Roary/)
- [MAFFT](https://mafft.cbrc.jp/alignment/software/)
- [IQ-TREE](http://www.iqtree.org/)

## License

MIT License - see LICENSE file for details

## Support

For questions or issues, please open an issue on [GitHub](https://github.com/tdoerks/PANGEA-pipeline/issues).
