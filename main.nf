#!/usr/bin/env nextflow
/*
========================================================================================
    PANGEA Pipeline
========================================================================================
    Pangenome and Genealogy Engine for bactEria
    Comparative genomics pipeline for bacterial isolates
----------------------------------------------------------------------------------------
    Github: https://github.com/tdoerks/PANGEA-pipeline
========================================================================================
*/

nextflow.enable.dsl = 2

/*
========================================================================================
    VALIDATE & PRINT PARAMETER SUMMARY
========================================================================================
*/

WorkflowMain.initialise(workflow, params, log)

/*
========================================================================================
    NAMED WORKFLOW FOR PIPELINE
========================================================================================
*/

include { PANGEA } from './workflows/pangea'

//
// WORKFLOW: Run main analysis workflow
//
workflow PANGEA_WORKFLOW {
    // Parse input samplesheet
    ch_input = Channel.fromPath(params.input, checkIfExists: true)
        .splitCsv(header: true, sep: ',')
        .map { create_input_channel(it, params.input_mode) }

    // Run main workflow
    PANGEA(ch_input)
}

/*
========================================================================================
    RUN ALL WORKFLOWS
========================================================================================
*/

workflow {
    PANGEA_WORKFLOW()
}

/*
========================================================================================
    FUNCTIONS
========================================================================================
*/

// Function to create input channel based on input mode
def create_input_channel(LinkedHashMap row, String input_mode) {
    def meta = [:]
    meta.id = row.sample

    if (input_mode == 'reads') {
        // Expect: sample,fastq_1,fastq_2
        if (!row.fastq_1 || !row.fastq_2) {
            error("Missing fastq files for sample ${row.sample}")
        }
        def fastq_1 = file(row.fastq_1, checkIfExists: true)
        def fastq_2 = file(row.fastq_2, checkIfExists: true)
        return [meta, [fastq_1, fastq_2]]

    } else if (input_mode == 'assemblies') {
        // Expect: sample,assembly
        if (!row.assembly) {
            error("Missing assembly file for sample ${row.sample}")
        }
        def assembly = file(row.assembly, checkIfExists: true)
        return [meta, assembly]

    } else if (input_mode == 'gff') {
        // Expect: sample,gff
        if (!row.gff) {
            error("Missing GFF file for sample ${row.sample}")
        }
        def gff = file(row.gff, checkIfExists: true)
        return [meta, gff]

    } else {
        error("Unknown input_mode: ${input_mode}. Must be 'reads', 'assemblies', or 'gff'")
    }
}

/*
========================================================================================
    THE END
========================================================================================
*/

class WorkflowMain {
    //
    // Print help message
    //
    public static String help(params) {
        def String command = "nextflow run main.nf --input samplesheet.csv --outdir results -profile beocat"
        def help_string = """
        ====================================================================================================
        PANGEA Pipeline v${params.version}
        ====================================================================================================
        Pangenome and Genealogy Engine for bactEria
        Comparative genomics pipeline for bacterial isolates

        Usage:
            ${command}

        Required Arguments:
            --input                 Path to comma-separated file containing information about samples
            --outdir                Output directory for results

        Input Modes:
            --input_mode            Type of input data: 'reads', 'assemblies', or 'gff' [Default: 'reads']

        QC & Trimming:
            --min_length            Minimum read length after trimming [Default: 50]
            --avg_quality           Minimum average read quality [Default: 20]
            --skip_fastqc           Skip FastQC step
            --skip_trimming         Skip trimming step

        Assembly:
            --spades_mode           SPAdes assembly mode: 'isolate' or 'meta' [Default: 'isolate']
            --skip_checkm           Skip CheckM quality assessment

        Annotation:
            --prokka_kingdom        Kingdom for Prokka [Default: 'Bacteria']
            --prokka_genus          Genus name for Prokka annotation
            --prokka_species        Species name for Prokka annotation

        AMR Detection:
            --skip_amrfinder        Skip AMRFinder analysis
            --amrfinder_organism    Organism name for AMRFinder (e.g., 'Staphylococcus_aureus')

        Pangenome Analysis:
            --roary_identity        Minimum percentage identity for BLASTp [Default: 95]
            --roary_core_definition Percentage of isolates for core gene [Default: 99]

        Phylogeny:
            --skip_phylogeny        Skip phylogenetic tree construction
            --iqtree_bootstrap      Number of bootstrap replicates [Default: 1000]
            --iqtree_model          Substitution model [Default: 'MFP' (ModelFinder)]

        Resource Limits:
            --max_cpus              Maximum CPUs [Default: 40]
            --max_memory            Maximum memory [Default: '128.GB']
            --max_time              Maximum time [Default: '48.h']

        Other:
            --help                  Display this help message
            --version               Display version

        Profiles:
            -profile beocat         Use Beocat HPC cluster configuration
            -profile standard       Use local execution
            -profile docker         Use Docker containers
            -profile singularity    Use Singularity containers
        ====================================================================================================
        """
        return help_string
    }

    //
    // Print version
    //
    public static String version(params) {
        return "PANGEA Pipeline version ${params.version}"
    }

    //
    // Initialise workflow
    //
    public static void initialise(workflow, params, log) {
        // Print help or version if requested
        if (params.help) {
            log.info help(params)
            System.exit(0)
        }

        if (params.version) {
            log.info version(params)
            System.exit(0)
        }

        // Check mandatory parameters
        if (!params.input) {
            log.error "Please provide an input samplesheet with --input"
            System.exit(1)
        }

        // Print parameter summary
        log.info """
        ====================================================================================================
        PANGEA Pipeline v${params.version}
        ====================================================================================================
        Input samplesheet  : ${params.input}
        Input mode         : ${params.input_mode}
        Output directory   : ${params.outdir}
        Max CPUs           : ${params.max_cpus}
        Max memory         : ${params.max_memory}
        Max time           : ${params.max_time}
        ====================================================================================================
        """
    }
}
