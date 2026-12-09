#version 450
#extension GL_EXT_debug_printf : enable
#extension GL_EXT_shader_explicit_arithmetic_types : enable

layout(local_size_x = 256) in;

layout(set = 0, binding = 0) readonly buffer Input { uint16_t barcodes[][10]; };
layout(set = 0, binding = 1) writeonly buffer Output { uint total; };
layout(push_constant) uniform PushConstants { uint N; };

const uint barcodeSize = 10;
const uint16_t[6] barcodeChars = { uint16_t(114),uint16_t(111),uint16_t(121),uint16_t(103),uint16_t(98),uint16_t(118) };

bool findMatch(uint16_t[barcodeSize] line, uint lineLength, uint16_t[barcodeSize] instruction, uint instructionSize, uint16_t[barcodeSize] variation) {
    // replace placeholders
    uint pos = 0;
    for (uint i = 0; i < instructionSize; i++) {
        if (instruction[i] == 0) {
            instruction[i] = variation[pos];
            pos++;
        }
    }

    // detect match
    bool match = true;
    for (uint i = 0; i < lineLength; i++) {
        uint a = line[i];
        uint b = instruction[i % instructionSize];
        if (a != 0 && a != b) {
            match = false;
            break;
        }
    }

    if (match) {
        atomicAdd(total, instructionSize);
        return true;
    }
    return false;
}

uint lengthOf(uint16_t[barcodeSize] barcode) {
    for (uint i = barcodeSize - 1; i > 0; i--) {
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
        uint16_t[barcodeSize] instruction = { uint16_t(0),uint16_t(0),uint16_t(0),uint16_t(0),uint16_t(0),uint16_t(0),uint16_t(0),uint16_t(0),uint16_t(0),uint16_t(0) };
        for (uint i = 0; i < instructionSize; i++)
            instruction[i] = line[i];

        // count placeholders
        uint placeHolderCount = 0;
        for (uint i = 0; i < instructionSize; i++)
            if (instruction[i] == 0) placeHolderCount++;

        uint16_t[barcodeSize] variations = { uint16_t(0),uint16_t(0),uint16_t(0),uint16_t(0),uint16_t(0),uint16_t(0),uint16_t(0),uint16_t(0),uint16_t(0),uint16_t(0) };

        if (placeHolderCount > 0) {
            for (uint i0 = 0; i0 < barcodeChars.length(); i0++) {
                variations[0] = barcodeChars[i0];

                if (placeHolderCount > 1) {
                    for (uint i1 = 0; i1 < barcodeChars.length(); i1++) {
                        variations[1] = barcodeChars[i1];

                        if (placeHolderCount > 2) {
                            for (uint i2 = 0; i2 < barcodeChars.length(); i2++) {
                                variations[2] = barcodeChars[i2];

                                if (placeHolderCount > 3) {
                                    for (uint i3 = 0; i3 < barcodeChars.length(); i3++) {
                                        variations[3] = barcodeChars[i3];
                                        if (findMatch(line , lineLength, instruction, instructionSize, variations))
                                            return;
                                    }
                                } else {
                                    if (findMatch(line , lineLength, instruction, instructionSize, variations))
                                        return;
                                }
                            }
                        } else {
                            if (findMatch(line , lineLength, instruction, instructionSize, variations))
                                return;
                        }
                    }
                } else {
                    if (findMatch(line , lineLength, instruction, instructionSize, variations))
                        return;
                }
            }
        } else {
            if (findMatch(line , lineLength, instruction, instructionSize, instruction))
                return;
        }
    }
}

void part02() {}
