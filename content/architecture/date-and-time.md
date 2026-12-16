# Date and Time

## About this document

This document describes how .NET **nanoFramework** handles Date & Time and the available option regarding this matter.

## UTC and local time

Time (and date) is fundamental for the inner works of .NET **nanoFramework**. But an application running on top of it can make use of it, or not, thus making relevant the discussion and evaluation of the related features and associated code.
Because .NET **nanoFramework** runs on constrained resources platforms inclusion of features that increase both RAM and FLASH usage has to be considered and evaluated.

Desktop .NET supports local and UTC times and conversions between them. Supporting local time requires additional facilities such as timezone data and daylight-saving rules.

Considering all the above, .NET **nanoFramework** addresses this matter providing the _absolute minimal viable_ options.
The nanoFramework [`DateTime` API](https://docs.nanoframework.net/api/System.DateTime.html) treats values as UTC. There is no support for `DateTime.Kind.Local`, setting timezone or converting to/from the different kinds.
If an application requires this, it has to implement it at its own level.

## Time source

Constructing a `DateTime` from explicit fields or ticks creates the specified value; it does not read a clock. `DateTime.UtcNow` reads the platform's current time, which must be set or synchronized for meaningful wall-clock values.

The clock and elapsed-time implementation depends on the target and RTOS; CMSIS SysTick is not a framework-wide requirement. An available hardware [RTC](https://en.wikipedia.org/wiki/Real-time_clock) can provide a wall-clock source on supported targets. Board designers should check the target's RTC implementation and `NF_FEATURE_RTC` configuration rather than assuming that every port uses the same source.

## RTC and hardware

Leveraging the RTC hardware peripheral allows several interesting/valuable features:

- more accurate timekeeping (when compared with a regular timer);
- possibility for timekeeping in sleep/deep sleep modes;
- setting alarms to wake-up the system at a future time;
