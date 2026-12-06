# Copyright (c) 2010 Aldo Cortesi
# Copyright (c) 2010, 2014 dequis
# Copyright (c) 2012 Randall Ma
# Copyright (c) 2012-2014 Tycho Andersen
# Copyright (c) 2012 Craig Barnes
# Copyright (c) 2013 horsik
# Copyright (c) 2013 Tao Sauvage
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in
# all copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.
import os
import subprocess

from libqtile import layout, qtile, hook
from libqtile.config import Match, Screen, Output
from libqtile.lazy import lazy
from libqtile.backend.wayland import InputConfig

from groups import create_groups
from binds import create_keymaps, create_mousemaps
from screens import create_screens
from dracula.themes.dracula import Dracula

@hook.subscribe.startup_once
def autostart():
    if qtile.core.name == "wayland":
        os.environ.setdefault("XDG_CURRENT_DESKTOP", "qtile:wlroots")
        os.environ.setdefault("XDG_SESSION_DESKTOP", "qtile:wlroots")
        env_vars = [
            "WAYLAND_DISPLAY",
            "DISPLAY",
            "XDG_CURRENT_DESKTOP",
            "XDG_SESSION_TYPE",
            "XDG_SESSION_DESKTOP",
        ]
        subprocess.run(
            ["systemctl", "--user", "import-environment", *env_vars],
            check=False,
        )
        subprocess.run(
            ["dbus-update-activation-environment", "--systemd", *env_vars],
            check=False,
        )
        subprocess.run(
            [ "sh", "-c", "sleep 1 && systemctl --user start nixos-fake-graphical-session.target" ],
            check=False,
        )
    else:
        os.environ.setdefault("XDG_CURRENT_DESKTOP", "qtile")
        os.environ.setdefault("XDG_SESSION_TYPE", "x11")

    subprocess.run(["systemctl", "--user", "restart", "blueman-applet.service", "nm-applet.service"], check=False)

@hook.subscribe.client_managed
def floating_windows_front(client) -> None:
    """
    Floating windows spawn below others (exclusive to wayland)
    With this function we force floating windows to spawn front
    """

    if client.floating:
        client.keep_above(enable=True)

colors = Dracula()

layouts = [
    layout.Max(),
    layout.Matrix(
        border_focus=colors["pink"],
        border_normal=colors["cyan"],
        border_width=2,
        margin=2,
    ),
]

widget_defaults = dict(
    font="FantasqueSansM Nerd Font",
    fontsize=12,
    padding=3,
)
widget_defaults.update(colors)
extension_defaults = widget_defaults.copy()

groups = create_groups()

def generate_screens(outputs: list[Output]) -> list[Screen]:
    return create_screens(outputs)

keys = create_keymaps(groups)

mouse = create_mousemaps()

dgroups_key_binder = None
dgroups_app_rules = []  # type: list
follow_mouse_focus = True
bring_front_click = True
floats_kept_above = True
cursor_warp = False
floating_layout = layout.Floating(
    float_rules=[
        # Run the utility of `xprop` to see the wm class and name of an X client.
        *layout.Floating.default_float_rules,
        Match(wm_class="confirmreset"),  # gitk
        Match(wm_class="makebranch"),  # gitk
        Match(wm_class="maketag"),  # gitk
        Match(wm_class="ssh-askpass"),  # ssh-askpass
        Match(title="branchdialog"),  # gitk
        Match(title="pinentry"),  # GPG key password entry
    ]
)
auto_fullscreen = True
focus_on_window_activation = "smart"
focus_previous_on_window_remove = False
reconfigure_screens = True

# If things like steam games want to auto-minimize themselves when losing
# focus, should we respect this or not?
auto_minimize = True

# When using the Wayland backend, this can be used to configure input devices.
wl_input_rules = {
    "type:keyboard": InputConfig(
        kb_layout="us,us(intl)",
        kb_options="terminate:ctrl_alt_bksp",
    ),
    "type:touchpad": InputConfig(
        tap=True,
        natural_scroll=True,
        scroll_method="two_finger",
    ),
}

# xcursor theme (string or None) and size (integer) for Wayland backend
wl_xcursor_theme = None
wl_xcursor_size = 24

# XXX: Gasp! We're lying here. In fact, nobody really uses or cares about this
# string besides java UI toolkits; you can see several discussions on the
# mailing lists, GitHub issues, and other WM documentation that suggest setting
# this string if your java app doesn't work correctly. We may as well just lie
# and say that we're a working one by default.
#
# We choose LG3D to maximize irony: it is a 3D non-reparenting WM written in
# java that happens to be on java's whitelist.
wmname = "LG3D"
