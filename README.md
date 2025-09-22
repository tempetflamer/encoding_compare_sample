# Compare H264, H265, Av1 encoding sample
This batch script allows you to extract a short sample from a video file, encode it into multiple codecs (H.264, H.265, and AV1), and estimate the full file size and encoding time. It is useful for testing encoding settings without processing the entire video.

## Features

- Extracts a sample from the middle of your video (default: 120 seconds).
- Supports H.264, H.265, and AV1 encoding with customizable CRF values.
- Offers different encoding modes: fast, medium, slow, veryslow.
- Estimates full file size based on the sample.
- Calculates encoding FPS, elapsed time, and percentage of original file size.
- Hides verbose encoder logs for clean output.

## Requirements

- Windows operating system.
- [FFmpeg](https://ffmpeg.org/) installed and available in your system PATH.

## Usage

```cmd
predict_videosize.bat "path\to\video.mp4"
```

## Optional parameters (customize inside the script):

- `SAMPLE_DURATION` – Duration of the sample in seconds (default: 120).
- `REF_CRF` – Reference CRF for H.264 encoding (H.265 and AV1 CRFs are derived automatically in the CRF mapping section).
- `MODE` – Encoding preset: fast, medium, slow, veryslow.

## Output

The script generates:
- Sample.mp4
- Sample encoded video (h264_test.mp4, h265_test.mp4, av1_test.mkv)
- Displays in console:

```cmd
=====================================
----------- Encoding H264 -----------
=====================================

  Sample size      : xx MB
  Estimated size   : xxx MB
  Average FPS      : xx
  Encode time      : 0h 0m 0s
  Estimated time   : 0h 0m 0s
  % Source file   : 00%
```

## Example

```cmd
====================================
======= Encoding comparison ========
------------------------------------
==== Mode=medium CRF="23|28|31" ====
====================================

=====================================
----------- Encoding H264 -----------
=====================================

  Sample size      : 66 MB
  Estimated size   : 528 MB
  Average FPS      : 43
  Encode time      : 0h 1m 23s
  Estimated time   : 0h 11m 4s
  % Source file   : 27%

=====================================
----------- Encoding H265 -----------
=====================================

  Sample size      : 24 MB
  Estimated size   : 192 MB
  Average FPS      : 19
  Encode time      : 0h 3m 3s
  Estimated time   : 0h 24m 24s
  % Source file   : 9%

=====================================
----------- Encoding AV1 -----------
=====================================

  Sample size      : 40 MB
  Estimated size   : 320 MB
  Average FPS      : 4
  Encode time      : 0h 12m 25s
  Estimated time   : 1h 39m 20s
  % Source file   : 16%

=====================================
```

