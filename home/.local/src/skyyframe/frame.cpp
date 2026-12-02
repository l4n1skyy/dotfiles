// skyyframe: pixel-art window frames. Each frame is drawn on the CPU into four
// strip textures (top, bottom, left, right) whenever the window's size or focus
// changes, then drawn as plain textures. The look: rows of "art pixels" (one
// art pixel = `pixel` logical px) going from a dark outline on the outside to
// lit colours next to the window, top/left lit and bottom/right in shadow, with
// short streaks one shade lighter or darker scattered along each row, so it
// reads like hand-placed pixel shading instead of smooth bands.
#include "frame.hpp"

#include <algorithm>
#include <cmath>
#include <set>
#include <sstream>
#include <cairo/cairo.h>

#include <hyprland/src/Compositor.hpp>
#include <hyprland/src/desktop/view/window/Window.hpp>
#include <hyprland/src/desktop/view/window/WindowPresentation.hpp>
#include <hyprland/src/desktop/state/FocusState.hpp>
#include <hyprland/src/render/Renderer.hpp>
#include <hyprland/src/render/OpenGL.hpp>
#include <hyprland/src/render/decorations/DecorationPositioner.hpp>
#include <hyprland/src/desktop/view/Group.hpp>
#include <hyprland/src/desktop/view/window/WindowGroupMembership.hpp>
#include <hyprland/src/config/ConfigValue.hpp>
#include <hyprutils/memory/Casts.hpp>
using namespace Hyprutils::Memory;
using namespace Render::GL;
#include "globals.hpp"
#include "smooth.hpp"

static std::set<CSkyyFrame*> g_frames;

void damageAllFrames() {
    for (auto* f : g_frames)
        f->damageEntire();
}

// --- colours -----------------------------------------------------------------

static std::vector<uint32_t> parseRamp(const std::string& s, const std::vector<uint32_t>& fallback) {
    std::vector<uint32_t> out;
    std::istringstream    in(s);
    std::string           tok;
    while (in >> tok) {
        if (!tok.empty() && tok[0] == '#')
            tok = tok.substr(1);
        if (tok.size() != 6 || tok.find_first_not_of("0123456789abcdefABCDEF") != std::string::npos)
            continue;
        out.push_back(std::stoul(tok, nullptr, 16));
    }
    return out.size() >= 2 ? out : fallback;
}

static uint32_t hash32(std::initializer_list<int64_t> vals) {
    uint32_t x = 0x9E3779B9u;
    for (auto v : vals) {
        x ^= (uint32_t)v;
        x *= 0x85EBCA6Bu;
        x ^= x >> 13;
        x *= 0xC2B2AE35u;
        x ^= x >> 16;
    }
    return x;
}

struct SLook {
    std::vector<uint32_t> ramp;
    uint32_t              outline = 0x0a0807;
    int                   rows    = 5;
    bool                  smooth  = false;
    bool                  blade   = false;
    bool                  flip    = false; // blade point at the left end
    uint32_t              rune    = 0;
    double                px      = 3; // screen px per art pixel
    int                   W = 0, H = 0;
    int64_t               seed = 0;
};

// Colour of screen pixel (x, y) of the frame box, or -1 for transparent.
static int64_t colourAt(const SLook& L, int x, int y) {
    const int dl = x, dt = y, dr = L.W - 1 - x, db = L.H - 1 - y;
    const int dpx = std::min({dl, dt, dr, db});
    const int d   = (int)std::floor(dpx / L.px); // 0 = outermost row
    if (d >= L.rows)
        return -1;

    // nibbled outer corners
    if (d == 0 && std::min(dl, dr) < L.px && std::min(dt, db) < L.px)
        return -1;
    if (d == 0)
        return L.outline;

    const int  side = dpx == dt ? 0 : dpx == dl ? 1 : dpx == db ? 2 : 3; // top left bottom right
    const bool lit  = side <= 1;
    const int  i    = (int)std::floor((side == 0 || side == 2 ? x : y) / L.px);
    const int  n    = (int)L.ramp.size();

    // row -> ramp index: darkest just inside the outline, lighter towards the
    // window; the lit sides one step lighter than the shadowed ones (spread over
    // however many colours the ramp has)
    const double t   = L.rows > 2 ? (double)(d - 1) / (L.rows - 2) : 1.0; // 0 at row 1 .. 1 at the inner row
    int          idx = (int)std::lround((1.0 - t) * (n - 2) + (lit ? 0.0 : 1.0));
    idx              = std::clamp(idx, 1, n - 1);

    // streaks: runs of 2-4 art pixels one shade lighter or darker
    const int len = 2 + (int)(hash32({i / 6, d, side, L.seed}) % 3);
    const int seg = (i + (int)(hash32({d, side, L.seed}) % 5)) / len;
    const uint32_t v = hash32({seg, d, side, 7, L.seed}) % 5;
    if (v == 0)
        idx -= 1;
    else if (v == 1)
        idx += 1;

    // highlights on the lit edges
    if (lit && d == L.rows - 1 && hash32({seg, 99, L.seed}) % 5 == 0)
        idx = 0;
    if (lit && L.rows > 3 && d == L.rows - 2 && hash32({seg, 98, L.seed}) % 9 == 0)
        idx = 0;

    return L.ramp[std::clamp(idx, 0, n - 1)];
}

