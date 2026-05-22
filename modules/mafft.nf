/*
 * MAFFT - Multiple sequence alignment
 */

process MAFFT {
    label 'process_high'

    input:
    path alignment_input

    output:
    path "${alignment_input}.mafft.fasta", emit: alignment
    path "versions.yml", emit: versions

    script:
    def args = task.ext.args ?: ''
    def algorithm = params.mafft_algorithm ?: 'auto'
    def reorder = params.mafft_reorder ? '--reorder' : ''
    """
    mafft \\
        --preservecase \\
        --${algorithm} \\
        $reorder \\
        --thread $task.cpus \\
        $args \\
        $alignment_input \\
        > ${alignment_input}.mafft.fasta

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        mafft: \$(mafft --version 2>&1 | sed 's/^v//')
    END_VERSIONS
    """

    stub:
    """
    touch ${alignment_input}.mafft.fasta

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        mafft: \$(mafft --version 2>&1 | sed 's/^v//')
    END_VERSIONS
    """
}
