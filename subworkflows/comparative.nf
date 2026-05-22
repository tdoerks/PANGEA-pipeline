/*
 * Comparative Genomics Subworkflow
 * Pangenome analysis, alignment, and phylogeny
 */

include { ROARY } from '../modules/roary'
include { MAFFT } from '../modules/mafft'
include { IQTREE } from '../modules/iqtree'

workflow COMPARATIVE {
    take:
    gff_files  // channel: [ val(meta), path(gff) ]

    main:
    // Collect all GFF files for Roary
    ch_gff_collected = gff_files.map { meta, gff -> gff }.collect()

    // Run pangenome analysis with Roary
    ROARY(ch_gff_collected)

    // Align core genes with MAFFT (if core alignment available)
    if (!params.skip_phylogeny) {
        ch_core_alignment = ROARY.out.core_alignment

        // Run MAFFT if we need further alignment processing
        // (Roary already produces core_gene_alignment.aln)
        // We'll use Roary's alignment directly for IQTree

        // Build phylogenetic tree with IQTree
        IQTREE(ch_core_alignment)

        ch_tree = IQTREE.out.tree
        ch_iqtree_versions = IQTREE.out.versions
    } else {
        ch_tree = Channel.empty()
        ch_iqtree_versions = Channel.empty()
    }

    emit:
    pangenome_results       = ROARY.out.results
    gene_presence_absence   = ROARY.out.gene_presence_absence
    core_alignment          = ROARY.out.core_alignment
    pan_genome              = ROARY.out.pan_genome
    summary                 = ROARY.out.summary
    phylogenetic_tree       = ch_tree
    versions                = ROARY.out.versions.mix(ch_iqtree_versions)
}
