/*
 * Assembly Subworkflow
 * Read trimming, de novo assembly, and quality assessment
 */

include { TRIMMOMATIC } from '../modules/trimmomatic'
include { SPADES } from '../modules/spades'
include { CHECKM_LINEAGEWF } from '../modules/checkm'

workflow ASSEMBLY {
    take:
    reads    // channel: [ val(meta), [ reads ] ]
    adapters // path: adapter sequences file

    main:
    // Trim reads
    TRIMMOMATIC(reads, adapters)

    // Assemble with SPAdes
    SPADES(TRIMMOMATIC.out.trimmed_reads)

    // Quality assessment with CheckM (if not skipped)
    if (!params.skip_checkm) {
        CHECKM_LINEAGEWF(SPADES.out.scaffolds)
        ch_checkm_results = CHECKM_LINEAGEWF.out.results
        ch_checkm_versions = CHECKM_LINEAGEWF.out.versions
    } else {
        ch_checkm_results = Channel.empty()
        ch_checkm_versions = Channel.empty()
    }

    emit:
    trimmed_reads   = TRIMMOMATIC.out.trimmed_reads
    unpaired_reads  = TRIMMOMATIC.out.unpaired_reads
    trimming_log    = TRIMMOMATIC.out.log
    scaffolds       = SPADES.out.scaffolds
    contigs         = SPADES.out.contigs
    assembly_graph  = SPADES.out.graph
    assembly_log    = SPADES.out.log
    checkm_results  = ch_checkm_results
    versions        = TRIMMOMATIC.out.versions
                        .mix(SPADES.out.versions)
                        .mix(ch_checkm_versions)
}
