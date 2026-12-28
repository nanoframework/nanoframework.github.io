# Date and Time

## About this document

This document describes how .NET **nanoFramework** handles Date & Time and the available option regarding this matter.

## UTC and local time

Time (and date) is fundamental for the inner works of .NET **nanoFramework**. But an application running on top of it can make use of it, or not, thus making relevant the discussion and evaluation of the related features and associated code.
Because .NET **nanoFramework** runs on constrained resources platforms inclusion of features that increase both RAM and FLASH usage has to be considered and evaluated.

Supporting local time would require an API to set the platform timezone, data for a very large number of timezones, handling of daylight-saving changes, and conversion between the different kinds. All of this adds RAM and FLASH usage that .NET nanoFramework cannot spare.

Considering all the above, .NET **nanoFramework** addresses this matter providing the _absolute minimal viable_ options.
The nanoFramework [`DateTime` API](https://docs.nanoframework.net/api/System.DateTime.html) treats values as UTC. There is no support for `DateTime.Kind.Local`, setting timezone or converting to/from the different kinds.
If an application requires this, it has to implement it at its own level.

## Time source

- ChibiOS targets use the hardware RTC for wall-clock time when `NF_FEATURE_RTC` is enabled in Kconfig. Without it, they derive the time from the system tick. Current ChibiOS defconfigs enable `NF_FEATURE_RTC`.
- ESP32 targets always use the ESP-IDF system time from `gettimeofday`; the `NF_FEATURE_RTC` option does not change that behavior.
- TI SimpleLink targets use the TI-RTOS `Seconds` module.

Independently of the platform wall-clock source, CLR internals such as timers, timeouts and GC timings use the system tick as their time base.

## RTC and hardware

Leveraging the RTC hardware peripheral allows several interesting/valuable features:

- more accurate timekeeping (when compared with a regular timer);
- possibility for timekeeping in sleep/deep sleep modes;
- setting alarms to wake-up the system at a future time;
