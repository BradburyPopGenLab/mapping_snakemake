# run Snakemake to map reads and get a VCF 
This Snakemake workflow supports both Conda environments and Apptainer containers.

## Choose Conda or Apptainer rules
Rule implementations are separated into `rules/conda/` and `rules/apptainer/`.
Set `deployment` in the config to choose the folder. It defaults to `conda` if
omitted:

```yaml
deployment: "apptainer"
containers:
    pipeline: "docker://ghcr.io/your-github-user-or-org/mapping-snakemake:latest"
    get_genome: "docker://ghcr.io/your-github-user-or-org/mapping-snakemake:latest"
```

For Conda, set `deployment: "conda"` and run Snakemake with
`--software-deployment-method conda`. 
For Apptainer, set
xxxx
`deployment: "apptainer"` and use `--software-deployment-method apptainer`.
xxx

`containers.pipeline` is used by the main rules, while
`containers.get_genome` is the image for genome indexing and
mapping rules.

## Install snakemake 
```sh
mamba create --name snakemake python=3.11 snakemake -c conda-forge -c bioconda
conda activate snakemake # check snakemake version, should be > 8 
conda install -c conda-forge snakemake-executor-plugin-slurm apptainer
conda install bioconda::snakemake-executor-plugin-cluster-generic
```

Set these config keys in the config.yaml file before you run Snakemake:

```yaml
inputs:
    genome_output_dir: "genome"
    genome_fasta: "yourgenome_genomic.fna"
    assembly_id: "yourgenome_genomic"
    genome_download_url: "https://ftp.ncbi.nlm.nih.gov/path/to/yourgenome_genomic.fa.gz"
    chromosomes_file: "genome/chromosomes.tab"

containers:
    pipeline: "docker://ghcr.io/your-github-user-or-org/mapping-snakemake:latest"
    get_genome: "docker://ghcr.io/your-github-user-or-org/mapping-snakemake:latest"
```

Notes:
1. `download_genome` writes the uncompressed FASTA to `inputs.genome_output_dir/inputs.genome_fasta`.
2. `index_genome` creates the `.fai`, `bwa-mem2` index, and `genome/chromosomes.tab`.
3. If you already have the FASTA locally, place it at `inputs.genome_output_dir/inputs.genome_fasta` and leave `genome_download_url` empty.
4. The workflow can now run from one custom image. Set `containers.pipeline` to the GHCR image and either set `containers.get_genome` to the same value or omit it.


## How to run snakemake...
1. Activate a screen and run this inside 
```sh
conda activate snakemake
export CONDA_ENVS_PATH="/path/to/somewhere" # a path to allow snakemae to build your conda envs, I like to do it in the project directory unless you have alot of space on your home directory where mamba/conda will normally make envs, or tell snakemake directry
export CONDA_PKGS_DIRS="/path/to/somewhere"
mkdir -p $CONDA_ENVS_PATH
mkdir -p $CONDA_PKGS_DIRS
```
2. Make a list of files to operate on, call it whatever you want. Inside it must be the name of the sample used to name the fastq file 
```sh
touch sample.tab
files=($(find . -type f -name "*_R1.fastq.gz")) 
for file in "${files[@]}"; do
    echo "$(basename "${file%_R1.fastq.gz}")" >> sample.tab
done 
```

3. Now edit your config file ...

4. Run this 
```sh
ulimit -n 100000 # if your genotyping fails or can't find files, ensure this line is run
```
## Submission on the CLOUD ...
Note: use flag --dry-run to test your DAG 
An example:

```sh
snakemake --profile snake_profiles/slurm/ \
--software-deployment-method apptainer \
--executor cluster-generic \
--cluster-generic-submit-cmd 'sbatch --partition={resources.slurm_partition} --cpus-per-task={resources.cpus_per_task} --mem-per-cpu={resources.mem_per_cpu} --job-name={rule}' \
--verbose \
--jobs 20  \
--rerun-triggers mtime \
--rerun-incomplete
```
## Submission on the GPSC ...
An example:

```sh
snakemake  \
     --configfile config_bcftools.yaml \
    --software-deployment-method apptainer \
     --executor slurm \
     --default-resources runtime=40:00:00 clusters=gpsc8 slurm_partition=standard slurm_account=grdi_genarcc \
     --profile snake_profiles/slurm_gpsc\
     --rerun-incomplete
```    
