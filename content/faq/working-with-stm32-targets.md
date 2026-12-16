# Working with STM32 targets

## Can I debug the native code on any STM32 board

You need access to the board's supported SWD or JTAG debug interface and a compatible probe. Many STM32 Discovery and Nucleo boards include an ST-LINK probe. This is separate from the serial connection used for managed debugging.

## How to convert MCU pin name to nanoFramework pin number?

nF pin number is calculated like so: `portNumber * 16 + pinNumber`. For STMs, ports are numbered alphabetically, so PA=0, PB=1, PC=2 and so on. For example, PD4 corresponds to nF pin number 52, because `3 * 16 + 4 = 52`.
