#pragma once

#define WLR_USE_UNSTABLE

#include <array>
#include <string>
#include <vector>
#include <hyprland/src/render/decorations/IHyprWindowDecoration.hpp>
#include <hyprland/src/render/pass/PassElement.hpp>
#include <hyprland/src/render/Texture.hpp>

class CSkyyFrame : public IHyprWindowDecoration {
  public:
    CSkyyFrame(PHLWINDOW);
    virtual ~CSkyyFrame();

    virtual SDecorationPositioningInfo getPositioningInfo() override;
    virtual void                       onPositioningReply(const SDecorationPositioningReply& reply) override;
    virtual void                       draw(Render::CRenderContext& ctx, PHLMONITOR pMonitor, float const& a, const Render::SWindowRenderPresentation& presentation) override;
    virtual eDecorationType            getDecorationType() override;
    virtual void                       updateWindow(PHLWINDOW) override;
    virtual void                       damageEntire() override;
    virtual uint64_t                   getDecorationFlags() override;
    virtual eDecorationLayer           getDecorationLayer() override;
    virtual std::string                getDisplayName() override;

    void                               drawPass(Render::CRenderContext& ctx, PHLMONITOR, float const& a);

  private:
    void                              rebuild(int w, int h, int t, bool active);
    void                              drawTabs(Render::CRenderContext& ctx, PHLMONITOR pMonitor, float a, const Vector2D& offset);

    PHLWINDOWREF                      m_pWindow;
    CBox                              m_bAssignedGeometry;
    CBox                              m_bLastRelativeBox;
    Vector2D                          m_lastWindowPos;
    Vector2D                          m_lastWindowSize;
    double                            m_fLastThickness = 0;

    // top, bottom, left, right strips for the current size/state
    std::array<SP<Render::ITexture>, 4> m_tex;
    std::string                       m_key;

    // group bar tabs: one texture per tab
    std::vector<SP<Render::ITexture>> m_tabTex;
    std::string                       m_tabKey;
};

class CSkyyFramePass : public IPassElement {
  public:
    CSkyyFramePass(CSkyyFrame* deco, float a) : m_deco(deco), m_a(a) {}
    virtual ~CSkyyFramePass() = default;

    virtual std::vector<UP<IPassElement>> draw(Render::CRenderContext& ctx) override;
    virtual bool                          needsLiveBlur(Render::CRenderContext& ctx) override {
        return false;
    }
    virtual bool needsPrecomputeBlur(Render::CRenderContext& ctx) override {
        return false;
    }
    virtual const char* passName() override {
        return "CSkyyFramePass";
    }
    virtual ePassElementType type() override {
        return EK_CUSTOM;
    }

  private:
    CSkyyFrame* m_deco;
    float       m_a;
};

void damageAllFrames();
