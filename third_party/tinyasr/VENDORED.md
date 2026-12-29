Source: https://github.com/dkaraush/tinyasr
Commit: 39021c5372df3d311c9968583c60331e03ab097b
License: GPL-3.0-or-later (see LICENSE); this covers the model files too.

`assets/models/*.gzbin` are `models/{ku.tzf,silero_vad.onnx,tinypar.tpar}.gz` from the
same commit, renamed only. Update the source and the models together: the
library rejects model files made for another version.
