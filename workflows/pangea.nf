/*
 * PANGEA Main Workflow
 * Pangenome and Genealogy Engine for bactEria
 */

include { QC } from '../subworkflows/qc'
include { ASSEMBLY } from '../subworkflows/assembly'
include { ANNOTATION } from '../subworkflows/annotation'
include { AMR } from '../subworkflows/amr'
include { COMPARATIVE } from '../subworkflows/comparative'

workflow PANGEA {
    take:
    ch_input  // channel: samplesheet data

    main:
    ch_versions = Channel.empty()

    // Parse input based on input_mode
    if (params.input_mode == 'reads') {
        // Full pipeline: reads -> assembly -> annotation -> comparative
        ch_reads = ch_input

        // Load adapter sequences
        ch_adapters = file(params.adapters, checkIfExists: true)

        // Assembly workflow
        ASSEMBLY(ch_reads, ch_adapters)

        // QC workflow
        QC(
            ch_reads,
            ASSEMBLY.out.trimmed_reads,
            ASSEMBLY.out.trimming_log
        )

        // Annotation workflow
        ANNOTATION(ASSEMBLY.out.scaffolds)

        // AMR workflow (if not skipped)
        if (!params.skip_amrfinder) {
            AMR(ASSEMBLY.out.scaffolds)
            ch_amr_versions = AMR.out.versions
        } else {
            ch_amr_versions = Channel.empty()
        }

        // Comparative genomics workflow
        COMPARATIVE(ANNOTATION.out.gff)

        // Collect versions
        ch_versions = ch_versions.mix(QC.out.versions)
        ch_versions = ch_versions.mix(ASSEMBLY.out.versions)
        ch_versions = ch_versions.mix(ANNOTATION.out.versions)
        ch_versions = ch_versions.mix(ch_amr_versions)
        ch_versions = ch_versions.mix(COMPARATIVE.out.versions)

    } else if (params.input_mode == 'assemblies') {
        // Skip assembly: assemblies -> annotation -> comparative
        ch_assemblies = ch_input

        // Annotation workflow
        ANNOTATION(ch_assemblies)

        // AMR workflow (if not skipped)
        if (!params.skip_amrfinder) {
            AMR(ch_assemblies)
            ch_amr_versions = AMR.out.versions
        } else {
            ch_amr_versions = Channel.empty()
        }

        // Comparative genomics workflow
        COMPARATIVE(ANNOTATION.out.gff)

        // Collect versions
        ch_versions = ch_versions.mix(ANNOTATION.out.versions)
        ch_versions = ch_versions.mix(ch_amr_versions)
        ch_versions = ch_versions.mix(COMPARATIVE.out.versions)

    } else if (params.input_mode == 'gff') {
        // Skip to comparative: gff -> comparative only
        ch_gff = ch_input

        // Comparative genomics workflow
        COMPARATIVE(ch_gff)

        // Collect versions
        ch_versions = ch_versions.mix(COMPARATIVE.out.versions)
    }

    emit:
    versions = ch_versions
}
