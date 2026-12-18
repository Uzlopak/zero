# Native image decoder fixtures

The files use original pixels and require no codec tools at test time.

- `rgb-pattern.png` contains the pair `(10,20,30)` and `(40,50,60)` used
  in llama.cpp's mtmd image test. It was independently encoded with Pillow.
  `alpha-pattern.png` holds RGB `(200,100,50)` at alpha 0, 128 and 255 to
  check the raw RGB values mtmd reads before it discards alpha.
  The animated PNG contains two frames and checks the still-image restriction.
- The baseline and progressive grayscale JPEGs use two flat 8×8 blocks
  at intensities 32 and 224. The progressive file has EXIF orientation 6.
  Both decode in stored pixel order.
- The single-frame and two-frame GIFs share a red and blue first frame.
  The two-frame image swaps the right pixel after 500 ms without a loop
  extension. The offset GIF places just one blue pixel at `(1,1)` on a
  transparent 3×3 canvas. The interlaced GIF uses alternating red and blue rows to check row order.
- The still WebP files cover opaque lossless RGB, straight lossless RGBA
  and lossy gray with and without alpha. The animated WebP has two distinct frames.

The optional newspaper test takes llama.cpp's `tools/mtmd/test-1.jpeg` at
revision `191ce2bbe06fb680b0a962145f38b15ccb3e9212`. The 640×488 packed RGB
output from mtmd's alpha.12 Wuffs adapter has FNV-1a-64 fingerprint
`db06614c871c8079`.
