# Working with ESP32 targets

## Can I use Smart Config to configure my ESP32 devices

Yes you can! The Smart Config is automatically started when the device is booted and there is no wireless SSID set up. i.e. When the device is first flashed.

To configure the device use one of the Smart Config apps on your phone such as: the ESP8266 SmartConfig, DHC smartConfig apps on Android and EspressiF ESpTouch on IOS.

Connect phone to Wifi to the Access point, run Smart Config application which will prompt you for the AP password.
This will then send the details to the device. The device saves the details and connects to the AP point. When connected it confirms the connection back to the Phone.

When the device is next rebooted the device automatically connects to AP as the WiFi details have been saved.

For more information see the [tutorial on ESP32 provisioning for WiFi](https://www.switchdoc.com/2018/06/tutorial-esp32-bc24-provisioning-for-wifi).

In your application you can wait for the network to be configured/connected by waiting for the IP to be set. This example checks the first network interface and displays its saved SSID if it is a Wi-Fi station with a matching configuration.

```csharp
using System;
using System.Net.NetworkInformation;
using System.Threading;

static void WaitIP()
{
    Console.WriteLine("Wait for IP");
        while (true)
        {
            NetworkInterface ni = NetworkInterface.GetAllNetworkInterfaces()[0];
            if (ni.IPv4Address != null && ni.IPv4Address.Length > 0)
            {
                if (ni.IPv4Address[0] != '0')
                {
                    Console.WriteLine("Have IP " + ni.IPv4Address);

                    bool foundConfig = false;
                    if (ni.NetworkInterfaceType == NetworkInterfaceType.Wireless80211)
                    {
                        Wireless80211Configuration[] configs =
                            Wireless80211Configuration.GetAllWireless80211Configurations();
                        foreach (Wireless80211Configuration config in configs)
                        {
                            if (config.Id == ni.SpecificConfigId)
                            {
                                Console.WriteLine("Configured SSID: " + config.Ssid);
                                foundConfig = true;
                                break;
                            }
                        }
                    }

                    if (!foundConfig)
                    {
                        Console.WriteLine("No matching Wi-Fi station configuration found.");
                    }
                    break;
                }
            }
            Thread.Sleep(1000);
        }
}
```

## Can I debug nanoCLR code on ESP32 using Visual Studio without any special hardware

Yes you can! Follow the old-school steps described in the [debugging without special hardware section](../building/build-esp32.md#debugging-nanoclr-without-special-hardware).

## How do I decode a _Guru Meditation Error_ output?

We have a VS Code Task to help on this. If you have installed the Tasks template we offer for VS Code, you'll find it under the name "Decode ESP32 back trace". Here's a [blog post](https://jsimoesblog.wordpress.com/2022/11/04/decoding-esp32-back-trace/) with the instructions on how to use it.
