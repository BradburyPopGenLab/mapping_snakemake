#Snakefile
samples_file = config["samples_file"]
chromosome_file =  config["chromosomes"]

# Read samples using built-in CSV
def read_samples(file_path):
    samples = []
    with open(file_path, "r") as f:
        for line in f:
            sample = line.strip()  # remove any surrounding whitespace
            if sample:  # ignore empty lines
                samples.append(sample)
    return samples

samples = read_samples(samples_file)

def read_chromosomes(file_path):
    chromosomes = []
    with open(file_path, "r") as f:
        for line in f:
            chrom = line.strip()
            if chrom:
                chromosomes.append(chrom)
    return chromosomes

chromosomes = read_chromosomes(chromosome_file)

# Include separate rule files
include: "rules/rule_get_genome.yaml"
include: "rules/rule_trim.yaml"
include: "rules/rule_map.yaml"
include: "rules/rule_mark_duplicates.yaml"
include: "rules/rule_index.yaml"
include: "rules/rule_gatk3_indelrealign.yaml"
include: "rules/rule_index_realigned_bam.yaml"
include: "rules/rule_angsd.yaml"
include: "rules/rule_bcftools_gt.yaml"
include: "rules/rule_merge_bcf_make_vcf.yaml"

rule all:
    input:
    # get genotypes snps
        expand(
        config['outdir'] + "/" + config['snp_calling'] + "_genotypes/" +
        config['runid'] + "/{chrom}_" + config['runid'] + ".bcf",
        chrom=chromosomes), 
    # merge bcfs
        config['outdir'] + "/" + config['snp_calling'] + "_genotypes/" + config['runid'] + "/" + config['runid'] + ".merged.vcf.gz"