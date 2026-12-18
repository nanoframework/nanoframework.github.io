# Flash a nanoCLR image in a TI CC32xx board

## How To guide

To flash nanoCLR image in a TI board [Uniflash](https://www.ti.com/tool/uniflash) tool from TI is required.

> **Warning:** Programming an image can erase or replace existing flash contents and device configuration. Back up what you need and verify the image and project settings for your specific board before burning.

The following is a development-board procedure for **CC3220SF-LAUNCHXL**, not a production provisioning recipe or a procedure for every CC32xx variant. Install UniFlash and the board's USB drivers first. The procedure and the exact nanoFramework image settings have not been tested with a current tool and device.

1. Obtain `nanoCLR.bin` built for `TI_CC3220SF_LAUNCHXL`; do not use an image for a different CC32xx device.
1. With the board unpowered, place the **SOP** jumper on the middle pair (position 1), giving SOP[2:0] = `010` for programming.
![uniflash-start-screen](../../images/ti/cc3220sf-launchxl-sop-program-clr.jpg)
1. Connect the board using the USB cable and reset it if needed. Close terminal applications that have the board's serial port open.
1. Start Uniflash. The board should be detected and listed.
![uniflash-start-screen](../../images/ti/ti-uniflash-start-screen.png)
1. Click the **Start** button there and select the project corresponding to your board. If you have not created a project, see [preparing a UniFlash project](#prepare-a-uniflash-project-for-a-cc32xx-board).
1. In the project's simple view, select `nanoCLR.bin` as the **MCU image** using **Browse**. This is the application binary inside an ImageCreator programming image, not a complete ImageCreator image by itself. Check the service pack and signing settings described below.
![uniflash-project-loaded-screen](../../images/ti/ti-uniflash-browse-image.png)
1. Click the **Connect** button.
![uniflash-project-loaded-screen](../../images/ti/ti-uniflash-project-screen.png)
1. After the connection with the target is successfully established the device status and capabilities will be listed at the top right corner.
1. Click **Burn**, then follow the **Program Image** prompt to generate and program the image.
![uniflash-project-loaded-screen](../../images/ti/ti-uniflash-dev-caps-and-burn.png)
1. After programming succeeds, disconnect power, move the SOP jumper to the first pair (position 0, SOP[2:0] = `000`), reconnect power and reset the board. Check Visual Studio Device Explorer for the nanoFramework device.

## Prepare a Uniflash project for a CC32xx board

1. In UniFlash, select **CC3220SF-LAUNCHXL** and **Start Image Creator**. Choose **New Project**, give it a name, select **CC3220SF** and **Develop**, and create the project. Development-mode images are tied to the device MAC address; confirm the device settings when connecting.
1. In simple view, select the matching CC3220 service-pack `.bin` from the installed SimpleLink CC32xx SDK and select the target's `nanoCLR.bin` as the MCU image. Review all project settings before programming.
1. Save the project. Return to the flashing instructions above to connect and program it.

TI's [ImageCreator user guide](https://www.ti.com/lit/swru469) describes the device modes, service packs, image creation and signing. Its simple development workflow may sign the MCU image using a dummy certificate: that is not a production security configuration. Use the signing, certificate and production-provisioning process appropriate for your device; do not assume the development defaults are suitable for deployed products.

For board-specific SOP settings and the UniFlash project screens, see [TI's ImageCreator training](https://dev.ti.com/tirex/explore/node?node=A__AO65I8EbMpDXWvMgTJd5Sg__SIMPLELINK-ACADEMY-CC32XX__-LLELo7__LATEST) and this [CC3220SF-LAUNCHXL setup example](https://docs.aws.amazon.com/freertos/latest/userguide/burn-initial-firmware-ti.html). The latter uses a different application and its certificates and settings should not be copied as nanoFramework defaults.
