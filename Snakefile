#Snakefile
#Snakefile
import os
from urllib.parse import unquote, urlparse

samples_file = config["samples_file"]

INPUTS = config.get("inputs", {})
CONTAINERS = config.get("containers", {})
DEPLOYMENT = config.get("deployment", "conda")

if DEPLOYMENT not in ("conda", "apptainer"):
    raise ValueError("Config deployment must be either 'conda' or 'apptainer'.")

RULES_DIR = "rules/" + DEPLOYMENT


GENOME_DIR = INPUTS.get("genome_output_dir", config.get("path_to_store_genome", "genome"))
GENOME_DOWNLOAD_URL = INPUTS.get("genome_download_url", "")
GENOME_ARCHIVE_NAME = os.path.basename(unquote(urlparse(GENOME_DOWNLOAD_URL).path))
if GENOME_DOWNLOAD_URL:
    if "path/to/your" in GENOME_DOWNLOAD_URL:
        raise ValueError("Replace the placeholder in inputs.genome_download_url with a direct FASTA download URL.")
    if not GENOME_ARCHIVE_NAME.lower().endswith(".gz"):
        raise ValueError("inputs.genome_download_url must point to a gzip-compressed FASTA file.")
    DOWNLOAD_FASTA_NAME = GENOME_ARCHIVE_NAME[:-3]
    if not DOWNLOAD_FASTA_NAME.lower().endswith((".fasta", ".fna", ".fa")):
        raise ValueError("The download URL filename must end in .fasta.gz, .fna.gz, or .fa.gz.")
else:
    DOWNLOAD_FASTA_NAME = ""

GENOME_FASTA_NAME = INPUTS.get("genome_fasta", DOWNLOAD_FASTA_NAME or config.get("genome_acc"))
if not GENOME_FASTA_NAME:
    raise ValueError("Set inputs.genome_download_url or inputs.genome_fasta for an existing local FASTA.")

CHROMOSOME_FILE = INPUTS.get("chromosomes_file", config.get("chromosomes", GENOME_DIR + "/chromosomes.tab"))

GENOME_FASTA_OUT = GENOME_DIR + "/" + GENOME_FASTA_NAME
GENOME_FASTA_GZ_OUT = GENOME_DIR + "/" + (GENOME_ARCHIVE_NAME or GENOME_FASTA_NAME + ".gz")
GENOME_FASTA_FAI_OUT = GENOME_FASTA_OUT + ".fai"
GENOME_FASTA_BWT_OUT = GENOME_FASTA_OUT + ".bwt.2bit.64"
GENOME_FASTA_DICT_OUT = GENOME_FASTA_OUT + ".dict"
PIPELINE_CONTAINER = CONTAINERS.get("pipeline", "docker://ghcr.io/your-github-user/mapping-snakemake:latest") # placeholder; will be replaced by config if defined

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


def get_chromosomes(_wildcards=None):
    chromosome_path = CHROMOSOME_FILE
    if not os.path.exists(chromosome_path):
        chromosome_path = checkpoints.index_genome.get().output.genome_chromosomes
    return read_chromosomes(chromosome_path)


def get_genotype_bcfs(wildcards):
    return expand(
        config['outdir'] + "/" + config['snp_calling'] + "_genotypes/" +
        config['runid'] + "/{chrom}_" + config['runid'] + ".bcf",
        chrom=get_chromosomes())

# Include separate rule files
include: RULES_DIR + "/rule_get_genome.yaml"
include: RULES_DIR + "/rule_trim.yaml"
include: RULES_DIR + "/rule_map.yaml"
include: RULES_DIR + "/rule_mark_duplicates.yaml"
include: RULES_DIR + "/rule_index.yaml"
include: RULES_DIR + "/rule_gatk3_indelrealign.yaml"
include: RULES_DIR + "/rule_index_realigned_bam.yaml"
include: RULES_DIR + "/rule_angsd.yaml"
include: RULES_DIR + "/rule_bcftools_gt.yaml"
include: RULES_DIR + "/rule_merge_bcf_make_vcf.yaml"

rule all:
    input:
    # get genotypes snps
        get_genotype_bcfs,
    # merge bcfs
        config['outdir'] + "/" + config['snp_calling'] + "_genotypes/" + config['runid'] + "/" + config['runid'] + ".merged.vcf.gz"