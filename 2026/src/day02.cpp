#include "aoc_private.h"
#include "fixture.h"
#include "util.h"

TEST_CASE_PERSISTENT_FIXTURE(aoc::Fixture, "Day02") {
    auto input = aoc::util::readInput("day02")[0];
    auto program = std::vector(input.begin(), input.end()) //
        | std::views::transform([](const auto c) { return static_cast<glm::uint32>(c); })
        | std::ranges::to<std::vector<glm::uint32>>();

    const glm::uint32 N = program.size();
    const auto inputSize = N * sizeof(glm::uint32);
    glm::uint32 output;
    constexpr auto outputSize = sizeof(glm::uint32);

    SECTION("Part 1") {
        vulkan.launchShader(program.data(), inputSize, &output, outputSize, "day02.comp.part01", "part01", N);
        REQUIRE(output == 3963u);
    }

    SECTION("Part 2") {
        vulkan.launchShader(program.data(), inputSize, &output, outputSize, "day02.comp.part02", "part02", N);
        REQUIRE(output == 6427u);
    }
}
