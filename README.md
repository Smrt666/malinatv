# Malinatv
Raspberry Pi 4 TV setup docs and configuration.

## Hardware
- Raspberry Pi 4 Model B 4 GB RAM computer
- JVC LT-37A80ZU TV 1366 × 768 (16 : 9)
- Official Pi 4 USB-C power supply, EU plug, 5.1 V / 3 A
- Micro-HDMI → full-size HDMI cable, 1 m
- Official Raspberry Pi 4 plastic case
- Official Pi 4 Case Fan including heatsink
- Raspberry Pi 32 GB A2 microSD, unprogrammed (64 GB if price is similar)

An existing USB SSD can be useful later, but introduces an adapter, power 
demand and another compatibility variable. A bus-powered hard disk may need 
a powered hub.

The specific TV crops the image. (It doesn't even support PC
HDMI connections officially, but it is a 2006 model, so who knows.)
On the default 1280×720 resolution TV zoom does not work and
we get the perfect fit with:
```sh
sudo modetest -M vc4   -w 35:"left margin":45   -w 35:"right margin":55   -w 35:"top margin":24   -w 35:"bottom margin":30
``` 

## Software
### OS
- Trixie-based Raspberry Pi OS
- Possible alternatives: 
    - LibreELEC: Purpose-built Kodi appliance; good choice for local/network media. Not a normal desktop; no ordinary apt workflow;
        arbitrary software and desktop control are less convenient.
    - OSMC: Kodi-focused, but with a more conventional Debian-based environment underneath. More appliance-oriented than Pi OS;
        desktop/casting software still needs integration.
    - Batocera: Controller-friendly gaming appliance; dedicated Pi 4 image. Better as a separate gaming installation than the foundation for 
        this mixed TV/desktop project.
  
### Mirror another device
- Moonlight/Sunshine
- Install Sunshine on each sending computer, and Moonlight Qt on the Pi.
```
Windows/Linux computer                     Raspberry Pi → HDMI → TV
Sunshine captures and encodes  ──network──>  Moonlight receives and displays
```
- ScreenStream on Android

### Remote control
- VNC
- Important distinction: Same desktop, not a separate remote login.
    You want remote actions to affect what the TV shows. A remote-desktop solution that creates a separate session can be the wrong tool 
    even if login works.
- Current Raspberry Pi OS includes WayVNC. Enable VNC through Control Centre or raspi-config, then connect to the Pi’s local address using 
    a compatible viewer.
- Raspberry Pi recommends TigerVNC for computers; authentication uses a valid Pi username/password. This shares the desktop on the Pi rather 
    than merely providing a media remote.
- Do not use VNC as the movie transport.
- Alternative: If you want only a browser, noVNC plus websockify can provide a browser frontend to VNC. Websockify supports 
    encrypted WebSocket connections and authentication mechanisms. 1
    This needs extra setup: HTTPS, authentication, compatibility with the VNC server, and automatic service startup.

### Play directly from the Pi
- Kodi / browser
For a file on a laptop, let Kodi read the file through a network share instead of mirroring the laptop’s player.

## Troubleshooting
### Power / heat
- Check for power/thermal problems with:
```sh
vcgencmd get_throttled
vcgencmd measure_temp
```
- A proper passive heatsink case should replace heatsink if the need arises.
Metal construction can affect Wi-Fi/Bluetooth.

### WiFi setup
- Connect the Pi and sender to 5 GHz Wi-Fi where possible.
- Do not hide the Pi directly behind the TV’s metal chassis.
- Set the correct wireless country.
- Check that guest-network/client isolation is not preventing devices from reaching the Pi.
- If it turns out that WiFi has some problems replace it with ethernet.