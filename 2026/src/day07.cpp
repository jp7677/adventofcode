#include "aoc_private.h"
#include "fixture.h"
#include "util.h"

constexpr std::string_view day = "day07";

static glm::uint32 pack_id(const std::string_view sv) {
    const auto vc = std::vector(sv.begin(), sv.end())
        | std::views::transform([](auto c) {
            return static_cast<uint16_t>(c) - 64;
        })
        | std::ranges::to<std::vector<std::uint16_t>>();

    auto packed = 0u;
    for (const auto s : vc) {
        packed = (packed << 5) + s;
    }

    return packed;
}

TEST_CASE_PERSISTENT_FIXTURE(aoc::Fixture, day.data()) {
    // move enum/struct to outer scope for debugger support

    enum Operation : glm::uint8 { AT = 0, FROM = 1, BETWEEN = 2 };

    struct Instruction {
        Operation op;
        glm::uint32 id;
        union {
            glm::ivec2 coord;
            glm::ivec2 offset;
            glm::ivec2 unused0;
        };
        union {
            glm::uint32 from;
            glm::uint32 between1;
            glm::uint32 unused1;
        };
        union {
            glm::uint32 between2;
            glm::uint32 unused2;
        };

    };

    auto input = aoc::util::readInput(day) //
        | std::views::transform([](auto& line) {
            auto p = line | std::views::split(' ') | std::ranges::to<std::vector<std::string>>();
            if (line.contains("at")) {
                auto c = p[3] | std::views::split(',') | std::ranges::to<std::vector<std::string>>();
                return Instruction {
                    .op = AT,
                    .id = pack_id(p[0]),
                    .coord = glm::ivec2(std::stoul(c[0]), std::stoul(c[1])),
                    .unused1 = 0,
                    .unused2 = 0
                };
            }
            if (line.contains("from")) {
                auto c = p[2] | std::views::split(',') | std::ranges::to<std::vector<std::string>>();
                return Instruction {
                    .op = FROM,
                    .id = pack_id(p[0]),
                    .offset = glm::ivec2(std::stoul(c[0]), std::stoul(c[1])),
                    .from = pack_id(p[4]),
                    .unused2 = 0
                };
            }
            if (line.contains("between")) {
                return Instruction {
                    .op = BETWEEN,
                    .id = pack_id(p[0]),
                    .unused0 = glm::ivec2(0, 0),
                    .between1 = pack_id(p[3]),
                    .between2 = pack_id(p[5])
                };
            }
            throw std::invalid_argument(line);
        })
        | std::ranges::to<std::vector<Instruction>>();

    const glm::uint32 N = input.size();
    const auto inputSize = N * sizeof(Instruction);
    glm::ivec2 output;
    constexpr auto outputSize = sizeof(glm::ivec2);

    SECTION("part01") {
        vulkan.launchShader(input.data(), inputSize, N, &output, outputSize, day, "part01", glm::uvec3(1, 1, 1));
        std::stringstream ss;
        ss << std::to_string(output.x) << "," << std::to_string(output.y);
        REQUIRE(ss.str() == "10976,14391");
    }

}
