 # run Snakemake on Redfish data on the Cloud... 

## How I install snakemake 
mkdir -p /home/dad003/tmp/conda_envs/
export CONDA_ENVS_PATH="/home/dad003/tmp/conda_envs/"
## setup snakemake
mamba create --name snakemake_env python=3.11 snakemake -c conda-forge -c bioconda
conda activate snakemake_env # check snakemake version, should be > 8 
conda install pandas
conda install -c conda-forge snakemake-executor-plugin-slurm
conda install bioconda::snakemake-executor-plugin-slurm
conda install snakemake-executor-plugin-cluster-generic

## How I run snakemake...
conda activate snakemake_env
export CONDA_ENVS_PATH="/home/dad003/tmp/conda_envs/"
cd /fs/redfish-work/dad003

### make a list of files to operate on 
touch sample.tab
files=($(find . -type f -name "*_R1.fastq.gz")) 
for file in "${files[@]}"; do
    echo "$(basename "${file%_R1.fastq.gz}")" >> sample.tab
done 

### edit your config file ...

## Submission on the cloud ...
snakemake --profile profiles/slurm/ \
--executor cluster-generic \
--cluster-generic-submit-cmd 'sbatch --partition={resources.slurm_partition} --cpus-per-task={resources.cpus_per_task} --mem-per-cpu={resources.mem_per_cpu} --job-name={rule}' \
--verbose \
--rerun-triggers mtime \
--jobs 100 --rerun-incomplete --retry 3 #--touch