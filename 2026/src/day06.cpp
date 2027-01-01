#include "aoc_private.h"
#include "fixture.h"
#include "util.h"

constexpr std::string_view day = "day06";

TEST_CASE_PERSISTENT_FIXTURE(aoc::Fixture, day.data()) {
    // move enum/struct to outer scope for debugger support

    struct Description {
        glm::uint16 id;
        glm::uint32 _pad; // alignment thingies
        glm::u16vec4 connected;
    };

    auto input = aoc::util::readInput(day) //
        | std::views::transform([](const auto& pattern) {
              auto p = pattern //
                  | std::views::split('-')
                  | std::ranges::to<std::vector<std::string>>();
              const glm::uint16 id = std::stoul(p[0]);
              auto c = p[1] //
                  | std::views::split(',')
                  | std::ranges::to<std::vector<std::string>>()
                  | std::views::transform([](auto& n) { return std::stoul(n); })
                  | std::ranges::to<std::vector<glm::uint16>>();
              auto connected = glm::u16vec4(c.size() > 0 ? c[0] : 0, c.size() > 1 ? c[1] : 0, c.size() > 2 ? c[2] : 0, c.size() > 3 ? c[3] : 0);
              return Description{.id = id, ._pad = 0, .connected = connected};
          })
        | std::ranges::to<std::vector<Description>>();

    const glm::uint32 N = input.size(); // number of input elements
    const auto inputSize = N * sizeof(Description);

    SECTION("part01") {
        constexpr auto outputSize = sizeof(glm::uint16);
        glm::uint16 output;
        vulkan.launchShader(input.data(), inputSize, N, &output, outputSize, day, "part01", glm::uvec3(1, 1, 1));
        REQUIRE(output == 987u);
    }

    SECTION("part02") {
        constexpr auto outputSize = sizeof(glm::ivec2);
        glm::ivec2 output;
        vulkan.launchShader(input.data(), inputSize, N, &output, outputSize, day, "part02", glm::uvec3(1, 1, 1));
        std::stringstream ss;
        ss << std::to_string(output.x) << "," << std::to_string(output.y);
        REQUIRE(ss.str() == "31,53");
    }
}
