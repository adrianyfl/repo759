#!/usr/bin/env zsh

#SBATCH -p instruction 
#SBATCH -J task2
#SBATCH -o task2.out 
#SBATCH -e task2.err
#SBATCH --mem=16G
#SBATCH --gpus=1 
#SBATCH --gpus-per-task=1

module load nvidia/cuda

nvcc task2.cu reduce.cu -Xcompiler -O3 -Xcompiler -Wall -Xptxas -O3 -std c++17 -o task2

# load all kernels when the CUDA context is created instead of on their first
# launch, so the one-time kernel loading cost is not inside the timed region
export CUDA_MODULE_LOADING=EAGER

# warm-up run (output discarded) to absorb one-time GPU/driver startup cost
./task2 1024 1024 > /dev/null

# do n = 2^(10..30) and threads_per_block = 1024
for p in {10..30}
do
    echo "n = 2^$p"
    ./task2 $((2**p)) 1024
done

# then do n = 2^(10..30) and threads_per_block = 512
for p in {10..30}
do
    echo "n = 2^$p"
    ./task2 $((2**p)) 512
done