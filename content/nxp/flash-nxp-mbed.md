# Flash nanoBooter and nanoCLR on the NXP MIMXRT1060-EVK using DAPLink

## How To guide

The MIMXRT1060-EVK's onboard OpenSDA probe can present an offline DAPLink mass-storage device. With compatible probe firmware, copy the combined image to that disk; this does not depend on the retired Mbed online services. These steps concern the EVK, not necessarily EVKB or EVKC revisions.

> NOTE: If DAPLink was replaced by LPC-Link2 or J-Link probe firmware, the mass-storage procedure may not be available. Select the probe firmware for the exact board and follow [NXP AN13206](https://www.nxp.com/docs/en/application-note/AN13206.pdf) and the [OpenSDA firmware instructions](https://www.nxp.com/design/microcontrollers-developer-resources/ides-for-kinetis-mcus/opensda-serial-and-debug-adapter:OPENSDA?&tid=vanOpenSDA#MIMXRT1060-EVK). The probe presents USB device interfaces to the host computer.

1. Download the matching [NXP_MIMXRT1060_EVK firmware package](https://github.com/nanoframework/Home#nxp-boards).
2. Check that **J1** is in middle position (power from micro-usb port) and connect usb cable to **J41** usb.
3. Removable disk "rt1060-evk" should appear in file manager.
4. Extract downloaded image and copy nanoFramework image "nanobooter-nanoclr.hex" to removable disk.
![rt1060_removable_disk](../../images/nxp/rt1060_disk.png)
5. Device should automatically program flash and reset itself after short time.
6. Check whether programming was successful by resetting the board while pressing the **SW8** button. If a green LED starts blinking, nanoBooter is working correctly.
7. Finally reset the board and open Visual Studio. Device should be recognized by Device Explorer nanoFramework plugin.
![rt1060_device_explorer](../../images/nxp/rt1060_device_explorer.jpg)

## FAQ

- Device is not recognized by Device Explorer.

> Try to restart Visual Studio
> Check that firmware was properly programmed, try booting to nanoBooter, device should be listed in Devices Explorer

- In FAIL.txt on removable disk error: "The interface firmware FAILED to reset/halt the target MCU"

> Check that jumpers J47, J48, J49 are present and J44 is not
> Jumper J1 must be in middle position if your not using external power

- Device correctly boots to nanoBooter but is not detected otherwise

> With the probe firmware used by this procedure, programming separate images can erase the previously programmed image. Use the combined image and verify the behavior for the selected probe firmware.
