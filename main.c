#include "stdio.h"
#include "stdlib.h"
#include "math.h"
#include "b64.h"


void test_math();

#define PRINT_HEX(arr, len) \
do { \
    for (int i = 0; i < len; i++) printf("%02x, ", arr[i]); \
} while(0) \


char* b64_encode(const uint8_t* input, int input_len) {
    int output_len = ((input_len + 2) / 3) * 4;
    char* output = (char*)malloc(output_len);
    if (!output) return NULL;

    for (int i = 0; i < (input_len + 2) / 3; i++) {
        uint8_t in[3] = {0};
        int remaining = input_len - i * 3;
        int chunk = remaining >= 3 ? 3 : remaining;
        for (int j = 0; j < chunk; j++) {
            in[j] = input[i * 3 + j];
        }
        b64_encode_block(in, (uint8_t*)&output[i * 4], chunk);
    }
    return output;
}


int main()
{
    // test_math();

    // {
    //     uint8_t in[3] = {1, 2, 3};
    //     uint8_t out[4] = {0};
    //     b64_encode_block(in, out, 3);
    //     printf("in: ");
    //     PRINT_HEX(in, 3);
    //     printf("\nout: ");
    //     PRINT_HEX(out, 4);
    //     printf("\n");
    // }

    {
        uint8_t input[] = {1, 2, 3, 4, 5, 6, 7};

        char* output = b64_encode(input, sizeof(input));
        int output_len = ((sizeof(input) + 2) / 3) * 4;


        printf("input: ");
        PRINT_HEX(input, sizeof(input));
        printf("\noutput: %.*s\n", output_len, output);
        // PRINT_HEX(output, sizeof(output));
        // printf("\n");
    }

}



void print_vector(int *a, int len)
{
    printf("[ ");
    for (int i = 0; i < len; i++)
    {
        printf("%d", a[i]);
        if (i != (len - 1))
            printf(", ");
    }
    printf(" ]\n");
}

void print_matrix(int *a, int w, int h)
{
    for (int r = 0; r < h; r++)
    {
        for (int c = 0; c < w; c++)
        {
            printf("%d", a[r * w + c]);
            if (c != (w - 1))
                printf(", ");
        }
        printf("\n");
    }
}

void test_math() {
    printf("Hello RISC-V\n");
    {
        int a = 5;
        int b = 3;
        printf("%d + %d = %d\n", a, b, add(a, b));
    }

    {
        int a[10] = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9};
        int b[10] = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9};
        printf("a = ");
        print_vector(a, 10);
        printf("b = ");
        print_vector(b, 10);

        printf("a•b = %d\n", dot(a, b, 10));

        add_vector(a, b, 10);

        printf("a+b = ");
        print_vector(a, 10);
    }

    {
        int a[] = {
            1, 0, 1,
            0, 1, 0,
            0, 0, 1};

        int b[] = {
            1, 2,
            3, 4,
            5, 6};

        printf("A=\n");
        print_matrix(a, 3, 3);

        printf("B=\n");
        print_matrix(b, 3, 2);

        int out[3*2];
        int err = mat_mul(a, 3, 3, b, 2, 3, out);
        if (err > 0) {
            printf("Matrix Mul Error: %d\n", err);
        }
        else {
            printf("AxB=\n");
            print_matrix(out, 2, 3);
        }

    }
}