# run Snakemake on Redfish data on the Cloud... 
This uses snakemake and conda for now... 

## Install snakemake 
```sh
mamba create --name snakemake python=3.11 snakemake -c conda-forge -c bioconda
conda activate snakemake # check snakemake version, should be > 8 
conda install bioconda::samtools
conda install -c conda-forge snakemake-executor-plugin-slurm
conda install bioconda::snakemake-executor-plugin-slurm
conda install bioconda::snakemake-executor-plugin-cluster-generic
```

## get your Genome
```sh
mkdir genome/
# could use ...
wget  https://ftp.ncbi.nlm.nih.gov/.your/genome/path/yourgenome_genomic.fna.gz
# unzip it ...
GENOME=yourgenome_genomic.fna
gunzip $GENOME.gz
#index genome
samtools faidx $GENOME
# get a list of chromsomes 
cut -f1 $GENOME.fai > genome/chromosomes.tab
cd ..
```
```

## How to run snakemake...
1. I usually activate a screen and run this inside 
```sh
conda activate snakemake
export CONDA_ENVS_PATH="/path/to/somewhere" # a path to allow snakemae to build your conda envs, I like to do it in the project directory unless you have alot of space on your home directory where mamba/conda will normally make envs, or tell snakemake directry
export CONDA_PKGS_DIRS="/path/to/somewhere"
mkdir -p $CONDA_ENVS_PATH
mkdir -p $CONDA_PKGS_DIRS
```
2. Make a list of files to operate on, call it wahtever you want. Inside it must be the name of the sample used to name the fastq file 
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
     --conda-prefix $CONDA_ENVS_PATH \
     --conda-cleanup-pkgs -j 24 \
     --use-conda \
     --executor slurm \
     --default-resources runtime=40:00:00 clusters=gpsc8 slurm_partition=standard slurm_account=grdi_genarcc \
     --profile snake_profiles/slurm_gpsc\
     --rerun-incomplete
```    


