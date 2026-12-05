#include "aoc_private.h"
#include "fixture.h"
#include "util.h"

constexpr std::string_view day = "day03";

TEST_CASE_PERSISTENT_FIXTURE(aoc::Fixture, day.data()) {
    auto input = aoc::util::readInput(day);

    std::vector<glm::uvec2> coords;
    for (auto [y, line] : std::ranges::enumerate_view(input))
        for (auto [x, c] : std::ranges::enumerate_view(line))
            if (c == '#')
                coords.emplace_back(x, y);

    const glm::uint32 N = coords.size();
    const auto inputSize = N * sizeof(glm::uvec2);
    glm::uint32 output;
    constexpr auto outputSize = sizeof(glm::uint32);

    SECTION("part 1") {
        vulkan.launchShader(coords.data(), inputSize, N, &output, outputSize, day, "part01", glm::uvec3(256, 256, 1));
        REQUIRE(output == 329u);
    }

    SECTION("part 2") {
        SKIP("Slow on Lavapipe ...");
        vulkan.launchShader(coords.data(), inputSize, N, &output, outputSize, day, "part02", glm::uvec3(256, 256, 1));
        REQUIRE(output == 1622u);
    }
}
