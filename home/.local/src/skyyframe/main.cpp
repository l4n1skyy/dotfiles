#define WLR_USE_UNSTABLE

#include <algorithm>
#include <hyprland/src/Compositor.hpp>
#include <hyprland/src/desktop/view/window/Window.hpp>
#include <hyprland/src/desktop/view/window/WindowPresentation.hpp>
#include <hyprland/src/desktop/state/WindowState.hpp>
#include <hyprland/src/config/ConfigManager.hpp>
#include <hyprland/src/render/Renderer.hpp>
#include <hyprland/src/event/EventBus.hpp>

#include "frame.hpp"
#include "globals.hpp"

// Do NOT change this function.
APICALL EXPORT std::string PLUGIN_API_VERSION() {
    return HYPRLAND_API_VERSION;
}

static void addFrame(PHLWINDOW window) {
    if (std::ranges::any_of(window->presentation().decorations(), [](const auto& d) { return d->getDisplayName() == "skyyframe"; }))
        return;
    HyprlandAPI::addWindowDecoration(PHANDLE, window, makeShared<CSkyyFrame>(window));
}

APICALL EXPORT PLUGIN_DESCRIPTION_INFO PLUGIN_INIT(HANDLE handle) {
    PHANDLE = handle;

    const std::string HASH        = __hyprland_api_get_hash();
    const std::string CLIENT_HASH = __hyprland_api_get_client_hash();
    if (HASH != CLIENT_HASH) {
        HyprlandAPI::addNotification(PHANDLE, "[skyyframe] built for another Hyprland: run skyyhyprplugins", CHyprColor{1.0, 0.2, 0.2, 1.0}, 5000);
        throw std::runtime_error("[skyyframe] version mismatch");
    }

    vars.pixel        = makeShared<Config::Values::CIntValue>("plugin:skyyframe:pixel", "Size of one art pixel in logical px", 2, Config::Values::SIntValueOptions{.min = 1, .max = 16});
    vars.thickness    = makeShared<Config::Values::CIntValue>("plugin:skyyframe:thickness", "Frame thickness in art pixels", 4, Config::Values::SIntValueOptions{.min = 1, .max = 16});
    vars.rampActive   = makeShared<Config::Values::CStringValue>("plugin:skyyframe:ramp_active", "Colours of the focused window's frame, light to dark", "ef9f6c 8d4038 6c273c 37152d 260e1c");
    vars.rampInactive = makeShared<Config::Values::CStringValue>("plugin:skyyframe:ramp_inactive", "Colours of other windows' frames, light to dark", "abb0b6 6f6e7e 34373e 261f27 18131a");
    vars.outline      = makeShared<Config::Values::CStringValue>("plugin:skyyframe:outline", "Colour of the outermost row", "0a0807");
    vars.seed         = makeShared<Config::Values::CIntValue>("plugin:skyyframe:seed", "Changes where the pixel streaks fall", 0, Config::Values::SIntValueOptions{.min = 0, .max = 100000});

    HyprlandAPI::addConfigValueV2(PHANDLE, vars.pixel);
    HyprlandAPI::addConfigValueV2(PHANDLE, vars.thickness);
    HyprlandAPI::addConfigValueV2(PHANDLE, vars.rampActive);
    HyprlandAPI::addConfigValueV2(PHANDLE, vars.rampInactive);
    HyprlandAPI::addConfigValueV2(PHANDLE, vars.outline);
    HyprlandAPI::addConfigValueV2(PHANDLE, vars.seed);

    vars.smooth = makeShared<Config::Values::CIntValue>("plugin:skyyframe:smooth", "Blend the ramp across the frame with soft shading, not pixel rows (1/0)", 0, Config::Values::SIntValueOptions{.min = 0, .max = 1});
    HyprlandAPI::addConfigValueV2(PHANDLE, vars.smooth);

    vars.tabs            = makeShared<Config::Values::CIntValue>("plugin:skyyframe:tabs", "Draw the group bar tabs as pixel art too (1/0)", 0, Config::Values::SIntValueOptions{.min = 0, .max = 1});
    vars.tabRampActive   = makeShared<Config::Values::CStringValue>("plugin:skyyframe:tab_ramp_active", "The shown window's tab, light to dark", "f2d898 e3c27e c9a45c 94763c 5c4c2e");
    vars.tabRampInactive = makeShared<Config::Values::CStringValue>("plugin:skyyframe:tab_ramp_inactive", "The other tabs, light to dark", "94763c 6b5530 4a3a26 2e241a 1c1610");
    HyprlandAPI::addConfigValueV2(PHANDLE, vars.tabs);
    HyprlandAPI::addConfigValueV2(PHANDLE, vars.tabRampActive);
    HyprlandAPI::addConfigValueV2(PHANDLE, vars.tabRampInactive);

    vars.tabBlade        = makeShared<Config::Values::CIntValue>("plugin:skyyframe:tab_blade", "Draw the tabs as engraved blades (1/0)", 0, Config::Values::SIntValueOptions{.min = 0, .max = 1});
    vars.tabRuneActive   = makeShared<Config::Values::CStringValue>("plugin:skyyframe:tab_rune_active", "Rune colour on the shown window's blade", "2a2314");
    vars.tabRuneInactive = makeShared<Config::Values::CStringValue>("plugin:skyyframe:tab_rune_inactive", "Rune colour on the other blades", "6b5c39");
    HyprlandAPI::addConfigValueV2(PHANDLE, vars.tabBlade);
    HyprlandAPI::addConfigValueV2(PHANDLE, vars.tabRuneActive);
    HyprlandAPI::addConfigValueV2(PHANDLE, vars.tabRuneInactive);

    HyprlandAPI::reloadConfig();

    static auto POPEN   = Event::bus()->m_events.window.open.listen([&](PHLWINDOW w) { addFrame(w); });
    static auto PACTIVE = Event::bus()->m_events.window.active.listen([&](PHLWINDOW, Desktop::eFocusReason) { damageAllFrames(); });

    for (auto& w : Desktop::windowState()->windows()) {
        if (w->isHidden() || !validMapped(w))
            continue;
        addFrame(w);
    }

    return {"skyyframe", "Pixel-art window frames", "l4n1skyy", "1.0"};
}

APICALL EXPORT void PLUGIN_EXIT() {
    g_pHyprRenderer->context().m_pass.removeAllOfType("CSkyyFramePass");
}
