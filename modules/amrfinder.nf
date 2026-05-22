/*
 * AMRFinderPlus - Antimicrobial resistance gene detection
 */

process AMRFINDERPLUS_UPDATE {
    label 'process_single'
    storeDir "${params.outdir}/databases/amrfinderplus"

    output:
    path "amrfinderdb/", emit: db
    path "versions.yml", emit: versions

    script:
    """
    mkdir -p amrfinderdb
    amrfinder --update --database amrfinderdb

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        amrfinderplus: \$(amrfinder --version)
    END_VERSIONS
    """

    stub:
    """
    mkdir -p amrfinderdb
    touch amrfinderdb/fake_db.txt

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        amrfinderplus: \$(amrfinder --version)
    END_VERSIONS
    """
}

process AMRFINDERPLUS_RUN {
    tag "$meta.id"
    label 'process_low'

    input:
    tuple val(meta), path(assembly)
    path db

    output:
    tuple val(meta), path("${meta.id}_amr.tsv"), emit: report
    tuple val(meta), path("${meta.id}_amr.fasta"), emit: genes
    path "versions.yml", emit: versions

    script:
    def args = task.ext.args ?: ''
    def organism = params.amrfinder_organism ? "--organism ${params.amrfinder_organism}" : ''
    """
    amrfinder \\
        --nucleotide $assembly \\
        --database $db \\
        $organism \\
        --threads $task.cpus \\
        --output ${meta.id}_amr.tsv \\
        --nucleotide_output ${meta.id}_amr.fasta \\
        $args

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        amrfinderplus: \$(amrfinder --version)
    END_VERSIONS
    """

    stub:
    """
    touch ${meta.id}_amr.tsv
    touch ${meta.id}_amr.fasta

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        amrfinderplus: \$(amrfinder --version)
    END_VERSIONS
    """
}
