/*
 * IQ-TREE - Maximum likelihood phylogenetic tree inference
 */

process IQTREE {
    label 'process_high'

    input:
    path alignment

    output:
    path "*.treefile", emit: tree
    path "*.iqtree", emit: report
    path "*.log", emit: log
    path "*.model.gz", optional: true, emit: model
    path "*.splits.nex", optional: true, emit: splits
    path "*.contree", optional: true, emit: consensus
    path "versions.yml", emit: versions

    script:
    def args = task.ext.args ?: ''
    def bootstrap = params.iqtree_bootstrap ?: 1000
    def model = params.iqtree_model ?: 'MFP'
    def threads = params.iqtree_threads ?: 'AUTO'
    def prefix = alignment.baseName
    """
    iqtree \\
        -s $alignment \\
        -m $model \\
        -B $bootstrap \\
        -T $threads \\
        -nt $task.cpus \\
        $args

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        iqtree: \$(iqtree --version 2>&1 | head -n1 | sed 's/IQ-TREE multicore version //')
    END_VERSIONS
    """

    stub:
    def prefix = alignment.baseName
    """
    touch ${prefix}.treefile
    touch ${prefix}.iqtree
    touch ${prefix}.log

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        iqtree: \$(iqtree --version 2>&1 | head -n1 | sed 's/IQ-TREE multicore version //')
    END_VERSIONS
    """
}
