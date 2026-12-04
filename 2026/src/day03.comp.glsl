#version 450
#extension GL_EXT_debug_printf : enable

layout(local_size_x = 256) in;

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
    for (uint i = 0; i < N; i++)
        if (coords[i] == coord)
            return true;

    return false;
}

bool hasCoords(in uvec2 coord1, in uvec2 coord2) {
    bool hasCoord1 = false;
    bool hasCoord2 = false;
    for (uint i = 0; i < N; i++) {
        if (coords[i] == coord1) hasCoord1 = true;
        if (coords[i] == coord2) hasCoord2 = true;
    }

    return hasCoord1 && hasCoord2;
}

void part01() {
    uint idx = gl_GlobalInvocationID.x;
    if (idx > N) return;

    uvec2 max = max();
    for (int y = 0; y <= max.y; y++) {
        if (!hasCoord(uvec2(idx, y))) continue;

        uvec2 c0 = uvec2(idx, y);
        for (uint y1 = y + 1; y1 <= max.y; y1++) {
            if (!hasCoord(uvec2(idx, y1))) continue;

            uvec2 c1 = uvec2(idx, y1);
            uint length = c1.y - c0.y;
            uvec2 c2 = { c1.x + length, c1.y };
            uvec2 c3 = { c0.x + length, c0.y };

            if (hasCoords(c2, c3)) atomicAdd(count, 1);
        }
    }
}

void part02() {
    uint idx = gl_GlobalInvocationID.x;
    if (idx > N) return;

    uvec2 max = max();
    for (int y = 0; y <= max.y; y++) {
        if (!hasCoord(uvec2(idx, y))) continue;

        uvec2 c0 = uvec2(idx, y);
        for (uint x1 = 0; x1 <= c0.x; x1++) {
            for (uint y1 = y + 1; y1 <= max.y; y1++) {
                if (!hasCoord(uvec2(x1, y1))) continue;

                uvec2 c1 = uvec2(x1, y1);
                int xl = int(c1.x) - int(c0.x);
                int yl = int(c1.y) - int(c0.y);
                uvec2 c2 = { c1.x + yl, c1.y - xl };
                uvec2 c3 = { c0.x + yl, c0.y - xl };

                if (hasCoords(c2, c3)) atomicAdd(count, 1);
            }
        }
    }
}
