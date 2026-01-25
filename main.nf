#!/usr/bin/env nextflow
include { qcontrol as qcontrol_raw } from './processes/qcontrol.nf'
include { qcontrol as qcontrol_trimmed } from './processes/qcontrol.nf'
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
    qcontrol_raw(reads)
    trimming(reads)
    qcontrol_trimmed(
        trimming.out.map { sid, r1, r2 ->
            tuple("${sid}_trimmed", [r1, r2])
        }
    )
    align(reference, trimming.out[0], refindex.out)
    faindex(reference)
    bamindex(align.out)
    varcall(reference, align.out.join(bamindex.out), faindex.out)
    flagstat(align.out)
    bcfstats(varcall.out)

    report(
        qcontrol_trimmed.out
            // .mix(qcontrol_raw.out)
            .mix(flagstat.out.map { it[1] })
            .mix(bcfstats.out.map { it[1] })
            .collect(),
        configmultiqc
    )
}