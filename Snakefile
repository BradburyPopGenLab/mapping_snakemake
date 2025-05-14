#Snakefile
configfile: "config.yaml"  
samples_file = config["samples_file"]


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
localrules: get_genome, chrom_list

include: "rules/rule_get_genome.yaml"
#include: "rules/rule_trim.yaml"
#include: "rules/rule_map.yaml"
#include: "rules/rule_mark_duplicates.yaml"
#include: "rules/rule_index.yaml"
#include: "rules/rule_gatk3_indelrealign.yaml"
#include: "rules/rule_index_realigned_bam.yaml"
#include: "rules/rule_get_valid_bams.yaml" 
include: "rules/rule_angsd.yaml"
include: "rules/rule_bcftools_gt.yaml"
#include: "rules/rule_merge_bcf_make_vcf.yaml"


# # A checkpoint to force run get genome 
# checkpoint chrom_list:
#     input:
#          rules.get_genome.output.chrom_file  # Check for this file from get_genome
#     output:
#         "genome/chromosomes.done"
#     run:
#         if os.path.exists("genome/chromosomes.tab"):
#             # If chromosomes.tab exists, create the 'done' file
#             with open("genome/chromosomes.done", "w") as done_file:
#                 done_file.write("Chromosome file exists. Processed.\n")
#             print("Chromosomes file exists. Created 'chromosomes.done'.")
#         else:
#             # If chromosomes.tab doesn't exist, just create the checkpoint file and trigger the next step
#             print("Chromosomes file missing. Rule needs to run.")
        


# # Use a function to retrieve the chromsomes to be used as wildcard later
# # Function to get chromosomes from the generated file
# def get_chromosomes():
#     chrom_file = rules.get_genome.output.chrom_file  # This is where the chromosome file is output by get_genome
#     with open(chrom_file, "r") as f:
#         # Read each line, strip extra whitespace, and only keep non-empty lines
#         return [line.strip() for line in f if line.strip()]

# # Assign genome path dynamically
# genome = "{config['path_to_store_genome']}/{config['genome_acc']}" #get_final_genome(None)  # This sets genome based on checkpoint

# def get_bcf_outputs(wildcards):
#     return expand(
#         config['outdir'] + "/" + config['snp_calling'] + "_genotypes/" +
#         config['runid'] + "/{chrom}_" + config['runid'] + ".bcf",
#         chrom=get_chromosomes()
#     )

# Rule all: defines the final outputs

# Read chromsomes file using built-in CSV
def read_chrom(file_path):
    chroms = []
    with open(file_path, "r") as f:
        for line in f:
            chrom = line.strip()  # remove any surrounding whitespace
            if chrom:  # ignore empty lines
                chroms.append(chrom)
    return chroms
chromosome_file = "genome/chromosomes.tab"
chromosomes = read_chrom(chromosome_file)
genome = "{config['path_to_store_genome']}/{config['genome_acc']}" #get_final_genome(None)  # This sets genome based on checkpoint

rule all:
    input:
         expand(
         config['outdir'] + "/" + config['snp_calling'] + "_genotypes/" +
         config['runid'] + "/{chrom}_" + config['runid'] + ".bcf",
         chrom=chromosomes)
