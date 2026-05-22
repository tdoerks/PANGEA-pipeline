/*
 * Annotation Subworkflow
 * Genome annotation with Prokka
 */

include { PROKKA } from '../modules/prokka'

workflow ANNOTATION {
    take:
    assemblies  // channel: [ val(meta), path(assembly) ]

    main:
    // Run Prokka annotation
    PROKKA(assemblies)

    emit:
    results     = PROKKA.out.results
    gff         = PROKKA.out.gff
    gbk         = PROKKA.out.gbk
    fna         = PROKKA.out.fna
    faa         = PROKKA.out.faa
    ffn         = PROKKA.out.ffn
    versions    = PROKKA.out.versions
}
