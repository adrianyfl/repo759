#!/usr/bin/env zsh

#SBATCH -p instruction 
#SBATCH -J task1
#SBATCH -o task1.out 
#SBATCH -e task1.err
#SBATCH --mem=16G
#SBATCH --gpus=1 
#SBATCH --gpus-per-task=1

module load nvidia/cuda

nvcc task1.cu matmul.cu -Xcompiler -O3 -Xcompiler -Wall -Xptxas -O3 -std c++17 -o task1

# load all kernels when the CUDA context is created instead of on their first
# launch, so the one-time kernel loading cost is not inside the timed region
export CUDA_MODULE_LOADING=EAGER

# warm-up run (output discarded) to absorb one-time GPU/driver startup cost
./task1 32 16 > /dev/null

# first do n = 2^(5..14) and block_dim = 16
for p in {5..14}
do
    echo "n = 2^$p"
    ./task1 $((2**p)) 16
done

# n = 2^14 and try different block_dim values
for block_dim in 4 8 16 32
do
    echo "n = 2^14, block_dim = $block_dim"
    ./task1 $((2**14)) $block_dim
done