static SP<Render::ITexture> makeStrip(const SLook& L, int x0, int y0, int w, int h) {
    if (w <= 0 || h <= 0)
        return nullptr;
    auto* surf = cairo_image_surface_create(CAIRO_FORMAT_ARGB32, w, h);
    if (cairo_surface_status(surf) != CAIRO_STATUS_SUCCESS) {
        cairo_surface_destroy(surf);
        return nullptr;
    }
    cairo_surface_flush(surf);
    auto*     data   = cairo_image_surface_get_data(surf);
    const int stride = cairo_image_surface_get_stride(surf);
    for (int y = 0; y < h; ++y) {
        auto* row = reinterpret_cast<uint32_t*>(data + (size_t)y * stride);
        for (int x = 0; x < w; ++x) {
            const int64_t c = L.smooth ? smooth::colourAt(L.ramp, L.outline, L.W, L.H, (int)std::lround(L.px * L.rows), L.seed, x0 + x, y0 + y) :
                                         colourAt(L, x0 + x, y0 + y);
            row[x]          = c < 0 ? 0u : (0xFF000000u | (uint32_t)c);
        }
    }
    cairo_surface_mark_dirty(surf);
    auto tex = g_pHyprRenderer->createTexture(surf);
    cairo_surface_destroy(surf);
    return tex;
}


// One group bar tab: an outline all round (corners nibbled), then rows from a
// lit top to a shadowed bottom, with the same streaks as the frame.
static int64_t tabColourAt(const SLook& L, int x, int y) {
    const int rx = (int)std::floor(x / L.px), ry = (int)std::floor(y / L.px);
    const int AW = std::max(1, (int)std::lround(L.W / L.px)), AH = std::max(1, (int)std::lround(L.H / L.px));
    const bool edgeX = x < L.px || x >= L.W - L.px;
    const bool edgeY = ry == 0 || y >= L.H - L.px;
    if (edgeX && edgeY)
        return -1;
    if (edgeX || edgeY)
        return L.outline;
    const int  n     = (int)L.ramp.size();
    const int  inner = std::max(1, AH - 2);
    const double t   = inner > 1 ? (double)(ry - 1) / (inner - 1) : 0.5; // 0 top .. 1 bottom
    int        idx   = 1 + (int)std::lround(t * (n - 2));
    const int  len   = 2 + (int)(hash32({rx / 6, ry, L.seed, 5}) % 3);
    const int  seg   = (rx + (int)(hash32({ry, L.seed, 6}) % 5)) / len;
    const uint32_t v = hash32({seg, ry, 11, L.seed}) % 5;
    if (v == 0)
        idx -= 1;
    else if (v == 1)
        idx += 1;
    if (ry == 1 && hash32({seg, 97, L.seed}) % 4 == 0)
        idx = 0;
    (void)AW;
    return L.ramp[std::clamp(idx, 0, n - 1)];
}

