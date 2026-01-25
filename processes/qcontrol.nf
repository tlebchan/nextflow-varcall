process qcontrol {
    conda 'bioconda::fastqc'
    container 'staphb/fastqc'
    publishDir 'results/qcontrol'
    tag "$sid"
    memory '2 GB'

    input:
    tuple val(sid), path(reads)
    
    output:
    path("${sid}_R1_fastqc/fastqc_data.txt")
    path("${sid}_R2_fastqc/fastqc_data.txt")
    
    script:
    """
    fastqc \
        --extract --delete \
        ${reads[0]} \
        ${reads[1]}
    """

}