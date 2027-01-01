#version 450
#extension GL_EXT_debug_printf : enable
#extension GL_EXT_shader_explicit_arithmetic_types : enable


layout(local_size_x = 1) in;

layout(set = 0, binding = 0) buffer Input { uint situation[]; };
layout(set = 0, binding = 1) buffer Output { uint password[]; };
layout(push_constant) uniform PushConstants { uint N; };

const uint passwordLength = 16;

void part01() {
    uint idx = gl_GlobalInvocationID.x;
    if (idx != 0) return;

    uint start = situation[N - 2];
    uint end = N - 2;
    uint length = situation[N - 1];

    uint str[1400];
    for (uint i = 0; i < end; i++) str[i] = situation[i];

    uint step = 1;
    while (end < (start + length)) {
        for (uint i = 0; i < step; i++)
            str[++end - 1] = str[(2 * step - 2) - i];

        step++;
    }

    uint p = 0;
    for (uint i = start - 1; i < start + length - 1; i++)
        password[p++] = str[i];
    for (uint i = start + length; i < passwordLength - 1; i++)
        password[i] = 0;
}

void part02() {}