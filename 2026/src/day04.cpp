#include "aoc_private.h"
#include "fixture.h"
#include "util.h"

constexpr std::string_view day = "day04";

TEST_CASE_PERSISTENT_FIXTURE(aoc::Fixture, day.data()) {
    auto input = aoc::util::readInput(day);

    SECTION("part 1") {
        constexpr auto barcodeSize = 10u;
        auto barcodes = std::vector<glm::uint16>(input.size() * barcodeSize, 0);
        for (const auto& [i, line] : std::ranges::enumerate_view(input)) {
            assert(line.length() <= 10);
            for (const auto& [j, c] : std::ranges::enumerate_view(line))
                if (c != '?')
                    barcodes.at(i * barcodeSize + j) = static_cast<glm::uint16>(c);
        }

        const glm::uint32 N = input.size();
        const auto inputSize = barcodes.size() * sizeof(glm::uint16);
        glm::uint32 output;
        constexpr auto outputSize = sizeof(glm::uint32);

        vulkan.launchShader(barcodes.data(), inputSize, N, &output, outputSize, day, "part01", glm::uvec3((N + 255) / 256, 1, 1));
        REQUIRE(output == 7754u);
    }

    SECTION("part 2") {
        auto barcodes = std::vector<glm::uint16>();
        for (const auto& [i, line] : std::ranges::enumerate_view(input)) {
            for (const auto& [j, c] : std::ranges::enumerate_view(line))
                barcodes.push_back(c != '?' ? static_cast<glm::uint16>(c) : 0);
        }

        const glm::uint32 N = barcodes.size();
        const auto inputSize = barcodes.size() * sizeof(glm::uint16);
        glm::uint32 output;
        constexpr auto outputSize = sizeof(glm::uint32);

        vulkan.launchShader(barcodes.data(), inputSize, N, &output, outputSize, day, "part02", glm::uvec3((N + 255) / 256, 1, 1));
        REQUIRE(output == 1526u); // to high
    }
}
