#include <stdint.h>
#include "data.h"

#define TEST_COUNT 20



volatile uint32_t result[TEST_COUNT];

int main()
{
uint32_t a = op1[0];
uint32_t b = op2[0];
uint32_t r;

asm volatile(
    "add %0, %1, %2\n"
    : "=r"(r)        // output
    : "r"(a), "r"(b) // inputs
);

result[0] = r;    
 
    while(1);

}
