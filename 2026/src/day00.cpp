#include "aoc_private.h"
#include "fixture.h"
#include "util.h"

TEST_CASE_PERSISTENT_FIXTURE(aoc::Fixture, "Day00") {
    SECTION("Part 1") {
        auto input = aoc::util::readInput("day00") //
            | std::views::transform([](auto& line) { return std::stoul(line); })
            | std::ranges::to<std::vector<uint32_t>>();

        const glm::uint32 N = input.size(); // number of input elements
        const auto inputSize = N * sizeof(glm::uint32);
        constexpr auto outputSize = sizeof(glm::uint32);

        glm::uint32 output;
        vulkan.launchShader(input.data(), inputSize, &output, outputSize, "day00.comp.part01", "part01", N);
        REQUIRE(output == 15u);
    }

    SECTION("Part 2") {
        struct Light {
            glm::ivec3 position;
            glm::uint32 intensity;
        };

        auto input = aoc::util::readInput("day00") //
            | std::views::transform([](auto& line) {
                  auto e = line | std::views::split(',') | std::ranges::to<std::vector<std::string>>();
                  auto coord = glm::ivec3(std::stoul(e[0]), std::stoul(e[1]), std::stoul(e[2]));
                  auto intensity = static_cast<glm::uint32>(std::stoul(e[3]));
                  return Light{.position = coord, .intensity = intensity};
              })
            | std::ranges::to<std::vector<Light>>();

        const glm::uint32 N = input.size(); // number of input elements
        const auto inputSize = N * sizeof(Light);
        constexpr auto outputSize = sizeof(glm::uint32);

        glm::uint32 output;
        vulkan.launchShader(input.data(), inputSize, &output, outputSize, "day00.comp.part02", "part02", N);
        REQUIRE(output == 158u);
    }
}
