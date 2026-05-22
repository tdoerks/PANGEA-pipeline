/*
 * AMR Subworkflow
 * Antimicrobial resistance gene detection
 */

include { AMRFINDERPLUS_UPDATE } from '../modules/amrfinder'
include { AMRFINDERPLUS_RUN } from '../modules/amrfinder'

workflow AMR {
    take:
    assemblies  // channel: [ val(meta), path(assembly) ]

    main:
    // Update AMRFinder database
    AMRFINDERPLUS_UPDATE()

    // Run AMRFinder on each assembly
    AMRFINDERPLUS_RUN(assemblies, AMRFINDERPLUS_UPDATE.out.db)

    emit:
    amr_report  = AMRFINDERPLUS_RUN.out.report
    amr_genes   = AMRFINDERPLUS_RUN.out.genes
    versions    = AMRFINDERPLUS_UPDATE.out.versions.mix(AMRFINDERPLUS_RUN.out.versions)
}
