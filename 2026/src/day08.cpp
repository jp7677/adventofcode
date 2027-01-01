#include "aoc_private.h"
#include "fixture.h"
#include "util.h"

constexpr std::string_view day = "day08";

TEST_CASE_PERSISTENT_FIXTURE(aoc::Fixture, day.data()) {
    auto lines = aoc::util::readInput(day) //
        | std::views::transform([](const auto& line) {
              auto p = line | std::views::split(' ') | std::ranges::to<std::vector<std::string>>();
              return p[p.size() - 1];
          })
        | std::ranges::to<std::vector<std::string>>();

    std::string x = lines[0];
    auto seed = x //
        | std::views::transform([](const auto c) { return static_cast<glm::uint32>(c); })
        | std::ranges::to<std::vector<glm::uint32>>();
    glm::uint32 start = std::stol(lines[1]);
    glm::uint32 length = std::stol(lines[2]);

    auto input = std::vector(seed);
    input.push_back(start);
    input.push_back(length);

    const glm::uint32 N = input.size();
    const auto inputSize = N * sizeof(glm::uint32);
    constexpr glm::uint32 O = 16; // max password size
    glm::uint32 output[O];
    constexpr auto outputSize = O * sizeof(glm::uint32);

    SECTION("part01") {
        vulkan.launchShader(input.data(), inputSize, N, &output, outputSize, day, "part01", glm::uvec3(1, 1, 1));
        auto password = output //
            | std::views::take(O)
            | std::views::take_while([](const auto c) { return c > 0; })
            | std::ranges::to<std::string>();
        REQUIRE(password == "jgbgqwfjgqnkfwbg");
    }
}
