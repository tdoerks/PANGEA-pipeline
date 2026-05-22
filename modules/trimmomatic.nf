/*
 * Trimmomatic - Read trimming and adapter removal
 */

process TRIMMOMATIC {
    tag "$meta.id"
    label 'process_high'

    input:
    tuple val(meta), path(reads)
    path adapters

    output:
    tuple val(meta), path("*_trimmed.fastq.gz"), emit: trimmed_reads
    tuple val(meta), path("*_unpaired.fastq.gz"), emit: unpaired_reads
    tuple val(meta), path("*.log"), emit: log
    path "versions.yml", emit: versions

    script:
    def prefix = task.ext.prefix ?: "${meta.id}"
    def min_len = params.min_length ?: 50
    def avg_qual = params.avg_quality ?: 20
    """
    trimmomatic PE \\
        -threads $task.cpus \\
        ${reads[0]} ${reads[1]} \\
        ${prefix}_R1_trimmed.fastq.gz ${prefix}_R1_unpaired.fastq.gz \\
        ${prefix}_R2_trimmed.fastq.gz ${prefix}_R2_unpaired.fastq.gz \\
        ILLUMINACLIP:${adapters}:2:30:10 \\
        MINLEN:${min_len} \\
        AVGQUAL:${avg_qual} \\
        2> ${prefix}_trimmomatic.log

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        trimmomatic: \$(trimmomatic -version | sed 's/^//')
    END_VERSIONS
    """

    stub:
    def prefix = task.ext.prefix ?: "${meta.id}"
    """
    touch ${prefix}_R1_trimmed.fastq.gz
    touch ${prefix}_R2_trimmed.fastq.gz
    touch ${prefix}_R1_unpaired.fastq.gz
    touch ${prefix}_R2_unpaired.fastq.gz
    touch ${prefix}_trimmomatic.log

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        trimmomatic: \$(trimmomatic -version | sed 's/^//')
    END_VERSIONS
    """
}
