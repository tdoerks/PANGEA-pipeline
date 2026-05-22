/*
 * QC Subworkflow
 * FastQC and MultiQC for quality control
 */

include { FASTQC } from '../modules/fastqc'
include { MULTIQC } from '../modules/multiqc'

workflow QC {
    take:
    reads           // channel: [ val(meta), [ reads ] ]
    trimmed_reads   // channel: [ val(meta), [ trimmed_reads ] ]
    trimmed_logs    // channel: [ val(meta), [ logs ] ]

    main:
    // Run FastQC on raw reads
    FASTQC(reads)

    // Collect all QC outputs for MultiQC
    multiqc_files = Channel.empty()
    multiqc_files = multiqc_files.mix(FASTQC.out.zip.collect{it[1]}.ifEmpty([]))
    multiqc_files = multiqc_files.mix(trimmed_logs.collect{it[1]}.ifEmpty([]))

    // Create empty channels for other inputs (will be populated by other subworkflows)
    ch_prokka_for_multiqc = Channel.empty()

    // Run MultiQC
    MULTIQC(
        multiqc_files.collect(),
        Channel.empty(),
        ch_prokka_for_multiqc.collect().ifEmpty([]),
        []
    )

    emit:
    fastqc_html    = FASTQC.out.html
    fastqc_zip     = FASTQC.out.zip
    multiqc_report = MULTIQC.out.report
    multiqc_data   = MULTIQC.out.data
    versions       = FASTQC.out.versions.mix(MULTIQC.out.versions)
}
