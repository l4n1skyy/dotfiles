/* GTK 4 / libadwaita colours from the current fuck-omarchy theme (colors.toml).
 * Generated from ~/.config/fuck-omarchy/themed/gtk.css.tpl on every theme switch and
 * copied to ~/.config/gtk-4.0/gtk.css by skyyapptheme. A theme can ship its own gtk.css.
 * GTK apps read this when they start: reopen them after a switch. */

:root {
  --accent-color: {{ mix accent foreground 35% }};
  --accent-bg-color: {{ accent }};
  --accent-fg-color: {{ bright_foreground }};

  --destructive-color: {{ bright_red }};
  --destructive-bg-color: {{ red }};
  --destructive-fg-color: {{ bright_foreground }};
  --success-color: {{ bright_green }};
  --success-bg-color: {{ green }};
  --success-fg-color: {{ background }};
  --warning-color: {{ bright_yellow }};
  --warning-bg-color: {{ yellow }};
  --warning-fg-color: {{ background }};
  --error-color: {{ bright_red }};
  --error-bg-color: {{ red }};
  --error-fg-color: {{ bright_foreground }};

  --window-bg-color: {{ background }};
  --window-fg-color: {{ foreground }};
  --view-bg-color: {{ dark_background }};
  --view-fg-color: {{ foreground }};
  --headerbar-bg-color: {{ mix background foreground 6% }};
  --headerbar-fg-color: {{ foreground }};
  --headerbar-border-color: {{ foreground }};
  --headerbar-backdrop-color: {{ background }};
  --sidebar-bg-color: {{ mix background foreground 6% }};
  --sidebar-fg-color: {{ foreground }};
  --sidebar-backdrop-color: {{ background }};
  --secondary-sidebar-bg-color: {{ mix background foreground 4% }};
  --secondary-sidebar-fg-color: {{ foreground }};
  --secondary-sidebar-backdrop-color: {{ background }};
  --card-bg-color: {{ mix background foreground 6% }};
  --card-fg-color: {{ foreground }};
  --dialog-bg-color: {{ mix background foreground 6% }};
  --dialog-fg-color: {{ foreground }};
  --popover-bg-color: {{ mix background foreground 10% }};
  --popover-fg-color: {{ foreground }};
  --thumbnail-bg-color: {{ mix background foreground 10% }};
  --thumbnail-fg-color: {{ foreground }};
  --overview-bg-color: {{ dark_background }};
  --overview-fg-color: {{ foreground }};
}

/* Plain GTK 4 apps (no libadwaita) still use the old named colours */
@define-color accent_color {{ mix accent foreground 35% }};
@define-color accent_bg_color {{ accent }};
@define-color accent_fg_color {{ bright_foreground }};
@define-color window_bg_color {{ background }};
@define-color window_fg_color {{ foreground }};
@define-color view_bg_color {{ dark_background }};
@define-color view_fg_color {{ foreground }};
@define-color headerbar_bg_color {{ mix background foreground 6% }};
@define-color headerbar_fg_color {{ foreground }};
@define-color sidebar_bg_color {{ mix background foreground 6% }};
@define-color sidebar_fg_color {{ foreground }};
@define-color card_bg_color {{ mix background foreground 6% }};
@define-color card_fg_color {{ foreground }};
@define-color dialog_bg_color {{ mix background foreground 6% }};
@define-color dialog_fg_color {{ foreground }};
@define-color popover_bg_color {{ mix background foreground 10% }};
@define-color popover_fg_color {{ foreground }};
@define-color theme_bg_color {{ background }};
@define-color theme_fg_color {{ foreground }};
@define-color theme_base_color {{ dark_background }};
@define-color theme_text_color {{ foreground }};
@define-color theme_selected_bg_color {{ accent }};
@define-color theme_selected_fg_color {{ bright_foreground }};
