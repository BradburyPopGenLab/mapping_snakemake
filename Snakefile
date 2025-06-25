#Snakefile
configfile: "config.yaml"  
samples_file = config["samples_file"]
chromosome_file =  config["chromosomes"]
chromosomes = [line.strip() for line in open("genome/chromosomes.tab") if line.strip()]
genome = "{config['path_to_store_genome']}/{config['genome_acc']}" #get_final_genome(None)  # This sets genome based on checkpoint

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

# Include separate rule files
#include: "rules/rule_get_genome.yaml"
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
    # get bams from mapping samples
        expand(
            config['outdir'] + "/", "{sample}.realigned.bam",
            sample=samples
        ),
    # get genotypes snps
         expand(
         config['outdir'] + "/" + config['snp_calling'] + "_genotypes/" +
         config['runid'] + "/{chrom}_" + config['runid'] + ".bcf",
         chrom=chromosomes), 
    # merge bcfs
        config['outdir'] + "/" + config['snp_calling'] + "_genotypes/" + config['runid'] + "/" + config['runid'] + ".merged.vcf.gz"

