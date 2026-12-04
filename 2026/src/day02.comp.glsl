#version 450
#extension GL_EXT_debug_printf : enable
#extension GL_EXT_shader_explicit_arithmetic_types: enable

layout(local_size_x = 256) in;

layout(set = 0, binding = 0) buffer Input { uint program[]; };
layout(set = 0, binding = 1) buffer Output { uint steps; };
layout(push_constant) uniform PushConstants { uint N; };

const int colors = 6;

void part01() {
    uint batchSize = (N / gl_WorkGroupSize.x) + 1;
    uint idxStart = gl_LocalInvocationID.x * batchSize;
    uint idxEnd = (gl_LocalInvocationID.x + 1) * batchSize;

    for (uint idx = idxStart; idx < idxEnd; idx++)
        switch (program[idx]) {
            case 114: program[idx] = 1; break;
            case 111: program[idx] = 2; break;
            case 121: program[idx] = 3; break;
            case 103: program[idx] = 4; break;
            case 98: program[idx] = 5; break;
            case 118: program[idx] = 6; break;
        }

    barrier();

    if (gl_GlobalInvocationID.x != 0)
        return;

    steps = program[0] - 1;
    if (steps == 0)
        steps += colors;

    for (uint i = 0; i < N - 1; i++) {
        uint current = program[i];
        uint next = program[i + 1];

        if (next > current)
            steps += next - current;
        else if (next < current)
            steps += (colors - current) + next;
        else
            steps += colors;
    }
}

void part02() {
    if (gl_GlobalInvocationID.x != 0)
        return;

    // works only when all colors are present in the input, thus not with the example input
    steps = (N * colors) - (colors - 1);
}
