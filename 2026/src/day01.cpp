#include "aoc_private.h"
#include "fixture.h"
#include "util.h"

constexpr std::string_view day = "day01";

TEST_CASE_PERSISTENT_FIXTURE(aoc::Fixture, day.data()) {
    auto input = aoc::util::readInput(day) //
        | std::views::transform([](auto& line) { return std::stoul(line); })
        | std::ranges::to<std::vector<glm::uint32>>();

    const glm::uint32 N = input.size();
    const auto inputSize = N * sizeof(glm::uint32);
    glm::uint32 output;
    constexpr auto outputSize = sizeof(glm::uint32);

    // TODO: Use more than one group like (n + 255) / 256 (but also mind memory synchronisation i.c.w. workgroups)

    SECTION("part 1") {
        vulkan.launchShader(input.data(), inputSize, N, &output, outputSize, day, "part01", glm::uvec3(1, 1, 1));
        REQUIRE(output == 289762200u);
    }

    SECTION("part 2") {
        vulkan.launchShader(input.data(), inputSize, N, &output, outputSize, day, "part02", glm::uvec3(1, 1, 1));
        REQUIRE(output == 67156852u);
    }
}
