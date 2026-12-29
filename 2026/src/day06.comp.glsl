#version 450
#extension GL_EXT_debug_printf : enable
#extension GL_EXT_shader_explicit_arithmetic_types : enable

struct Description {
    uint16_t id;
    u16vec4 connected;
};

layout(local_size_x = 1) in;

layout(set = 0, binding = 0) buffer Input { Description manual[]; };
layout(set = 0, binding = 1) buffer Output1 { uint16_t id; };
layout(set = 0, binding = 1) buffer Output2 { ivec2 coord; };
layout(push_constant) uniform PushConstants { uint N; };

Description all[2100];
uint16_t temp[2100];

Description empty() {
    return Description(uint16_t(0), u16vec4(uint16_t(0),uint16_t(0),uint16_t(0),uint16_t(0)));
}

Description add(uint16_t id1, uint16_t id2) {
    return Description(id1, u16vec4(id2,uint16_t(0),uint16_t(0),uint16_t(0)));
}

void connect(uint16_t id1, uint16_t id2) {
    if (id2 == 0) return;
    if (all[id1].connected.y == 0) all[id1].connected.y = id2;
    else if (all[id1].connected.z == 0) all[id1].connected.z = id2;
    else if (all[id1].connected.w == 0) all[id1].connected.w = id2;
}

void connectAll(uint16_t id1, u16vec4 connected) {
    connect(id1, connected.x);
    connect(id1, connected.y);
    connect(id1, connected.z);
    connect(id1, connected.w);
}

void addOrConnect(uint16_t id1, uint16_t id2) {
    if (id1 == 0) return;

    if (all[id1].id == 0)
       all[id1] = add(id1, id2);
    else
        connect(id1, id2);
}

void connectAll() {
    for (uint i = 0; i < N; i++) {
        Description d = manual[i];

        if (all[d.id].id == 0)
        all[d.id] = d;
        else
        connectAll(d.id, d.connected);

        addOrConnect(d.connected.x, d.id);
        addOrConnect(d.connected.y, d.id);
        addOrConnect(d.connected.z, d.id);
        addOrConnect(d.connected.w, d.id);
    }
}

void part01() {
    uint idx = gl_GlobalInvocationID.x;
    if (idx != 0) return;

    connectAll();

    // shave outer ids
    uint left = all.length();
    while (left != 1) {
        for (uint i = 0; i < temp.length(); i++) temp[i] = uint16_t(0);

        for (uint i = 0; i < all.length(); i++) {
            Description d = all[i];
            if (d.id != 0 && (d.connected.x == 0 || d.connected.y == 0 || d.connected.z == 0 || d.connected.w == 0))
                temp[d.id] = d.id;
        }

        for (uint i = 0; i < temp.length(); i++) {
            uint x = temp[i];
            if (x == 0) continue;

            all[x] = empty();
            for (uint j = 0; j < all.length(); j++) {
                if (all[j].id == 0) continue;
                if (all[j].connected.x == x) all[j].connected.x = uint16_t(0);
                if (all[j].connected.y == x) all[j].connected.y = uint16_t(0);
                if (all[j].connected.z == x) all[j].connected.z = uint16_t(0);
                if (all[j].connected.w == x) all[j].connected.w = uint16_t(0);
            }
        }

        left = 0;
        for (uint i = 0; i < all.length(); i++)
            if (all[i].id != 0) left++;
    }

    // set single remaining id
    for (uint i = 0; i < all.length(); i++) {
        if (all[i].id != 0)  {
            id = all[i].id;
            return;
        }
    }
}

uint side() {
    uint idx = gl_GlobalInvocationID.x;
    uint count = 0;
    for (uint i = 0; i < all.length(); i++)
        if (all[i].id != 0) count++;

    uint length = uint(sqrt(float(count)));
    debugPrintfEXT("day06.comp[%i]: grid count %i side length", idx, count, length);
    return length;
}

void move(inout ivec2[4] lights, ivec2 offset) {
    for (uint i = 0; i < lights.length(); i++)
        lights[i] = lights[i] + offset;
}

void move(inout ivec2[3] positions, inout ivec2[4] lights, ivec2 offset) {
    for (uint i = 0; i < positions.length(); i++)
        positions[i] = positions[i] - offset;
    for (uint i = 0; i < lights.length(); i++)
        lights[i] = lights[i] - offset;
}

void flip(inout ivec2[4] lights) {
    for (uint i = 0; i < lights.length(); i++)
        lights[i] = ivec2(lights[i].x * -1, lights[i].y);
}

void rotate(inout ivec2[4] lights) {
    for (uint i = 0; i < lights.length(); i++)
        lights[i] = ivec2(lights[i].y, lights[i].x * -1);
}

bool equals(ivec2[3] positions, ivec2[4] lights) {
    for (uint i = 0; i < positions.length(); i++)
        if (positions[i] != lights[i])
            return false;

    return true;
}

bool rotateAll(ivec2[3] positions, inout ivec2[4] lights, out ivec2 coord) {
    for (uint i = 0; i < 4; i++) {
        rotate(lights);
        if (equals(positions, lights)) {
            coord = lights[3];
            return true;
        }
    }

    return false;
}

void part02() {
    uint idx = gl_GlobalInvocationID.x;
    if (idx != 0) return;

    ivec2[3] positions = { ivec2(47,30), ivec2(29,59), ivec2(56,35) };
    ivec2[4] lights;

    connectAll();

    // find starting point
    uint start = 0;
    for (uint i = 0; i < all.length(); i++) {
        Description d = all[i];
        if (d.id != 0 && d.connected.z == 0 && d.connected.w == 0) {
            start = d.id;
            all[i] = empty();
            break;
        }
    }

    // build grid
    uint[43][43] grid; // size + 2, thus 5 for the example or 43 for the real input
    grid[1][1] = start;
    for (uint y = 1; y < grid.length() - 1; y++) {
        for (uint x = 1; x < grid[0].length() - 1; x++) {
            if (x == 1 && y == 1) continue;

            uint c1 = grid[x - 1][y];
            uint c2 = grid[x][y - 1];

            for (uint z = 0; z < all.length(); z++) {
                Description d = all[z];
                if (d.id != 0
                    && (d.connected.x == c1 || d.connected.y == c1 || d.connected.z == c1 || d.connected.w == c1)
                    && (d.connected.x == c2 || d.connected.y == c2 || d.connected.z == c2 || d.connected.w == c2)
                ) {
                    grid[x][y] = d.id;
                    all[z] = empty();
                    if (d.id == 1) lights[0] = ivec2(x,y);
                    if (d.id == 2) lights[1] = ivec2(x,y);
                    if (d.id == 3) lights[2] = ivec2(x,y);
                    if (d.id == 2026) lights[3] = ivec2(x,y);
                    break;
                }
            }

        }
    }

    move(lights, positions[0] - lights[0]);

    ivec2 offset = positions[0];
    move(positions, lights, offset);

    ivec2 c;
    if (!rotateAll(positions, lights, c)) {
        flip(lights);
        if (!rotateAll(positions, lights, c))
            debugPrintfEXT("day06.comp[%i]: coord not found!", idx);
    }

    coord = c + offset;
}
