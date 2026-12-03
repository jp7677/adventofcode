#version 450
#extension GL_EXT_debug_printf : enable

struct Light {
    ivec3 position;
    uint intensity;
};

// Workgroup size: 256 invocations per workgroup (= threads per block in CUDA)
layout(local_size_x = 256) in;

// Buffer bindings (like kernel arguments)
layout(set = 0, binding = 0) buffer Input1 { uint data[]; };
layout(set = 0, binding = 0) buffer Input2 { Light lights[]; };
layout(set = 0, binding = 1) buffer Output { uint result; };

// Push constant: small uniform data (like a kernel parameter)
layout(push_constant) uniform PushConstants { uint N; }; // number of elements

void part01() {
    uint idx = gl_GlobalInvocationID.x;
    if (idx < N) {
        data[idx] += 1;
    }

    barrier();

    if (idx == 0) {
        for (int i = 0; i < N; i++) {
            result += data[i];
        }
        //        debugPrintfEXT("day00-1.comp[%i]: result is %i", idx, result);
    }
}

void part02() {
    uint idx = gl_GlobalInvocationID.x;

    if (idx < N) {
        //        debugPrintfEXT("day00-2.comp[%i]: input is (%v3i), %i ", idx, data[idx].position, data[idx].intensity);
        uint i = lights[idx].intensity;
        lights[idx].position = lights[idx].position.zxy;
        lights[idx].position *= ivec3(i, i, i);
    }

    barrier();

    if (idx == 0) {
        for (int i = 0; i < N; i++) {
            result += lights[i].position.x;
        }
        //        debugPrintfEXT("day00-2.comp[%i]: result is %i", idx, result);
    }
}
