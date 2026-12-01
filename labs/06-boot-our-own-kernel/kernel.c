#include <stdint.h>

// start snippet ports
#define COM1 0x3f8

static inline void outb(uint16_t port, uint8_t value)
{
    __asm__ volatile ("outb %0, %1" : : "a"(value), "Nd"(port));
}

static inline uint8_t inb(uint16_t port)
{
    uint8_t value;

    __asm__ volatile ("inb %1, %0" : "=a"(value) : "Nd"(port));
    return value;
}
// end snippet ports

// start snippet serial
// The loader left COM1 configured; we only need to send bytes.
static void serial_putc(char c)
{
    while ((inb(COM1 + 5) & 0x20) == 0)
        ;   // Wait until the transmit holding register is empty.
    outb(COM1, c);
}

static void serial_puts(const char *s)
{
    while (*s)
        serial_putc(*s++);
}
// end snippet serial

// start snippet main
void kernel_main(uint32_t magic)
{
    if (magic != BOOT_MAGIC)
        serial_puts("kernel: not started by our loader\r\n");
    serial_puts("kernel: hello\r\n");
}
// end snippet main
