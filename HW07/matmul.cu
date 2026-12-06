#include "matmul.cuh"

// assumes blockDim.x = blockDim.y = block_dim
template<typename T>
__global__ void matmul_kernel(const T *A, const T *B, T *C, unsigned int n) {
    // block dimensions
    int block_dim = blockDim.x;

    // block index
    int bx = blockIdx.x;
    int by = blockIdx.y;

    // thread index
    int tx = threadIdx.x;
    int ty = threadIdx.y;

    // index of the first sub-matrix of A processed by the block
    int aBegin = n * block_dim * by;

    // index of the last sub-matrix of A processed by the block
    int aEnd = aBegin + n - 1;

    // step size used to iterate through the sub-matrices of A
    int aStep = block_dim;

    // index of the first sub-matrix of B processed by the block
    int bBegin = block_dim * bx;

    // step size used to iterate through the sub-matrices of B
    int bStep = block_dim * n;

    // element of the block sub-matrix that is computed by the thread
    T Csub = 0;

    // shared memory fo the sub-matrix of A and B
    extern __shared__ __align__(sizeof(double)) unsigned char smem[];
    T* As = reinterpret_cast<T*>(smem);
    T* Bs = As + block_dim * block_dim;

    // loop over all the sub-matrices of A and B required to compute the block
    for (int a = aBegin, b = bBegin; a <= aEnd; a += aStep, b += bStep) {
        // load tiles form global to shared memory, each thread loads one elemnt of two tiles form A & B
        As[ty * block_dim + tx] = A[a + n * ty + tx];
        Bs[ty * block_dim + tx] = B[b + n * ty + tx];

        // synchronize to make sure the tiles are loaded
        __syncthreads();

        // each thread in this block computes one element of the sub-matrix
        // thread with indexes ty and tx computes in this tile the entry [ty, tx]
        for (int k = 0; k < block_dim; ++k) {
            Csub += As[ty * block_dim + k] * Bs[k * block_dim + tx];
        }

        // synchronize to make sure that the preceding computation is done before loading two new tiles of A and B in the next iteration
        __syncthreads();
    }

    // write the block sub-matrix to global memory
    // each thread writes one element
    int c = n * block_dim * by + block_dim * bx;
    C[c + n * ty + tx] = Csub;
}

template<typename T>
void matmul_launch(const T *A, const T *B, T *C, unsigned int n,
                   unsigned int block_dim) {
    // grid dimensions
    dim3 dimGrid((n + block_dim - 1) / block_dim, (n + block_dim - 1) / block_dim);
    // block dimensions
    dim3 dimBlock(block_dim, block_dim);

    // launch kernel
    size_t shared_mem_size = 2 * block_dim * block_dim * sizeof(T);
    matmul_kernel<<<dimGrid, dimBlock, shared_mem_size>>>(A, B, C, n);

    // synchronize device
    cudaDeviceSynchronize();
}

// the three functions in header file
__host__ void matmul_1(const int *A, const int *B, int *C, unsigned int n,
                   unsigned int block_dim) {
    matmul_launch(A, B, C, n, block_dim);
}

__host__ void matmul_2(const float *A, const float *B, float *C, unsigned int n,
                   unsigned int block_dim) {
    matmul_launch(A, B, C, n, block_dim);
}

__host__ void matmul_3(const double *A, const double *B, double *C,
                   unsigned int n, unsigned int block_dim) {
    matmul_launch(A, B, C, n, block_dim);
}