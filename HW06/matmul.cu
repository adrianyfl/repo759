#include "matmul.cuh"

__global__ void matmul_kernel(const float *A, const float *B, float *C, size_t n) {
    size_t idx = blockIdx.x * blockDim.x + threadIdx.x;

    // return spare threads
    if (idx >= n * n) return;

    // row of A and column of B to compute (row, col) of C
    int row = idx / n;
    int col = idx % n;

    // compute sum
    float sum = 0.0f;
    for (size_t i = 0; i < n; i ++) sum += A[row * n + i] * B[i * n + col];
    C[idx] = sum;
}


void matmul(const float* A, const float* B, float* C, size_t n, unsigned int threads_per_block) {
    size_t total = n * n;
    unsigned int blocks = (total + threads_per_block - 1) / threads_per_block;
    matmul_kernel<<<blocks, threads_per_block>>>(A, B, C, n);
    cudaDeviceSynchronize();
}