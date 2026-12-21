#include <stdio.h>

int main(void) {
  printf("hello from glibc %d.%d headers\n", __GLIBC__, __GLIBC_MINOR__);
  return 0;
}
