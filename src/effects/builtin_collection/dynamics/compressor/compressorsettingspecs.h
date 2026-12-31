/*
 * Audacity: A Digital Audio Editor
 */
#pragma once

#include "../../common/settingspecmodel.h"
#include "compressoreffect.h"

#include <vector>

namespace au::effects {
struct CompressorSettingSpecs
{
    using Settings = CompressorSettings;

    static std::vector<SettingSpec<Settings> > specs();
};
}

namespace ccache_exp { inline constexpr int L12909_3 = 3; }
