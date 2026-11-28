#!/usr/bin/env zsh

#SBATCH -p instruction 
#SBATCH -J task2
#SBATCH -o task2.out 
#SBATCH -e task2.err
#SBATCH --mem=16G
#SBATCH --gpus=1 
#SBATCH --gpus-per-task=1

module load nvidia/cuda

nvcc task2.cu stencil.cu -Xcompiler -O3 -Xcompiler -Wall -Xptxas -O3 -std c++17 -o task2

# first do n = 2^(10..29) and threads_per_block = 1024 R = 128
for p in {10..29}
do
    echo "n = 2^$p"
    ./task2 $((2**p)) 128 1024
done

# then do same but with threads_per_block = 512
for p in {10..29}
do
    echo "n = 2^$p"
    ./task2 $((2**p)) 128 512
done