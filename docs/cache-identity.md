# Prompt cache compatibility

Zero binds each saved Qwen4 prompt cache to the files that supplied its
state. Restarting with unchanged files and settings allows reuse. Replacing
a model or engram with a different file of exactly the same size invalidates
the old checkpoints. Moving or copying identical files may also cause a cold
start. The cache key changed in layout version 5, so expect a cold first
request when upgrading from an earlier version.

Normal batched NVFP4 decoding now uses layout 7 for both resident and
streamed experts. An older streamed checkpoint using layout 5 will miss
on the first request. The server rebuilds it with packed arithmetic.

The [source check](../src/runner/identity.cpp) reads the device, inode, size,
modification time and status change time, including nanoseconds. It uses
the open GGUF and engram file descriptors so a path replacement cannot
redirect the check to a different file. With DFlash2, it also checks
`model.safetensors` and the optional `config.json` in the draft directory.

The [state key](../src/runner/state.cpp) also covers the context capacity,
cache layout, model geometry, MTP mode, ordered tap layers and DFlash2 exact
tail setting. Zero checks the source metadata before and after loading the
model and again when reading or writing persisted checkpoints. A cache from
another configuration is a miss. If the source metadata changes while the
model is loaded, cache access reports an error. Restart Zero after updating
model files.

The key is a fast local compatibility check. It avoids reading tens of
gigabytes of weights on startup and provides no cryptographic authentication.
Use a private cache location. Checkpoints include prompt tokens and model
state, and only trusted processes should be able to write them.
