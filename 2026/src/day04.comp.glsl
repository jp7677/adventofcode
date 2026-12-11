#version 450
#extension GL_EXT_debug_printf : enable
#extension GL_EXT_shader_explicit_arithmetic_types : enable

layout(local_size_x = 256) in;

layout(set = 0, binding = 0) readonly buffer Input1 { uint16_t barcodes[][10]; };
layout(set = 0, binding = 0) readonly buffer Input2 { uint16_t barcode[]; };
layout(set = 0, binding = 1) writeonly buffer Output { uint total; };
layout(push_constant) uniform PushConstants { uint N; };

const uint barcodeSize1 = 10;
const uint barcodeSize2 = 40000;
const uint16_t[6] barcodeChars = { uint16_t(114),uint16_t(111),uint16_t(121),uint16_t(103),uint16_t(98),uint16_t(118) };


uint lengthOf(uint16_t[barcodeSize1] barcode) {
    for (uint i = barcodeSize1 - 1; i > 0; i--) {
        if (barcode[i] != 0)
            return i + 1;
    }
    return 0;
}

void part01() {
    uint idx = gl_GlobalInvocationID.x;
    if (idx >= N) return;

    uint16_t[] line = barcodes[idx];
    uint lineLength = lengthOf(line);
    if (lineLength == 0) {
        atomicAdd(total, 1);
        return;
    }

    // loop each instruction
    for (uint instructionSize = 1; instructionSize <= lineLength; instructionSize++) {
        // build instruction
        uint16_t[barcodeSize1] instruction;
        for (uint i = 0; i < instructionSize; i++)
            instruction[i] = line[i];

        bool valid = true;
        for (uint i = 0; i < lineLength; i++) {
            uint16_t a = line[i];
            if (a != 0 && instruction[i % instructionSize] == 0)
                instruction[i % instructionSize] = a;

            if (a != 0 && a != instruction[i % instructionSize]) {
                valid = false;
                break;
            }
        }

        if (valid) {
            atomicAdd(total, instructionSize);
            return;
        }
    }
}

void part02() {
    uint idx = gl_GlobalInvocationID.x;
    if (idx != 0) return;

    // loop each instruction
    for (uint instructionSize = 1; instructionSize <= N; instructionSize++) {
        // build instruction
        uint16_t[barcodeSize2] instruction;
        for (uint i = 0; i < instructionSize; i++)
        instruction[i] = barcode[i];

        bool valid = true;
        for (uint i = 0; i < N; i++) {
            uint16_t a = barcode[i];
            if (a != 0 && instruction[i % instructionSize] == 0)
            instruction[i % instructionSize] = a;

            if (a != 0 && a != instruction[i % instructionSize]) {
                valid = false;
                break;
            }
        }

        if (valid) {
            atomicAdd(total, instructionSize);
            return;
        }
    }
}
