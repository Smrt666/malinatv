# HDMI overscan compensation

The JVC LT-37A80ZU television crops the edges of the HDMI picture (overscan). Malinatv compensates for this by applying DRM connector margin properties through `modetest` using the Raspberry Pi VC4 graphics driver.

The margins shrink the displayed desktop slightly and leave black borders around the edges, keeping the desktop and applications fully visible.

Current output: **HDMI-A-1, 1280 × 720 @ 50 Hz**

| Margin | Value |
|---|---:|
| Left | 45 px |
| Right | 55 px |
| Top | 24 px |
| Bottom | 30 px |

The settings are applied at startup by a systemd service. They are runtime display settings and do not change the desktop resolution.