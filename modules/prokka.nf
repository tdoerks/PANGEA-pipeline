/*
 * Prokka - Rapid prokaryotic genome annotation
 */

process PROKKA {
    tag "$meta.id"
    label 'process_medium'

    input:
    tuple val(meta), path(assembly)

    output:
    tuple val(meta), path("${meta.id}/*"), emit: results
    tuple val(meta), path("${meta.id}/*.gff"), emit: gff
    tuple val(meta), path("${meta.id}/*.gbk"), emit: gbk
    tuple val(meta), path("${meta.id}/*.fna"), emit: fna
    tuple val(meta), path("${meta.id}/*.faa"), emit: faa
    tuple val(meta), path("${meta.id}/*.ffn"), emit: ffn
    path "versions.yml", emit: versions

    script:
    def args = task.ext.args ?: ''
    def centre = params.prokka_centre ?: 'X'
    def kingdom = params.prokka_kingdom ?: 'Bacteria'
    def genus = params.prokka_genus ? "--genus ${params.prokka_genus}" : ''
    def species = params.prokka_species ? "--species ${params.prokka_species}" : ''
    """
    prokka \\
        --outdir ${meta.id} \\
        --prefix ${meta.id} \\
        --cpus $task.cpus \\
        --centre $centre \\
        --kingdom $kingdom \\
        $genus \\
        $species \\
        --compliant \\
        --force \\
        $args \\
        $assembly

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        prokka: \$(prokka --version 2>&1 | sed 's/prokka //')
    END_VERSIONS
    """

    stub:
    """
    mkdir ${meta.id}
    touch ${meta.id}/${meta.id}.gff
    touch ${meta.id}/${meta.id}.gbk
    touch ${meta.id}/${meta.id}.fna
    touch ${meta.id}/${meta.id}.faa
    touch ${meta.id}/${meta.id}.ffn

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        prokka: \$(prokka --version 2>&1 | sed 's/prokka //')
    END_VERSIONS
    """
}
