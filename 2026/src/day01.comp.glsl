#version 450
#extension GL_EXT_debug_printf : enable

layout(local_size_x = 256) in;

layout(set = 0, binding = 0) buffer Input { uint data[]; };
layout(set = 0, binding = 1) buffer Output { uint result; };
layout(push_constant) uniform PushConstants { uint n; };

const int maxGrouped = 3000;
shared ivec2 grouped[maxGrouped];

void group() {
    uint idx = gl_GlobalInvocationID.x;

    uint batches = (n / gl_WorkGroupSize.x) + 1;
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

        if (!processed) {
            uint count = 0;
            for (int i = 0; i < n; i++)
                if (data[i] == value) count++;

            grouped[j] = ivec2(value, count);
        }
    }
}

void part01() {
    group();
    barrier();

    if (gl_GlobalInvocationID.x == 1) {
        ivec2 top3[3] = {ivec2(0,0),ivec2(0,0), ivec2(0,0)};
        for (int i = 0; i < maxGrouped; i++) if (grouped[i].y > top3[0].y) top3[0] = grouped[i];
        for (int i = 0; i < maxGrouped; i++) if (grouped[i].x != top3[0].x && grouped[i].y > top3[1].y) top3[1] = grouped[i];
        for (int i = 0; i < maxGrouped; i++) if (grouped[i].x != top3[0].x && grouped[i].x != top3[1].x && grouped[i].y > top3[2].y) top3[2] = grouped[i];

        // debugPrintfEXT("day00-1.comp[%i]: Top3 %v3i %v3i", gl_GlobalInvocationID.x, top3[0], top3[1], top3[2]);
        result = top3[0].x * top3[1].x * top3[2].x;
    }
}

void part02() {
    group();
    barrier();

    if (gl_GlobalInvocationID.x == 1) {
        ivec2 top3[3] = { ivec2(0, n), ivec2(0, n), ivec2(0, n) };
        for (int i = 0; i < maxGrouped; i++) if (grouped[i].y > 0 && grouped[i].y < top3[0].y) top3[0] = grouped[i];
        for (int i = 0; i < maxGrouped; i++) if (grouped[i].y > 0 && grouped[i].x != top3[0].x && grouped[i].y < top3[1].y) top3[1] = grouped[i];
        for (int i = 0; i < maxGrouped; i++) if (grouped[i].y > 0 && grouped[i].x != top3[0].x && grouped[i].x != top3[1].x && grouped[i].y < top3[2].y) top3[2] = grouped[i];

        // debugPrintfEXT("day00-1.comp[%i]: Top3 %v3i %v3i", gl_GlobalInvocationID.x, top3[0], top3[1], top3[2]);
        result = top3[0].x * top3[1].x * top3[2].x;
    }
}
