#version 450
#extension GL_EXT_debug_printf : enable
#extension GL_EXT_shader_explicit_arithmetic_types : enable
#extension GL_EXT_shader_atomic_int64 : enable

const uint8_t op_append = uint8_t(0);
const uint8_t op_multiply = uint8_t(1);
const uint8_t op_devide = uint8_t(2);
const uint8_t op_replace = uint8_t(3);
const uint8_t op_to_octal = uint8_t(4);
const uint8_t op_remove = uint8_t(5);

struct Button {
    uint8_t operation;
    uint16_t value1;
    uint16_t value2;
};

layout(local_size_x = 256) in;

layout(set = 0, binding = 0) buffer Input1 { Button buttons[]; };
layout(set = 0, binding = 1) buffer Output { uint64_t result; };

layout(push_constant) uniform PushConstants { uint N; }; // number of elements

uint numbersCount = 0;
uint16_t[1000] numbers;

uint16_t press(uint16_t number, Button button) {
    if (button.operation == op_append)
        return (number * uint16_t(10)) + button.value1;
    if (button.operation == op_multiply)
        return (number) * button.value1;
    if (button.operation == op_devide)
        return (number) / button.value1;
    if (button.operation == op_replace) {
        if (number == 0 && button.value1 == 0)
            return button.value2;

        uint16_t rpl = uint16_t(0);
        uint16_t pow10 = uint16_t(1);
        uint16_t div = number;
        uint16_t mod;
        while (div != 0) {
            mod = div % uint16_t(10);
            div = div / uint16_t(10);
            if (mod == button.value1) mod = button.value2;
            rpl += pow10 * mod;
            pow10 = pow10 * uint16_t(10);
        }
        return rpl;
    }
    if (button.operation == op_to_octal) {
        uint16_t oct = uint16_t(0);
        uint16_t pow10 = uint16_t(1);
        uint16_t div = number;
        uint16_t mod;
        while (div != 0) {
            mod = div % uint16_t(8);
            div = div / uint16_t(8);
            oct += pow10 * mod;
            pow10 = pow10 * uint16_t(10);
        }
        return oct;
    }
    if (button.operation == op_remove)
        return (number) / uint16_t(10);

    debugPrintfEXT("day01.comp[%i]: Not implemented button %i %i %i", gl_GlobalInvocationID.x, button.operation, button.value1, button.value2);
    return uint16_t(0);
}

void evaluateNumberAfter3(uint16_t number) {
    bool found = false;
    for (int z = 0; z < numbersCount; z++)
        if (numbers[z] == number)
            found = true;

    if (!found) {
        numbers[numbersCount] = number;
        numbersCount++;
        atomicAdd(result, number);
    }
}

void part01() {
    uint idx = gl_GlobalInvocationID.x;
    if (idx != 0) return;

    numbersCount = 0;
    for (uint i = 0; i < numbers.length(); i++)
        numbers[i] = uint16_t(0);

    for (uint i = 0; i < N; i++) {
        Button b1 = buttons[i];
        if (b1.operation != op_append && b1.operation != op_replace)
            continue;

        for (uint j = 0; j < N; j++) {
            Button b2 = buttons[j];

            for (uint k = 0; k < N; k++) {
                Button b3 = buttons[k];

                uint16_t number = press(uint16_t(0), b1);
                number = press(number, b2);
                number = press(number, b3);

                evaluateNumberAfter3(number);
            }
        }
    }
}

void part02() {}
