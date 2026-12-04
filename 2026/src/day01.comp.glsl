#version 450
#extension GL_EXT_debug_printf : enable
#extension GL_EXT_shader_explicit_arithmetic_types: enable

layout(local_size_x = 256) in;

layout(set = 0, binding = 0) buffer Input { uint data[]; };
layout(set = 0, binding = 1) buffer Output { uint result; };
layout(push_constant) uniform PushConstants { uint N; };

const int groupedSize = 3000;
shared uvec2 grouped[groupedSize];

void initialize() {
    if (gl_GlobalInvocationID.x != 0)
        return;

    for (int i = 0; i < groupedSize; i++)
        grouped[i] = uvec2(0, 0);
}

void group() {
    uint idx = gl_GlobalInvocationID.x;

    // Only first workgroup because we use shared array and that is scoped to a single workgroup
    if (idx >= gl_WorkGroupSize.x)
        return;

    uint batches = (N / gl_WorkGroupSize.x) + 1;
    uint start = idx * batches;
    uint end = (idx + 1) * batches;

    for (uint j = start; j < end; j++) {
        uint value = data[j];

        bool processed = false;
        for (int i = 0; i < j; i++) {
            if (data[i] == value) {
                processed = true;
                break;
            }
        }

        if (processed)
            continue;

        uint count = 0;
        for (int i = 0; i < N; i++)
            if (data[i] == value) count++;

        grouped[j] = uvec2(value, count);
    }
}

void part01() {
    initialize();
    group();
    barrier();

    if (gl_GlobalInvocationID.x != 0)
        return;

    uvec2 most3[3] = { uvec2(0,0), uvec2(0,0), uvec2(0,0)};
    for (int i = 0; i < groupedSize; i++) if (grouped[i].y > most3[0].y) most3[0] = grouped[i];
    for (int i = 0; i < groupedSize; i++) if (grouped[i].x != most3[0].x && grouped[i].y > most3[1].y) most3[1] = grouped[i];
    for (int i = 0; i < groupedSize; i++) if (grouped[i].x != most3[0].x && grouped[i].x != most3[1].x && grouped[i].y > most3[2].y) most3[2] = grouped[i];

//    debugPrintfEXT("day01.comp[%i]: Most3 %v2i %v2i %v2i", gl_GlobalInvocationID.x, most3[0], most3[1], most3[2]);
    result = most3[0].x * most3[1].x * most3[2].x;
}

void part02() {
    initialize();
    group();
    barrier();

    if (gl_GlobalInvocationID.x != 0)
        return;

    uvec2 least3[3] = { uvec2(0, N), uvec2(0, N), uvec2(0, N) };
    for (int i = 0; i < groupedSize; i++) if (grouped[i].y > 0 && grouped[i].y < least3[0].y) least3[0] = grouped[i];
    for (int i = 0; i < groupedSize; i++) if (grouped[i].y > 0 && grouped[i].x != least3[0].x && grouped[i].y < least3[1].y) least3[1] = grouped[i];
    for (int i = 0; i < groupedSize; i++) if (grouped[i].y > 0 && grouped[i].x != least3[0].x && grouped[i].x != least3[1].x && grouped[i].y < least3[2].y) least3[2] = grouped[i];

//    debugPrintfEXT("day01.comp[%i]: Least3 %v2i %v2i %v2i", gl_GlobalInvocationID.x, least3[0], least3[1], least3[2]);
    result = least3[0].x * least3[1].x * least3[2].x;
}
