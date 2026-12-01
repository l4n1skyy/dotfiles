/* GTK 3 colours from the current fuck-omarchy theme (colors.toml). Generated from
 * ~/.config/fuck-omarchy/themed/gtk3.css.tpl, copied to ~/.config/gtk-3.0/gtk.css by
 * skyyapptheme. GTK 3's Adwaita has most colours built in, so the main surfaces are
 * also set by hand below. Apps read this when they start. */

@define-color theme_bg_color {{ background }};
@define-color theme_fg_color {{ foreground }};
@define-color theme_base_color {{ dark_background }};
@define-color theme_text_color {{ foreground }};
@define-color theme_selected_bg_color {{ accent }};
@define-color theme_selected_fg_color {{ bright_foreground }};
@define-color theme_unfocused_bg_color {{ background }};
@define-color theme_unfocused_fg_color {{ foreground }};
@define-color theme_unfocused_base_color {{ dark_background }};
@define-color theme_unfocused_text_color {{ foreground }};
@define-color theme_unfocused_selected_bg_color {{ accent }};
@define-color theme_unfocused_selected_fg_color {{ bright_foreground }};
@define-color borders {{ mix background foreground 12% }};
@define-color unfocused_borders {{ mix background foreground 12% }};
@define-color insensitive_bg_color {{ background }};
@define-color insensitive_fg_color {{ dark_foreground }};

window, .background, dialog, messagedialog .dialog-action-box { background-color: {{ background }}; color: {{ foreground }}; }
.view, iconview, textview text, treeview.view, list, row { background-color: {{ dark_background }}; color: {{ foreground }}; }
headerbar, .titlebar, menubar, toolbar { background: {{ mix background foreground 6% }}; color: {{ foreground }}; border-color: {{ mix background foreground 12% }}; box-shadow: none; }
.sidebar, stacksidebar, placessidebar { background-color: {{ mix background foreground 6% }}; }
popover, menu, .menu, .context-menu, tooltip { background-color: {{ mix background foreground 10% }}; color: {{ foreground }}; }
entry, spinbutton, textview { background-color: {{ dark_background }}; color: {{ foreground }}; border-color: {{ mix background foreground 12% }}; }
button { background-image: none; background-color: {{ mix background foreground 10% }}; color: {{ foreground }}; border-color: {{ mix background foreground 12% }}; box-shadow: none; text-shadow: none; }
button:hover { background-color: {{ mix background foreground 20% }}; }
button.suggested-action, button:checked { background-color: {{ accent }}; color: {{ bright_foreground }}; }
*:selected, selection, treeview.view:selected, row:selected { background-color: {{ accent }}; color: {{ bright_foreground }}; }
scale highlight, progressbar progress, switch:checked { background-color: {{ accent }}; }
