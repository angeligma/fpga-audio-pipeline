## FPGA Digital Signal Processor & Audio Pipeline

A real-time digital audio pipeline on the iCEBreaker FPGA that receives a
live I2S audio stream, converts it from serial to parallel samples for
processing, and streams it back out over I2S — the foundation for building
real-time audio effects entirely in hardware.

**Stack:** Verilog · iCEBreaker FPGA · I2S · AXI-Stream · PLL clocking

### Overview

Generates a dedicated audio clock from the board's 12MHz oscillator using an
onboard PLL, uses that clock to receive stereo audio in over I2S, converts
the serial audio stream into parallel left/right sample words for
processing, then converts the (possibly modified) samples back into a
serial I2S stream for output — all synchronized end-to-end at audio rate
with no software or CPU involved.

### Highlights

- **PLL-derived audio clock generation** — rather than running the audio
  interface off the board's raw 12MHz input clock, a phase-locked loop
  generates a dedicated, appropriately-scaled clock specifically for the
  I2S audio path, decoupling audio timing from the board's general system
  clock
- **Metastability-safe reset handling** — the external reset signal, which
  arrives asynchronously and undebounced, is passed through a two-stage
  synchronizer before being used anywhere in the design, preventing
  metastability from propagating into the audio pipeline
- **Full-duplex I2S interface** — simultaneously drives an I2S transmit
  path (main clock, left/right clock, bit clock, and serial data out) and
  receives an I2S input stream (the same clocking signals, plus serial
  data in), enabling the board to act as both an audio source and an audio
  sink at once
- **Serial-to-parallel and parallel-to-serial sample conversion** — a
  serial-in/parallel-out (SIPO) stage unpacks the incoming bitstream into
  discrete left/right sample words that are easy to process, while a
  parallel-in/serial-out (PISO) stage repacks processed samples back into
  the serial format the I2S transmit path expects
- **Backpressure-aware streaming (AXI-Stream-style)** — audio data moves
  through the pipeline using valid/ready handshaking at every stage, so
  downstream processing logic can apply backpressure and the pipeline
  won't drop or corrupt samples if a stage isn't ready yet

### How it works

A PLL takes the board's 12MHz input clock and multiplies/divides it into a
clock suitable for driving the audio codec, since the audio interface needs
timing that doesn't correspond directly to any clock the board provides out
of the box. All downstream logic, including the reset synchronizer and the
I2S interface itself, runs off this generated clock.

Incoming audio arrives as a serial I2S stream — a continuous bitstream
synchronized to a main clock, a left/right channel-select clock, and a bit
clock. A SIPO block listens to that stream and reconstructs each channel's
samples into parallel words, presenting them alongside a valid signal that
downstream logic can use to know exactly when a fresh sample is ready.

Those parallel left/right samples are exposed as the point where custom
audio processing would normally happen — the design accepts incoming
samples and passes them through to the output path, providing valid/ready
handshaking in both directions so a processing stage could be inserted
without changing how the interface behaves.

Outgoing samples are handed to a PISO block, which does the reverse
conversion: taking parallel left/right words and serializing them back into
the I2S bitstream format expected by the output codec, respecting the
transmit path's own ready/valid handshake so samples are only sent when the
output side is actually prepared to receive them. The result is a
continuous, glitch-free round trip from analog-adjacent serial audio in, to
parallel samples, back to serial audio out — the scaffolding needed to
build real-time DSP effects directly in hardware.
