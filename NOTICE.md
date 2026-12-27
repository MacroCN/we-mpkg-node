# NOTICE

This repository builds and distributes a modified Android runtime of Node.js for `MacroCN/we-mpkg-rs`.

## Included third-party works

1. **Node.js v24.24.0**
   - Copyright Node.js contributors. All rights reserved.
   - License: MIT. The complete Node.js license text, including third-party notices, is copied verbatim from the official source tarball into each runtime archive as `LICENSE`.
   - Source: https://nodejs.org/dist/v24.24.0/node-v24.24.0.tar.gz

2. **nodejs-mobile Android/iOS patches**
   - Upstream: https://github.com/nodejs-mobile/nodejs-mobile
   - 24.x baseline: https://github.com/capawesome-team/nodejs-mobile, branch `v24.x`, commit `2df1e2c32e0b88c7795155577fae13945d4da1ac`
   - License: MIT. The patch also draws on the 16 KB page-size alignment work published in nodejs-mobile's `release18-20-4+16kb-fix`.

3. **Android NDK runtime library**
   - `libc++_shared.so` is redistributed unmodified from Android NDK r28c.
   - License: Apache-2.0 with LLVM exception (Android Open Source Project / LLVM).

## Modifications

Modifications to Node.js v24.24.0 are limited to the mobile runtime port; the complete diff against the official Node.js v24.24.0 source tree is `patches/nodejs-mobile-node24.24.0.patch`. It includes the nodejs-mobile port, Android 16 KB page alignment, configurable ICU mode for Android builds, and version metadata updates. See `UPSTREAM.md` for details.