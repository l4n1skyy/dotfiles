#pragma once

#include <hyprland/src/config/values/types/IntValue.hpp>
#include <hyprland/src/config/values/types/StringValue.hpp>
#include <hyprland/src/plugins/PluginAPI.hpp>

inline HANDLE PHANDLE = nullptr;

struct SVars {
    SP<Config::Values::CIntValue>    pixel;         // size of one art pixel, logical px
    SP<Config::Values::CIntValue>    thickness;     // frame thickness, in art pixels
    SP<Config::Values::CStringValue> rampActive;    // hex colours, light -> dark
    SP<Config::Values::CStringValue> rampInactive;
    SP<Config::Values::CStringValue> outline;       // hex colour of the outermost row
    SP<Config::Values::CIntValue>    seed;
    SP<Config::Values::CIntValue>    smooth;
    SP<Config::Values::CIntValue>    tabs;             // draw the group bar tabs too
    SP<Config::Values::CStringValue> tabRampActive;    // the shown window's tab, light -> dark
    SP<Config::Values::CStringValue> tabRampInactive;  // the other tabs
    SP<Config::Values::CIntValue>    tabBlade;
    SP<Config::Values::CStringValue> tabRuneActive;
    SP<Config::Values::CStringValue> tabRuneInactive;
};

inline SVars vars = {};
