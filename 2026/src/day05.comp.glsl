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
    uint value1;
    uint value2;
};

layout(local_size_x = 1) in;

layout(set = 0, binding = 0) buffer Input { Button buttons[]; };
layout(set = 0, binding = 1) buffer Output { uint64_t result; };
layout(push_constant) uniform PushConstants { uint N; };

const uint maxDisplayNumber = 9999;
bool[maxDisplayNumber + 1] numbers;
uint[16000] path;
uint[16000] stack;

uint press(uint number, Button button) {
    if (button.operation == op_append)
        return (number * 10) + button.value1;
    if (button.operation == op_multiply)
        return number * button.value1;
    if (button.operation == op_devide)
        return number / button.value1;
    if (button.operation == op_replace) {
        if (number == 0 && button.value1 == 0)
            return button.value2;

        uint rpl = 0;
        uint pow10 = 1;
        uint div = number;
        uint mod;
        while (div != 0) {
            mod = div % 10;
            div = div / 10;
            if (mod == button.value1) mod = button.value2;
            rpl += pow10 * mod;
            pow10 = pow10 * 10;
        }
        return rpl;
    }
    if (button.operation == op_to_octal) {
        uint oct = 0;
        uint pow10 = 1;
        uint div = number;
        uint mod;
        while (div != 0) {
            mod = div % 8;
            div = div / 8;
            oct += pow10 * mod;
            pow10 = pow10 * 10;
        }
        return oct;
    }
    if (button.operation == op_remove)
        return number / 10;

    debugPrintfEXT("day05.comp[%i]: Not implemented button %i %i %i", gl_GlobalInvocationID.x, button.operation, button.value1, button.value2);
    return 0;
}

void evaluateNumberAfter3(uint number) {
    if (!numbers[number]) {
        numbers[number] = true;
        atomicAdd(result, number);
    }
}

void part01() {
    uint idx = gl_GlobalInvocationID.x;
    if (idx != 0) return;

    for (uint i = 0; i < numbers.length(); i++)
        numbers[i] = false;

    for (uint i = 0; i < N; i++) {
        Button b1 = buttons[i];
        if (b1.operation != op_append && b1.operation != op_replace)
            continue;

        for (uint j = 0; j < N; j++) {
            Button b2 = buttons[j];

            for (uint k = 0; k < N; k++) {
                Button b3 = buttons[k];

                uint number = press(0, b1);
                number = press(number, b2);
                number = press(number, b3);

                evaluateNumberAfter3(number);
            }
        }
    }
}

bool hasNumber(uint number) {
    return numbers[number];
}

void addNumber(uint number) {
    numbers[number] = true;
    atomicAdd(result, number);
}

bool repeats(uint number, uint depth) {
    for (uint z = 0; z < depth; z++)
        if (path[z] == number)
            return true;

    return false;
}

void part02() {
    uint idx = gl_GlobalInvocationID.x;
    if (idx != 0) return;

    for (uint i = 0; i < numbers.length(); i++)
        numbers[i] = false;

    uint d = 0;
    for (uint i = 0; i < N; i++) {
        path[0] = press(0, buttons[i]);
        if (hasNumber(path[0]))
            continue;

        d = 1;
        stack[d] = 0;
        while (d > 0) {
            uint number = press(path[d - 1], buttons[stack[d]]);
            bool valid = number <= maxDisplayNumber;
            bool repeats = repeats(number, d);
            bool seen = hasNumber(number);

            if (stack[d] < N && valid && !repeats && !seen) {
                path[d] = number;
                stack[++d] = 0;
            } else
                stack[d]++;

            if (stack[d] == N)
                addNumber(path[--d]);
        }

        if (!hasNumber(path[0]))
            addNumber(path[0]);
    }
}
