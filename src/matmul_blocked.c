#include <stdio.h>
#include <stdlib.h>

#define N 512
#define BLOCK 32

void matmul_blocked(double *A, double *B, double *C, int n) {
    for (int i = 0; i < n; i++)
        for (int j = 0; j < n; j++)
            C[i*n + j] = 0.0;

    for (int ii = 0; ii < n; ii += BLOCK)
      for (int jj = 0; jj < n; jj += BLOCK)
        for (int kk = 0; kk < n; kk += BLOCK)
          for (int i = ii; i < ii + BLOCK; i++)
            for (int j = jj; j < jj + BLOCK; j++) {
              double sum = C[i*n + j];
              for (int k = kk; k < kk + BLOCK; k++)
                sum += A[i*n + k] * B[k*n + j];
              C[i*n + j] = sum;
            }
}

int main() {
    double *A = malloc(N*N*sizeof(double));
    double *B = malloc(N*N*sizeof(double));
    double *C = malloc(N*N*sizeof(double));

    for (int i = 0; i < N*N; i++) { A[i] = 1.0; B[i] = 2.0; }

    matmul_blocked(A, B, C, N);

    printf("C[0]=%f C[last]=%f\n", C[0], C[N*N-1]);
    free(A); free(B); free(C);
    return 0;
}
