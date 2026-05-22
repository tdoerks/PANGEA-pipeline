/*
 * SPAdes - De novo genome assembly
 */

process SPADES {
    tag "$meta.id"
    label 'process_high'

    input:
    tuple val(meta), path(reads)

    output:
    tuple val(meta), path("${meta.id}/scaffolds.fasta"), emit: scaffolds
    tuple val(meta), path("${meta.id}/contigs.fasta"), emit: contigs
    tuple val(meta), path("${meta.id}/assembly_graph.fastg"), optional: true, emit: graph
    tuple val(meta), path("${meta.id}/spades.log"), emit: log
    path "versions.yml", emit: versions

    script:
    def args = task.ext.args ?: ''
    def mode = params.spades_mode == 'isolate' ? '--isolate' : ''
    def kmers = params.spades_k != 'auto' ? "-k ${params.spades_k}" : ''
    """
    spades.py \\
        -1 ${reads[0]} \\
        -2 ${reads[1]} \\
        -o ${meta.id} \\
        --threads $task.cpus \\
        --memory \$(echo $task.memory | sed 's/ GB//') \\
        $mode \\
        $kmers \\
        $args

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        spades: \$(spades.py --version 2>&1 | sed 's/SPAdes v//')
    END_VERSIONS
    """

    stub:
    """
    mkdir ${meta.id}
    touch ${meta.id}/scaffolds.fasta
    touch ${meta.id}/contigs.fasta
    touch ${meta.id}/spades.log

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        spades: \$(spades.py --version 2>&1 | sed 's/SPAdes v//')
    END_VERSIONS
    """
}
