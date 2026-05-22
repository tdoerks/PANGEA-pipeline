/*
 * CheckM - Assess genome quality (completeness, contamination)
 */

process CHECKM_LINEAGEWF {
    tag "$meta.id"
    label 'process_high'

    input:
    tuple val(meta), path(assembly)

    output:
    tuple val(meta), path("checkm_output/*"), emit: results
    tuple val(meta), path("checkm_output/lineage.ms"), emit: marker_file
    tuple val(meta), path("checkm_output/storage"), emit: storage
    path "versions.yml", emit: versions

    script:
    def prefix = task.ext.prefix ?: "${meta.id}"
    """
    # Create directory structure for CheckM
    mkdir -p input_dir
    mkdir -p checkm_output

    # Copy assembly to input directory
    cp $assembly input_dir/${prefix}.fa

    # Run CheckM lineage workflow
    checkm lineage_wf \\
        -t $task.cpus \\
        -x fa \\
        input_dir \\
        checkm_output

    # Generate summary
    checkm qa \\
        -t $task.cpus \\
        -o 2 \\
        --tab_table \\
        checkm_output/lineage.ms \\
        checkm_output \\
        > checkm_output/${prefix}_summary.tsv

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        checkm: \$(checkm 2>&1 | grep ':::' | sed 's/.*CheckM v//')
    END_VERSIONS
    """

    stub:
    def prefix = task.ext.prefix ?: "${meta.id}"
    """
    mkdir -p checkm_output
    touch checkm_output/lineage.ms
    touch checkm_output/${prefix}_summary.tsv

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        checkm: \$(checkm 2>&1 | grep ':::' | sed 's/.*CheckM v//')
    END_VERSIONS
    """
}
