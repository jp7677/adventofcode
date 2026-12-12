#include "aoc_private.h"
#include "fixture.h"
#include "util.h"

constexpr std::string_view day = "day02";

TEST_CASE_PERSISTENT_FIXTURE(aoc::Fixture, day.data()) {
    auto input = aoc::util::readInput(day).front();
    auto program = std::vector(input.begin(), input.end()) //
        | std::views::transform([](const auto c) { return static_cast<glm::uint32>(c); })
        | std::ranges::to<std::vector<glm::uint32>>();

    const glm::uint32 N = program.size();
    const auto inputSize = N * sizeof(glm::uint32);
    glm::uint32 output;
    constexpr auto outputSize = sizeof(glm::uint32);

    SECTION("part 1") {
        vulkan.launchShader(program.data(), inputSize, N, &output, outputSize, day, "part01", glm::uvec3(1, 1, 1));
        REQUIRE(output == 3963u);
    }

    SECTION("part 2") {
        vulkan.launchShader(program.data(), inputSize, N, &output, outputSize, day, "part02", glm::uvec3(1, 1, 1));
        REQUIRE(output == 6427u);
    }
}
