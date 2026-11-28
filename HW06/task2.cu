#include "stencil.cuh"
#include <random>
#include <cstdio>
#include <cstdlib>

int main(int argc, char** argv) {
    unsigned int n = std::atoi(argv[1]);
    unsigned int R = std::atoi(argv[2]);
    unsigned int threads_per_block = std::atoi(argv[3]);

    // allocate host memory
    float* himage = new float[n];
    float* houtput = new float[n];
    float* hmask = new float[2 * R + 1];


    std::random_device rd;
    std::mt19937 gen(rd());
    // rng float values from -1.0 to 1.0.
    std::uniform_real_distribution<float> dist(-1.0f, 1.0f);

    // initialize host arrays
    for (unsigned int i = 0; i < n; i++) {
        himage[i] = dist(gen);
    }
       for (unsigned int i = 0; i < 2 * R + 1; i++) {
        hmask[i] = dist(gen);
    }


    // allocate device memory
    float* dimage;
    float* doutput;
    float* dmask;
    cudaMalloc(&dimage, n * sizeof(float));
    cudaMalloc(&doutput, n * sizeof(float));
    cudaMalloc(&dmask, (2 * R + 1) * sizeof(float));

    // copy host arrays to device
    cudaMemcpy(dimage, himage, n * sizeof(float), cudaMemcpyHostToDevice);
    cudaMemcpy(dmask, hmask, (2 * R + 1) * sizeof(float), cudaMemcpyHostToDevice);

    // create time
    cudaEvent_t start, stop;
    cudaEventCreate(&start);
    cudaEventCreate(&stop);
    cudaEventRecord(start);

    // run stencil
    stencil(dimage, dmask, doutput, n, R, threads_per_block);

    // record time
    cudaEventRecord(stop);
    cudaEventSynchronize(stop);

    // get time
    float ms = 0;
    cudaEventElapsedTime(&ms, start, stop);

    // copy result back to host
    cudaMemcpy(houtput, doutput, n * sizeof(float), cudaMemcpyDeviceToHost);

    // print out time, first element, and last element
    std::printf("%f\n", houtput[n - 1]);
    std::printf("%f\n", ms);

    // clean up events
    cudaEventDestroy(start);
    cudaEventDestroy(stop);

    // free device memory
    cudaFree(dimage);
    cudaFree(doutput);
    cudaFree(dmask);

    // free host memory
    delete[] himage;
    delete[] houtput;
    delete[] hmask;

}