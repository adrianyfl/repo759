#include "stencil.cuh"

__global__ void stencil_kernel(const float* image, const float* mask, float* output, unsigned int n, unsigned int R) {

    extern __shared__ float smem[];
    float* s_mask = smem;
    float* s_image = s_mask + (2 * R + 1);
    float* s_out = s_image + blockDim.x + 2 * R;

    int t = threadIdx.x;
    long start = (long)blockIdx.x * blockDim.x;
    long i = start + t;
    int r = (int) R;

    // load mask
    if (t < 2 * r + 1) s_mask[t] = mask[t];

    // load image
    s_image[t + r] = (i < n) ? image[i] : 1.0f;

    // load edges
    if (t < r) {
        long left = start - r + t;
        long right = start + blockDim.x + t;
        s_image[t] = (left >= 0) ? image[left] : 1.0f;
        s_image[t + r + blockDim.x] = (right < n) ? image[right] : 1.0f;
    }

    // synch to make sure everything is loaded
    __syncthreads();

    // compute result
    if (i < n) {
        float sum = 0.0f;
        for (int j = -r; j <= r; j ++) sum += s_image[t + r + j] * s_mask[j + r];
        s_out[t] = sum;
        output[i] = s_out[t];
    }
}

__host__ void stencil(const float* image,
                      const float* mask,
                      float* output,
                      unsigned int n,
                      unsigned int R,
                      unsigned int threads_per_block) {
    unsigned int blocks = (n + threads_per_block - 1) / threads_per_block;
    size_t shmem = ((2 * R + 1) + (threads_per_block + 2 * R) + threads_per_block) * sizeof(float);
    stencil_kernel<<<blocks, threads_per_block, shmem>>> (image, mask, output, n, R);
    cudaDeviceSynchronize();
}