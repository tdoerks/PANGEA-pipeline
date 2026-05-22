/*
 * MultiQC - Aggregate QC reports from multiple tools
 */

process MULTIQC {
    label 'process_single'

    input:
    path ('fastqc/*')
    path ('trimmomatic/*')
    path ('prokka/*')
    path multiqc_config, stageAs: 'multiqc_config.yml'

    output:
    path "*multiqc_report.html", emit: report
    path "*_data"              , emit: data
    path "*_plots"             , optional:true, emit: plots
    path "versions.yml"        , emit: versions

    script:
    def args = task.ext.args ?: ''
    def config = multiqc_config ? "--config $multiqc_config" : ''
    def title = params.multiqc_title ? "--title \"${params.multiqc_title}\"" : ''
    """
    multiqc \\
        --force \\
        $args \\
        $config \\
        $title \\
        .

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        multiqc: \$(multiqc --version | sed 's/multiqc, version //')
    END_VERSIONS
    """

    stub:
    """
    mkdir multiqc_data
    touch multiqc_report.html

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        multiqc: \$(multiqc --version | sed 's/multiqc, version //')
    END_VERSIONS
    """
}
