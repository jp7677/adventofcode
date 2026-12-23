#include "aoc_private.h"
#include "fixture.h"
#include "util.h"

constexpr std::string_view day = "day05";

TEST_CASE_PERSISTENT_FIXTURE(aoc::Fixture, day.data()) {
    // move enum/struct to outer scope for debugger support

    enum Operation : glm::uint8 { APPEND = 0, MULTIPLY = 1, DIVIDE = 2, REPLACE = 3, TO_OCTAL = 4, REMOVE = 5 };

    struct Button {
        Operation operation;
        glm::uint32 value1;
        glm::uint32 value2;
    };

    auto input = aoc::util::readInput(day).front() //
        | std::views::split(' ')
        | std::ranges::to<std::vector<std::string>>()
        | std::views::transform([](const auto& pattern) {
              if (pattern.size() == 3)
                  return Button{.operation = APPEND, .value1 = static_cast<uint32_t>(pattern[1]) - 48, .value2 = 0};
              if (pattern[1] == '*')
                  return Button{.operation = MULTIPLY, .value1 = static_cast<uint32_t>(pattern[2]) - 48, .value2 = 0};
              if (pattern[1] == '/')
                  return Button{.operation = DIVIDE, .value1 = static_cast<uint32_t>(pattern[2]) - 48, .value2 = 0};
              if (pattern[2] == '-')
                  return Button{.operation = REPLACE,
                      .value1 = static_cast<uint32_t>(pattern[1]) - 48,
                      .value2 = static_cast<uint32_t>(pattern[4]) - 48};
              if (pattern[1] == 'o')
                  return Button{.operation = TO_OCTAL, .value1 = 0, .value2 = 0};
              if (pattern[1] == 'b')
                  return Button{.operation = REMOVE, .value1 = 0, .value2 = 0};

              throw std::invalid_argument(pattern);
          })
        | std::ranges::to<std::vector<Button>>();

    const glm::uint32 N = input.size(); // number of input elements
    const auto inputSize = N * sizeof(Button);
    constexpr auto outputSize = sizeof(glm::uint64);
    glm::uint64 output;

    SECTION("part01") {
        vulkan.launchShader(input.data(), inputSize, N, &output, outputSize, day, "part01", glm::uvec3(1, 1, 1));
        REQUIRE(output == 26904u);
    }

    SECTION("part02") {
        SKIP("Unfortunately takes more than 5 seconds on real GPU :(");
        vulkan.launchShader(input.data(), inputSize, N, &output, outputSize, day, "part02", glm::uvec3(1, 1, 1));
        REQUIRE(output == 43594368u);
    }
}
