/*
 * Roary - Pan genome analysis
 */

process ROARY {
    label 'process_high'

    input:
    path gff_files

    output:
    path "roary_output/*", emit: results
    path "roary_output/gene_presence_absence.csv", emit: gene_presence_absence
    path "roary_output/core_gene_alignment.aln", optional: true, emit: core_alignment
    path "roary_output/pan_genome_reference.fa", emit: pan_genome
    path "roary_output/summary_statistics.txt", emit: summary
    path "versions.yml", emit: versions

    script:
    def args = task.ext.args ?: ''
    def identity = params.roary_identity ?: 95
    def core_def = params.roary_core_definition ?: 99
    """
    roary \\
        -e \\
        -n \\
        -v \\
        -p $task.cpus \\
        -i $identity \\
        -cd $core_def \\
        -f roary_output \\
        $args \\
        *.gff

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        roary: \$(roary --version | sed 's/roary //')
    END_VERSIONS
    """

    stub:
    """
    mkdir roary_output
    touch roary_output/gene_presence_absence.csv
    touch roary_output/pan_genome_reference.fa
    touch roary_output/summary_statistics.txt

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        roary: \$(roary --version | sed 's/roary //')
    END_VERSIONS
    """
}
