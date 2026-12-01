#include <stddef.h>
#include <stdint.h>

#define KERNEL_SIZE (KERNEL_SECTORS * 512)

extern void stage2_serial_puts(const char *message);
extern void stage2_enter_kernel(uint32_t entry) __attribute__((noreturn));

// start snippet support
// GCC may emit calls to these even in freestanding code, so we supply them.
void *memcpy(void *dest, const void *src, size_t n)
{
    unsigned char *d = dest;
    const unsigned char *s = src;

    while (n--)
        *d++ = *s++;
    return dest;
}

void *memset(void *dest, int c, size_t n)
{
    unsigned char *d = dest;

    while (n--)
        *d++ = (unsigned char)c;
    return dest;
}
// end snippet support

// start snippet main
void stage2_main(void)
{
    stage2_serial_puts("stage 2 (C): copying kernel to 0x100000\r\n");
    memcpy((void *)KERNEL_LOAD, (const void *)KERNEL_BUFFER, KERNEL_SIZE);
    stage2_enter_kernel(KERNEL_LOAD);
}
// end snippet main