static SP<Render::ITexture> makeTab(const SLook& L) {
    if (L.W <= 0 || L.H <= 0)
        return nullptr;
    auto* surf = cairo_image_surface_create(CAIRO_FORMAT_ARGB32, L.W, L.H);
    if (cairo_surface_status(surf) != CAIRO_STATUS_SUCCESS) {
        cairo_surface_destroy(surf);
        return nullptr;
    }
    cairo_surface_flush(surf);
    auto*     data   = cairo_image_surface_get_data(surf);
    const int stride = cairo_image_surface_get_stride(surf);
    for (int y = 0; y < L.H; ++y) {
        auto* row = reinterpret_cast<uint32_t*>(data + (size_t)y * stride);
        for (int x = 0; x < L.W; ++x) {
            const int64_t c = L.blade ? smooth::bladeColourAt(L.ramp, L.outline, L.rune, L.W, L.H, L.seed, L.flip ? L.W - 1 - x : x, y) : tabColourAt(L, x, y);
            row[x]          = c < 0 ? 0u : (0xFF000000u | (uint32_t)c);
        }
    }
    cairo_surface_mark_dirty(surf);
    auto tex = g_pHyprRenderer->createTexture(surf);
    cairo_surface_destroy(surf);
    if (tex) {
        tex->setTexParameter(GL_TEXTURE_MAG_FILTER, GL_NEAREST);
        tex->setTexParameter(GL_TEXTURE_MIN_FILTER, GL_NEAREST);
    }
    return tex;
}

// --- decoration --------------------------------------------------------------

CSkyyFrame::CSkyyFrame(PHLWINDOW pWindow) : IHyprWindowDecoration(pWindow), m_pWindow(pWindow) {
    m_lastWindowPos  = pWindow->position(Desktop::View::IGeometric::GEOMETRIC_CURRENT);
    m_lastWindowSize = pWindow->size(Desktop::View::IGeometric::GEOMETRIC_CURRENT);
    g_frames.insert(this);
}

CSkyyFrame::~CSkyyFrame() {
    g_frames.erase(this);
    damageEntire();
}

static double thicknessLogical() {
    return (double)std::clamp<Config::INTEGER>(vars.pixel->value(), 1, 16) * std::clamp<Config::INTEGER>(vars.thickness->value(), 1, 16);
}

SDecorationPositioningInfo CSkyyFrame::getPositioningInfo() {
    const auto                 PWINDOW = m_pWindow.lock();
    SDecorationPositioningInfo info;
    info.policy   = DECORATION_POSITION_STICKY;
    info.reserved = true;
    info.priority = 9980;
    info.edges    = DECORATION_EDGE_BOTTOM | DECORATION_EDGE_LEFT | DECORATION_EDGE_RIGHT | DECORATION_EDGE_TOP;

    const double t = (PWINDOW && !PWINDOW->m_ruleApplicator->decorate().valueOrDefault()) ? 0 : thicknessLogical();
    info.desiredExtents = {{t, t}, {t, t}};
    m_fLastThickness    = t;
    return info;
}

void CSkyyFrame::onPositioningReply(const SDecorationPositioningReply& reply) {
    m_bAssignedGeometry = reply.assignedGeometry;
}

uint64_t CSkyyFrame::getDecorationFlags() {
    return DECORATION_PART_OF_MAIN_WINDOW;
}

eDecorationLayer CSkyyFrame::getDecorationLayer() {
    return DECORATION_LAYER_OVER;
}

std::string CSkyyFrame::getDisplayName() {
    return "skyyframe";
}

eDecorationType CSkyyFrame::getDecorationType() {
    return DECORATION_CUSTOM;
}

void CSkyyFrame::draw(Render::CRenderContext& ctx, PHLMONITOR pMonitor, float const& a, const Render::SWindowRenderPresentation& presentation) {
    if (!validMapped(m_pWindow))
        return;
    const auto PWINDOW = m_pWindow.lock();
    if (!PWINDOW->m_ruleApplicator->decorate().valueOrDefault())
        return;
    g_pHyprRenderer->addPassElement(ctx, makeUnique<CSkyyFramePass>(this, a));
}

std::vector<UP<IPassElement>> CSkyyFramePass::draw(Render::CRenderContext& ctx) {
    m_deco->drawPass(ctx, ctx.m_data.pMonitor.lock(), m_a);
    return {};
}

void CSkyyFrame::rebuild(int w, int h, int t, bool active) {
    static const std::vector<uint32_t> DEF_ACTIVE   = {0xef9f6c, 0x8d4038, 0x6c273c, 0x37152d, 0x260e1c};
    static const std::vector<uint32_t> DEF_INACTIVE = {0xabb0b6, 0x6f6e7e, 0x34373e, 0x261f27, 0x18131a};

    SLook L;
    L.ramp    = active ? parseRamp(vars.rampActive->value(), DEF_ACTIVE) : parseRamp(vars.rampInactive->value(), DEF_INACTIVE);
    auto out  = parseRamp(vars.outline->value() + " 000000", {0x0a0807, 0});
    L.outline = out[0];
    L.rows    = std::clamp<Config::INTEGER>(vars.thickness->value(), 1, 16);
    L.px      = (double)t / L.rows;
    L.W       = w;
    L.H       = h;
    L.seed    = vars.seed->value();
    L.smooth  = vars.smooth->value();

    m_tex[0] = makeStrip(L, 0, 0, w, t);             // top
    m_tex[1] = makeStrip(L, 0, h - t, w, t);         // bottom
    m_tex[2] = makeStrip(L, 0, t, t, h - 2 * t);     // left
    m_tex[3] = makeStrip(L, w - t, t, t, h - 2 * t); // right
    for (auto& tex : m_tex) {
        if (!tex)
            continue;
        tex->setTexParameter(GL_TEXTURE_MAG_FILTER, GL_NEAREST);
        tex->setTexParameter(GL_TEXTURE_MIN_FILTER, GL_NEAREST);
    }
}

