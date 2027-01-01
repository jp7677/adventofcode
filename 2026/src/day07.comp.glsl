#version 450
#extension GL_EXT_debug_printf : enable
#extension GL_EXT_shader_explicit_arithmetic_types : enable

const uint8_t op_at = uint8_t(0);
const uint8_t op_from = uint8_t(1);
const uint8_t op_between = uint8_t(2);

struct Instruction {
    uint8_t op;
    uint id;
    ivec2 coord_or_offset;
    uint from_or_between1;
    uint between2;
};

layout(local_size_x = 1) in;

layout(set = 0, binding = 0) buffer Input { Instruction instructions[]; };
layout(set = 0, binding = 1) buffer Output { ivec2 result; };
layout(push_constant) uniform PushConstants { uint N; };

struct Location {
    uint id;
    ivec2 coord;
};

uint locationsCount = 0;
Location[1000] locations;

const uint SHOVEL = 646437036;
const ivec2 unknown = ivec2(-999999, -999999);

Instruction getInstruction(uint id) {
    for (uint i = 0; i < N; i++) {
        Instruction ins = instructions[i];
        if (ins.id == id)
            return instructions[i];
    }

    debugPrintfEXT("day07.comp[%i]: invalid id %i", gl_GlobalInvocationID.x, id);
    return Instruction(uint8_t(0),0,unknown,0,0);
}

void addCoord(uint id, ivec2 coord) {
    locations[locationsCount++] = Location(id, coord);
}

ivec2 getCoord(uint id) {
    for (uint i = 0; i < locationsCount; i++) {
        Location loc = locations[i];
        if (loc.id == id)
            return loc.coord;
    }

    return unknown;
}

void part01() {
    uint idx = gl_GlobalInvocationID.x;
    if (idx != 0) return;

    uint[1000] path;
    uint d = 1;
    path[d] = SHOVEL;
    while (d > 0) {
        Instruction ins = getInstruction(path[d]);

        if (ins.op == op_at) {
            addCoord(ins.id, ins.coord_or_offset);
            d--;
        } else if (ins.op == op_from) {
            ivec2 from = getCoord(ins.from_or_between1);
            if (from == unknown) {
                path[++d] = ins.from_or_between1;
            } else {
                addCoord(ins.id, ins.coord_or_offset + from);
                d--;
            }
        } else if (ins.op == op_between) {
            ivec2 between1 = getCoord(ins.from_or_between1);
            ivec2 between2 = getCoord(ins.between2);
            if (between1 == unknown) {
                path[++d] = ins.from_or_between1;
            } else if (between2 == unknown) {
                path[++d] = ins.between2;
            } else {
                addCoord(ins.id, between1 + ((between2 - between1) / 2));
                d--;
            }
        } else
            debugPrintfEXT("day07.comp[%i]: invalid op", ins.op);
    }

    result = getCoord(SHOVEL);
}

void part02() {}