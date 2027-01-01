#include "forge/core/Forge.h"

#include <gtest/gtest.h>

#include <string_view>

TEST(ForgeCoreTests, VersionMatchesProjectVersion)
{
    EXPECT_EQ(forge::version(), std::string_view{"0.1.0"});
}
