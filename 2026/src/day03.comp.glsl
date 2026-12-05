#version 450
#extension GL_EXT_debug_printf : enable

layout(local_size_x = 16, local_size_y = 16) in;

layout(set = 0, binding = 0) buffer Input { uvec2 coords[]; };
layout(set = 0, binding = 1) buffer Output { uint count; };
layout(push_constant) uniform PushConstants { uint N; };

uvec2 max() {
    uvec2 max = { 0, 0 };
    for (uint i = 0; i < N; i++) {
        if (max.x < coords[i].x) max.x = coords[i].x;
        if (max.y < coords[i].y) max.y = coords[i].y;
    }

    return max;
}

bool hasCoord(in uvec2 coord) {
    // coords are sorted, thus we can do a binary search
    uint front = 0;
    uint back = N - 1;
    uint m = (front + back) / 2;

    while (front < back) {
        if (coords[m] == coord)
            return true;
        else if (coords[m].y < coord.y || (coords[m].y == coord.y && coords[m].x < coord.x))
            front = m + 1;
        else
            back = m - 1;

        m = (front + back) / 2;
    }

    return coords[m] == coord;
}

void part01() {
    uvec2 max = max();
    uvec2 c0 = gl_GlobalInvocationID.xy;
    if (!hasCoord(c0)) return;

    for (uint y1 = c0.y + 1; y1 <= max.y; y1++) {
        uvec2 c1 = uvec2(c0.x, y1);
        if (!hasCoord(c1)) continue;

        uint length = c1.y - c0.y;
        uvec2 c2 = { c1.x + length, c1.y };
        uvec2 c3 = { c0.x + length, c0.y };

        if (hasCoord(c2) && hasCoord(c3)) atomicAdd(count, 1);
    }
}

void part02() {
    uvec2 max = max();
    uvec2 c0 = gl_GlobalInvocationID.xy;
    if (!hasCoord(c0)) return;

    for (uint x1 = 0; x1 <= c0.x; x1++) {
        for (uint y1 = c0.y + 1; y1 <= max.y; y1++) {
            uvec2 c1 = uvec2(x1, y1);
            if (!hasCoord(c1)) continue;

            int xl = int(c1.x) - int(c0.x);
            int yl = int(c1.y) - int(c0.y);
            uvec2 c2 = { c1.x + yl, c1.y - xl };
            uvec2 c3 = { c0.x + yl, c0.y - xl };

            if (hasCoord(c2) && hasCoord(c3)) atomicAdd(count, 1);
        }
    }
}