void CSkyyFrame::drawPass(Render::CRenderContext& ctx, PHLMONITOR pMonitor, const float& a) {
    const auto PWINDOW = m_pWindow.lock();
    if (!PWINDOW || !pMonitor)
        return;

    const double thick = m_fLastThickness;
    if (thick <= 0 || m_bAssignedGeometry.width < thick * 2 + 1 || m_bAssignedGeometry.height < thick * 2 + 1)
        return;

    const auto PWORKSPACE      = PWINDOW->m_workspace;
    const auto WORKSPACEOFFSET = PWORKSPACE && !(PWINDOW->m_state & Desktop::View::WINDOW_STATE_PINNED) ? PWORKSPACE->m_renderOffset->value() : Vector2D();

    CBox inner = m_bAssignedGeometry;
    inner.translate(g_pDecorationPositioner->getEdgeDefinedPoint(DECORATION_EDGE_BOTTOM | DECORATION_EDGE_LEFT | DECORATION_EDGE_RIGHT | DECORATION_EDGE_TOP, PWINDOW));
    inner.translate(PWINDOW->presentation().floatingOffset() - pMonitor->m_position + WORKSPACEOFFSET);
    inner.expand(-thick).scale(pMonitor->m_scale).round();

    const int t = (int)std::lround(thick * pMonitor->m_scale);
    CBox      outer{inner.x - t, inner.y - t, inner.width + 2 * t, inner.height + 2 * t};
    const int W = (int)std::lround(outer.width), H = (int)std::lround(outer.height);
    if (W <= 2 * t || H <= 2 * t)
        return;

    const bool        active = Desktop::focusState()->window() == PWINDOW;
    const std::string key    = std::to_string(W) + "x" + std::to_string(H) + ":" + std::to_string(t) + ":" + (active ? "a" : "i") + ":" + vars.rampActive->value() + "|" +
        vars.rampInactive->value() + "|" + vars.outline->value() + "|" + std::to_string(vars.seed->value()) + "|" + std::to_string(vars.smooth->value());
    if (key != m_key) {
        rebuild(W, H, t, active);
        m_key = key;
    }

    const std::array<CBox, 4> boxes = {CBox{outer.x, outer.y, (double)W, (double)t}, CBox{outer.x, outer.y + H - t, (double)W, (double)t},
                                       CBox{outer.x, outer.y + t, (double)t, (double)(H - 2 * t)}, CBox{outer.x + W - t, outer.y + t, (double)t, (double)(H - 2 * t)}};

    g_pHyprOpenGL->scissor(ctx, nullptr);
    for (size_t i = 0; i < 4; ++i) {
        if (!m_tex[i])
            continue;
        g_pHyprOpenGL->renderTexture(ctx, m_tex[i], boxes[i], {.a = a});
    }

    m_bLastRelativeBox = CBox{0, 0, m_lastWindowSize.x, m_lastWindowSize.y}.addExtents(SBoxExtents{{thick, thick}, {thick, thick}});

    if (vars.tabs->value())
        drawTabs(ctx, pMonitor, a, PWINDOW->presentation().floatingOffset() - pMonitor->m_position + WORKSPACEOFFSET);
}

