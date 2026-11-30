extern void stage2_serial_puts(const char *message);

void stage2_main(void)
{
    stage2_serial_puts("stage 2 (C): hello\r\n");
}
