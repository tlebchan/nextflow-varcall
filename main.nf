#!/usr/bin/env nextflow
include {qcontrol} from './processes/qcontrol.nf'
include {refindex} from './processes/refindex.nf'
include {align} from './processes/align.nf'
include {faindex} from './processes/faindex.nf'
include {bamindex} from './processes/bamindex.nf'
include {varcall} from './processes/varcall.nf'
include {bcfstats} from './processes/bcfstats.nf'
include {flagstat} from './processes/flagstat.nf'
include {report} from './processes/report.nf'
include {trimming} from './processes/trimming.nf'

workflow {
    reads = channel.fromFilePairs(params.reads)
    reference = channel.fromPath(params.reference).collect()
    configmultiqc = channel.fromPath(params.configmultiqc).collect()
    refindex(reference)
    qcontrol(reads)
    trimming(reads)
    align(reference, trimming.out[0], refindex.out)
    faindex(reference)
    bamindex(align.out)
    varcall(reference, align.out.join(bamindex.out), faindex.out)
    flagstat(align.out)
    bcfstats(varcall.out)

    report(
        qcontrol.out[0]
            .mix(qcontrol.out[1])
            .mix(flagstat.out.map { it -> it[1]})
            .mix(bcfstats.out.map { it -> it[1]})
            .collect(),
        configmultiqc
        )
}