// Draws over Hyprland's own group bar (which the theme makes transparent but
// keeps for its layout and clicks): same tab boxes, pixel-art textures.
void CSkyyFrame::drawTabs(Render::CRenderContext& ctx, PHLMONITOR pMonitor, float a, const Vector2D& offset) {
    const auto PWINDOW = m_pWindow.lock();
    if (!PWINDOW)
        return;
    const auto& GROUP = PWINDOW->grouping().group();
    if (!GROUP || GROUP->size() < 1)
        return;

    IHyprWindowDecoration* bar = nullptr;
    for (const auto& d : PWINDOW->presentation().decorations()) {
        if (d->getDecorationType() == DECORATION_GROUPBAR) {
            bar = d.get();
            break;
        }
    }
    if (!bar)
        return;

    static auto PHEIGHT    = CConfigValue<Config::INTEGER>("group:groupbar:height");
    static auto PGAPSIN    = CConfigValue<Config::INTEGER>("group:groupbar:gaps_in");
    static auto PGAPSOUT   = CConfigValue<Config::INTEGER>("group:groupbar:gaps_out");
    static auto PINDICATOR = CConfigValue<Config::INTEGER>("group:groupbar:indicator_height");

    CBox box = g_pDecorationPositioner->getWindowDecorationBox(bar);
    box.translate(offset);
    if (box.width < 2 || box.height < 1)
        return;

    const size_t N      = GROUP->size();
    const size_t CUR    = GROUP->getCurrentIdx();
    const double barW   = (box.width - (double)*PGAPSIN * (N - 1)) / N;
    const double tabY   = box.y + box.height - *PGAPSOUT - *PINDICATOR - *PHEIGHT;
    const double scale  = pMonitor->m_scale;
    const int    H      = (int)std::lround(*PHEIGHT * scale);
    if (barW < 1 || H < 1)
        return;

    // whole screen pixels per art pixel, the same as the frame's
    const double px = std::max(1.0, std::round(std::clamp<Config::INTEGER>(vars.pixel->value(), 1, 16) * scale));

    std::vector<CBox> boxes;
    for (size_t i = 0; i < N; ++i) {
        CBox b{box.x + i * (barW + *PGAPSIN), tabY, barW, (double)*PHEIGHT};
        b.scale(scale).round();
        boxes.push_back(b);
    }

    std::string key = std::to_string(N) + ":" + std::to_string(CUR) + ":" + std::to_string(H) + ":" + std::to_string(px) + ":" + vars.tabRampActive->value() + "|" +
        vars.tabRampInactive->value() + "|" + vars.outline->value() + "|" + std::to_string(vars.seed->value());
    key += ":" + std::to_string(vars.tabBlade->value()) + vars.tabRuneActive->value() + "|" + vars.tabRuneInactive->value();
    for (auto& b : boxes)
        key += ":" + std::to_string((int)b.width);

    if (key != m_tabKey) {
        static const std::vector<uint32_t> DEF_A = {0xf2d898, 0xe3c27e, 0xc9a45c, 0x94763c, 0x5c4c2e};
        static const std::vector<uint32_t> DEF_I = {0x94763c, 0x6b5530, 0x4a3a26, 0x2e241a, 0x1c1610};
        m_tabTex.clear();
        for (size_t i = 0; i < N; ++i) {
            SLook L;
            L.ramp    = i == CUR ? parseRamp(vars.tabRampActive->value(), DEF_A) : parseRamp(vars.tabRampInactive->value(), DEF_I);
            L.outline = parseRamp(vars.outline->value() + " 000000", {0x0a0807, 0})[0];
            L.px      = px;
            L.blade   = vars.tabBlade->value();
            L.flip    = i % 2 == 1; // points meet points, flat ends meet flat ends
            L.rune    = parseRamp((i == CUR ? vars.tabRuneActive->value() : vars.tabRuneInactive->value()) + " 000000", {0x2a2314, 0})[0];
            L.W       = (int)boxes[i].width;
            L.H       = (int)boxes[i].height;
            L.seed    = vars.seed->value() + (int64_t)i * 31;
            m_tabTex.push_back(makeTab(L));
        }
        m_tabKey = key;
    }

    g_pHyprOpenGL->scissor(ctx, nullptr);
    for (size_t i = 0; i < N && i < m_tabTex.size(); ++i) {
        if (m_tabTex[i])
            g_pHyprOpenGL->renderTexture(ctx, m_tabTex[i], boxes[i], {.a = a});
    }
}

void CSkyyFrame::updateWindow(PHLWINDOW pWindow) {
    m_lastWindowPos  = pWindow->position(Desktop::View::IGeometric::GEOMETRIC_CURRENT);
    m_lastWindowSize = pWindow->size(Desktop::View::IGeometric::GEOMETRIC_CURRENT);
    damageEntire();
}

void CSkyyFrame::damageEntire() {
    CBox dm = m_bLastRelativeBox.copy().translate(m_lastWindowPos).expand(2);
    g_pHyprRenderer->damageBox(dm);
}
