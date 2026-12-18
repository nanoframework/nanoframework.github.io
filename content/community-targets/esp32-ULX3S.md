# ULX3S specific articles

See the [Main Radiona ULX3S page](https://radiona.org/ulx3s/), and [emard's source](https://github.com/emard/ulx3s).

The full ULX3S schematic is available in the [schematics PDF document](https://github.com/emard/ulx3s/blob/master/doc/schematics.pdf).

See in particular the ESP32 connections:

![ESP32 schematic](../../images/ESP32_on_ULX3S.png)

The [LED schematic](https://github.com/emard/ulx3s/blob/master/blinkey.sch) identifies D22 as blue and documents revision-dependent Wi-Fi GPIO connections, including GPIO2 for v1.7 and GPIO5 on some earlier revisions. Check the schematic for your exact PCB revision before using an LED pin; the image above is not a universal mapping.
