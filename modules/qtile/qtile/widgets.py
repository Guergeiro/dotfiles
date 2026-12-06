import os
import libqtile.resources
from libqtile import bar, hook, qtile
from libqtile.config import Screen
from qtile_extras import widget
from constants import MAIN_KEYS, SECONDARY_KEYS, DRACULA

logo = os.path.join(DRACULA, "wallpapers", "dracula_qtile.png")

def create_groupbox_widget(is_main: bool) -> widget.GroupBox:
    visible = MAIN_KEYS if is_main else SECONDARY_KEYS
    return widget.GroupBox(
        visible_groups=visible,
        disable_drag=True,
        toggle=False,
        highlight_method='block',
    )

def create_bar_widget(is_main: bool) -> bar.Bar:
    top_widgets = [
        widget.QuickExit(),
        create_groupbox_widget(is_main),
        widget.Spacer()
    ]

    if is_main:
        top_widgets.extend([
            widget.KeyboardLayout(configured_keyboards=["us", "us(intl)"]),
            widget.StatusNotifier(),
            widget.UPowerWidget(),
            widget.BrightnessControl(name="brightness"),
            widget.PulseVolumeExtra(name="pulsevolume"),
            widget.Clock(format="%Y-%m-%d %a %H:%M"),
        ])

    top_widgets.append(widget.CurrentLayout(mode="icon"))

    return bar.Bar(
        top_widgets,
        24,
    )

def create_screen_widget(is_main: bool) -> Screen:
    screen = Screen(
        top=create_bar_widget(is_main),
        wallpaper=logo,
        wallpaper_mode="stretch",
    )
    screen.is_main = is_main
    return screen
