process qcontrol {
    conda 'bioconda::fastqc'
    container 'staphb/fastqc'
    publishDir 'results/qcontrol'
    tag "$sid"
    memory '2 GB'

    input:
    tuple val(sid), path(reads)
    
    output:
    path("*_fastqc.zip")
    
    script:
    """
    fastqc \
        ${reads[0]} \
        ${reads[1]}
    """

}