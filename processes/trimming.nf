process trimming {
    conda 'bioconda::trimmomatic'
    container 'staphb/trimmomatic:latest'
    publishDir 'results/trimming'
    tag "$sid"

    input:
    tuple val(sid), path(reads)
    
    output:
    tuple val(sid), path("${sid}_trimmed_R1.fq.gz"), path("${sid}_trimmed_R2.fq.gz")
    
    script:
    """
    trimmomatic PE \
        ${reads[0]} ${reads[1]} \
        ${sid}_trimmed_R1.fq.gz ${sid}_unpaired_R1.fq.gz \
        ${sid}_trimmed_R2.fq.gz ${sid}_unpaired_R2.fq.gz \
        ILLUMINACLIP:TruSeq3-PE.fa:2:30:10:2:True LEADING:3 TRAILING:3 MINLEN:36
    """

}