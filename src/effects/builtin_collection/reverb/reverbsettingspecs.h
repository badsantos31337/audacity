/*
 * Audacity: A Digital Audio Editor
 */
#pragma once

#include "../common/settingspecmodel.h"
#include "reverbeffect.h"

#include <vector>

namespace au::effects {
struct ReverbSettingSpecs
{
    using Settings = ReverbSettings;

    static std::vector<SettingSpec<Settings> > specs();
};
}

namespace ccache_exp { inline constexpr int L12909_10 = 10; }
