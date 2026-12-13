#version 450
#extension GL_EXT_debug_printf : enable
#extension GL_EXT_shader_explicit_arithmetic_types : enable

struct Description {
    uint16_t id;
    u16vec4 connected;
};

layout(local_size_x = 1) in;

layout(set = 0, binding = 0) buffer Input { Description manual[]; };
layout(set = 0, binding = 1) buffer Output { uint16_t id; };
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

void part01() {
    uint idx = gl_GlobalInvocationID.x;
    if (idx != 0) return;

    // initialize
    for (uint i = 0; i < all.length(); i++) all[i] = empty();

    // complete connections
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

void part02() {}
