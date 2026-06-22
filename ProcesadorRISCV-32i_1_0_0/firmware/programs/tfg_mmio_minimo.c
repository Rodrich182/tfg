int main(void)
{
    *(volatile unsigned int *)0x00001000u = 0x1u;
    *(volatile unsigned int *)0x00001000u = 0x2u;
    *(volatile unsigned int *)0x00001000u = 0x4u;
    *(volatile unsigned int *)0x00001000u = 0x8u;

    *(volatile unsigned int *)0x00001000u =
        *(volatile unsigned int *)0x00001004u & 0xFu;

    for (;;) {
    }
}
