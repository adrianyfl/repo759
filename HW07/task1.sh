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

# first do n = 2^(5..14) and block_dim = 16
for p in {5..14}
do
    echo "n = 2^$p"
    ./task1 $((2**p)) 16
done

# n = 2^14 and try different block_dim values
for block_dim in 8 16 32 64 128 256 512
do
    echo "n = 2^14, block_dim = $block_dim"
    ./task1 $((2**14)) $block_dim
done