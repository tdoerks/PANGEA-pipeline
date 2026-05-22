# PANGEA Usage Guide

## Table of Contents

1. [Input Formats](#input-formats)
2. [Running on Beocat](#running-on-beocat)
3. [Workflow Modes](#workflow-modes)
4. [Parameter Reference](#parameter-reference)
5. [Troubleshooting](#troubleshooting)

## Input Formats

### Raw Reads Mode

For de novo assembly starting from raw sequencing reads:

```csv
sample,fastq_1,fastq_2
MRSP001,/data/MRSP001_R1.fastq.gz,/data/MRSP001_R2.fastq.gz
MRSP002,/data/MRSP002_R1.fastq.gz,/data/MRSP002_R2.fastq.gz
```

**Requirements:**
- Paired-end Illumina reads
- Gzip compressed FASTQ format
- Both R1 and R2 files for each sample

### Assemblies Mode

For pre-assembled genomes:

```csv
sample,assembly
MRSP001,/data/MRSP001.fasta
MRSP002,/data/MRSP002.fasta
```

**Requirements:**
- FASTA format
- Can be scaffolds or contigs

### GFF Mode

For pre-annotated genomes:

```csv
sample,gff
MRSP001,/data/MRSP001.gff
MRSP002,/data/MRSP002.gff
```

**Requirements:**
- GFF3 format from Prokka
- Must include gene sequences

## Running on Beocat

### Setup

1. Log in to Beocat:
```bash
ssh username@beocat.cis.ksu.edu
```

2. Load Nextflow:
```bash
module load Nextflow
```

3. Clone the pipeline:
```bash
git clone https://github.com/tdoerks/PANGEA-pipeline.git
cd PANGEA-pipeline
```

### Submitting Jobs

Create a submission script (`run_pangea.sh`):

```bash
#!/bin/bash
#SBATCH --job-name=PANGEA
#SBATCH --output=pangea_%j.out
#SBATCH --error=pangea_%j.err
#SBATCH --time=48:00:00
#SBATCH --cpus-per-task=2
#SBATCH --mem=8G
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=your.email@ksu.edu

module load Nextflow

nextflow run main.nf \
    --input /path/to/samplesheet.csv \
    --outdir /fastscratch/$USER/pangea_results \
    -profile beocat \
    -resume
```

Submit the job:
```bash
sbatch run_pangea.sh
```

### Monitor Progress

```bash
# Check job status
squeue -u $USER

# Follow the log
tail -f pangea_*.out

# Check Nextflow log
tail -f .nextflow.log
```

## Workflow Modes

### Full Pipeline (Reads → Phylogeny)

Complete analysis from raw reads:

```bash
nextflow run main.nf \
    --input reads_samplesheet.csv \
    --input_mode reads \
    --outdir results \
    --prokka_genus Staphylococcus \
    --prokka_species pseudintermedius \
    -profile beocat
```

**Steps executed:**
1. FastQC (raw reads)
2. Trimmomatic (quality trimming)
3. SPAdes (de novo assembly)
4. CheckM (assembly QC)
5. Prokka (annotation)
6. AMRFinder (AMR detection)
7. Roary (pangenome)
8. IQ-TREE (phylogeny)

### Assembly Mode (Assemblies → Phylogeny)

Skip assembly steps:

```bash
nextflow run main.nf \
    --input assemblies_samplesheet.csv \
    --input_mode assemblies \
    --outdir results \
    -profile beocat
```

**Steps executed:**
1. Prokka (annotation)
2. AMRFinder (AMR detection)
3. Roary (pangenome)
4. IQ-TREE (phylogeny)

### Comparative Mode (GFF → Phylogeny)

Pangenome and phylogeny only:

```bash
nextflow run main.nf \
    --input gff_samplesheet.csv \
    --input_mode gff \
    --outdir results \
    -profile beocat
```

**Steps executed:**
1. Roary (pangenome)
2. IQ-TREE (phylogeny)

## Parameter Reference

### Common Workflows

#### High-Quality Assembly

```bash
nextflow run main.nf \
    --input samples.csv \
    --outdir results \
    --min_length 100 \
    --avg_quality 30 \
    --spades_mode isolate \
    -profile beocat
```

#### Fast Pangenome Analysis

```bash
nextflow run main.nf \
    --input samples.csv \
    --input_mode assemblies \
    --outdir results \
    --skip_checkm \
    --skip_amrfinder \
    --roary_identity 90 \
    -profile beocat
```

#### Detailed Phylogeny

```bash
nextflow run main.nf \
    --input samples.csv \
    --input_mode gff \
    --outdir results \
    --iqtree_bootstrap 10000 \
    --iqtree_model GTR+G \
    -profile beocat
```

### Resource Tuning

For large datasets (>100 samples):

```bash
nextflow run main.nf \
    --input large_dataset.csv \
    --outdir results \
    --max_cpus 60 \
    --max_memory 256.GB \
    --max_time 96.h \
    -profile beocat
```

For quick testing:

```bash
nextflow run main.nf \
    --input test_samples.csv \
    --outdir test_results \
    --max_cpus 8 \
    --max_memory 32.GB \
    -profile beocat
```

## Troubleshooting

### Common Issues

#### "No such file or directory"

**Problem:** Input files not found

**Solution:** Check file paths in samplesheet are absolute or correct relative paths

```bash
# Use absolute paths
sample,fastq_1,fastq_2
S1,/fastscratch/user/data/S1_R1.fq.gz,/fastscratch/user/data/S1_R2.fq.gz
```

#### Pipeline Hangs at Certain Step

**Problem:** Resource limitations

**Solution:** Increase resources in config

```bash
# For SPAdes hanging
nextflow run main.nf \
    --input samples.csv \
    --max_memory 128.GB \
    -profile beocat
```

#### "Container not found"

**Problem:** Singularity cache issue

**Solution:** Clear cache and retry

```bash
rm -rf ~/.apptainer/cache
nextflow run main.nf ... -profile beocat -resume
```

#### Out of Memory

**Problem:** Process exceeds allocated memory

**Solution:**Check execution report for failed processes and increase resources

```bash
# View report
firefox results/pipeline_info/execution_report.html

# Increase specific process memory in custom config
```

### Resume Failed Runs

Nextflow supports resuming:

```bash
nextflow run main.nf \
    --input samples.csv \
    --outdir results \
    -profile beocat \
    -resume
```

This will skip completed steps and rerun only failed processes.

### Getting Help

1. Check pipeline logs:
   - `.nextflow.log` - Main Nextflow log
   - `results/pipeline_info/` - Execution reports
   - `work/` - Individual process logs

2. Run with debugging:
```bash
nextflow run main.nf ... -profile beocat -with-trace -with-report -with-timeline
```

3. Open an issue on GitHub:
   - Include error message
   - Attach relevant log sections
   - Specify Nextflow version and profile used

## Advanced Usage

### Custom Containers

Use custom container images:

```bash
# In nextflow.config
process {
    withName: 'PROKKA' {
        container = 'my-registry/custom-prokka:latest'
    }
}
```

### Hooks for Additional Analysis

Add custom scripts to run after main workflow:

```bash
workflow.onComplete {
    // Run custom analysis script
    exec 'python /path/to/custom_analysis.py ${params.outdir}'
}
```

### Integration with Other Tools

PANGEA outputs are compatible with:
- **Phandango** - Pangenome visualization
- **Microreact** - Interactive phylogenetic trees
- **FigTree** - Tree visualization
- **iTOL** - Interactive Tree of Life

Output files:
- `pangenome/gene_presence_absence.csv` → Phandango
- `phylogeny/*.treefile` → FigTree, iTOL
