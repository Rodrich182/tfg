#define LED_ADDR 0x00001000u
#define BTN_ADDR 0x00001004u

#define BTN_COUNT_MASK 0x2u
#define BTN_NEXT_MASK  0x4u
#define BTN_PREV_MASK  0x8u
#define ALL_BTN_MASK   0xFu
#define LED_MASK       0xFu

#define WAIT_BUTTON_SETTLE   60000u
#define WAIT_ANIMATION_LOOPS 250000u

enum demo_stage {
    STAGE_FIB = 0,
    STAGE_ALL_ON = 1,
    STAGE_COUNTER = 2,
    STAGE_ANIMATION = 3
};

static unsigned int fib(unsigned int n)
{
    unsigned int a = 0u;
    unsigned int b = 1u;
    unsigned int i;

    if (n == 0u) {
        return 0u;
    }

    for (i = 0u; i < n; ++i) {
        unsigned int next = a + b;
        a = b;
        b = next;
    }

    return a;
}

int main(void)
{
    enum demo_stage stage = STAGE_FIB;
    unsigned int counter = 0u;
    unsigned int pattern = 0x1u;
    unsigned int moving_left = 1u;
    unsigned int fib_result = fib(2u);
    unsigned int buttons;
    volatile unsigned int i;

    while ((*(volatile unsigned int *)BTN_ADDR & ALL_BTN_MASK) != 0u) {
    }

    for (;;) {
        buttons = *(volatile unsigned int *)BTN_ADDR & ALL_BTN_MASK;

        if (stage == STAGE_FIB) {
            *(volatile unsigned int *)LED_ADDR = fib_result & LED_MASK;
        } else if (stage == STAGE_ALL_ON) {
            *(volatile unsigned int *)LED_ADDR = LED_MASK;
        } else if (stage == STAGE_COUNTER) {
            *(volatile unsigned int *)LED_ADDR = counter & LED_MASK;
        } else {
            *(volatile unsigned int *)LED_ADDR = pattern & LED_MASK;

            for (i = 0u; i < WAIT_ANIMATION_LOOPS; ++i) {
                __asm__ volatile ("" ::: "memory");
            }
        }

        if ((buttons & BTN_NEXT_MASK) != 0u) {
            for (i = 0u; i < WAIT_BUTTON_SETTLE; ++i) {
                __asm__ volatile ("" ::: "memory");
            }

            if ((*(volatile unsigned int *)BTN_ADDR & BTN_NEXT_MASK) != 0u) {
                if (stage == STAGE_ANIMATION) {
                    stage = STAGE_FIB;
                } else {
                    stage = (enum demo_stage)(stage + 1);
                }

                counter = 0u;
                pattern = 0x1u;
                moving_left = 1u;

                while ((*(volatile unsigned int *)BTN_ADDR & BTN_NEXT_MASK) != 0u) {
                }
            }
        } else if ((buttons & BTN_PREV_MASK) != 0u) {
            for (i = 0u; i < WAIT_BUTTON_SETTLE; ++i) {
                __asm__ volatile ("" ::: "memory");
            }

            if ((*(volatile unsigned int *)BTN_ADDR & BTN_PREV_MASK) != 0u) {
                if (stage == STAGE_FIB) {
                    stage = STAGE_ANIMATION;
                } else {
                    stage = (enum demo_stage)(stage - 1);
                }

                counter = 0u;
                pattern = 0x1u;
                moving_left = 1u;

                while ((*(volatile unsigned int *)BTN_ADDR & BTN_PREV_MASK) != 0u) {
                }
            }
        } else if ((stage == STAGE_COUNTER) && ((buttons & BTN_COUNT_MASK) != 0u)) {
            for (i = 0u; i < WAIT_BUTTON_SETTLE; ++i) {
                __asm__ volatile ("" ::: "memory");
            }

            if ((*(volatile unsigned int *)BTN_ADDR & BTN_COUNT_MASK) != 0u) {
                counter = (counter + 1u) & LED_MASK;

                while ((*(volatile unsigned int *)BTN_ADDR & BTN_COUNT_MASK) != 0u) {
                }
            }
        } else if (stage == STAGE_ANIMATION) {
            if (moving_left != 0u) {
                pattern = pattern << 1u;
                if (pattern >= 0x8u) {
                    pattern = 0x8u;
                    moving_left = 0u;
                }
            } else {
                pattern = pattern >> 1u;
                if (pattern <= 0x1u) {
                    pattern = 0x1u;
                    moving_left = 1u;
                }
            }
        }
    }
}
