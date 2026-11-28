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

# first do n = 2^(5..14) and threads_per_block = 1024
for p in {5..14}
do
    echo "n = 2^$p"
    ./task1 $((2**p)) 1024
done

# then do same but with threads_per_block = 512
for p in {5..14}
do
    echo "n = 2^$p"
    ./task1 $((2**p)) 512
done