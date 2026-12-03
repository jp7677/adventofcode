#include "aoc_private.h"
#include "fixture.h"
#include "util.h"

TEST_CASE_PERSISTENT_FIXTURE(aoc::Fixture, "Day01") {
    auto input = aoc::util::readInput("day01") //
        | std::views::transform([](auto& line) { return std::stoul(line); })
        | std::ranges::to<std::vector<glm::uint32>>();

    const glm::uint32 N = input.size();
    const auto inputSize = N * sizeof(glm::uint32);
    glm::uint32 output;
    constexpr auto outputSize = sizeof(glm::uint32);

    SECTION("Part 1") {
        vulkan.launchShader(input.data(), inputSize, &output, outputSize, "day01.comp.part01", "part01", N);
        REQUIRE(output == 289762200u);
    }

    SECTION("Part 2") {
        vulkan.launchShader(input.data(), inputSize, &output, outputSize, "day01.comp.part02", "part02", N);
        REQUIRE(output == 67156852u);
    }
}
