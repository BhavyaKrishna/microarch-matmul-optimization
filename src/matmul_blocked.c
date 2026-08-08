#include <stdio.h>
#include <stdlib.h>

#define N 512

void matmul_blocked(double *A, double *B, double *C, int n, int block) {
    for (int i = 0; i < n; i++)
        for (int j = 0; j < n; j++)
            C[i*n + j] = 0.0;

    for (int ii = 0; ii < n; ii += block)
      for (int jj = 0; jj < n; jj += block)
        for (int kk = 0; kk < n; kk += block)
          for (int i = ii; i < ii + block; i++)
            for (int j = jj; j < jj + block; j++) {
              double sum = C[i*n + j];
              for (int k = kk; k < kk + block; k++)
                sum += A[i*n + k] * B[k*n + j];
              C[i*n + j] = sum;
            }
}

int main(int argc, char **argv) {
    int block = argc > 1 ? atoi(argv[1]) : 32;
    if (block <= 0 || N % block != 0) {
        fprintf(stderr, "block size must be a positive divisor of %d (got %d)\n", N, block);
        return 1;
    }

    double *A = malloc(N*N*sizeof(double));
    double *B = malloc(N*N*sizeof(double));
    double *C = malloc(N*N*sizeof(double));

    for (int i = 0; i < N*N; i++) { A[i] = 1.0; B[i] = 2.0; }

    matmul_blocked(A, B, C, N, block);

    printf("block=%d C[0]=%f C[last]=%f\n", block, C[0], C[N*N-1]);
    free(A); free(B); free(C);
    return 0;
}
