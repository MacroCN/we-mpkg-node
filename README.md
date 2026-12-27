# we-mpkg-node

Android `libnode.so` 运行时构建与发布仓库，供 [MacroCN/we-mpkg-rs](https://github.com/MacroCN/we-mpkg-rs) 的内嵌 Node 服务使用。本仓库只包含构建脚本、移动端补丁和发布产物，不包含应用代码。

## 运行时规格

| 项目 | 值 |
| --- | --- |
| Node.js | **24.24.0**（官方源码 tarball，校验 SHA256） |
| 移动端补丁 | nodejs-mobile / capawesome `v24.x` 补丁迁移到 24.24.0，见 `patches/nodejs-mobile-node24.24.0.patch.b64`（gzip + base64 存储，构建时解码为 `patches/nodejs-mobile-node24.24.0.patch`） |
| ABI | `arm64-v8a`、`armeabi-v7a` |
| Android API | 24（minSdk 24） |
| NDK | r28c（GitHub Actions `nttld/setup-ndk@v1`） |
| ICU | 默认 `none`（可用 `workflow_dispatch` 切换为 `small-icu` / `full-icu`） |
| 页对齐 | arm64-v8a 的 `PT_LOAD` 段对齐 ≥ 16 KB（Android 15+ 16 KB page size）；armeabi-v7a ≥ 4 KB |
| C++ 运行库 | 随包提供 NDK 同源的 `libc++_shared.so` |

## 产物布局

每个 ABI 的 tarball（如 `node-v24.24.0-wempkg.1-android-arm64-v8a.tar.gz`）解压后：

```
arm64-v8a/
  libnode.so
  libc++_shared.so
include/node/**
BUILDINFO.json
LICENSE
NOTICE.md
```

发布页同时提供 `runtime-manifest.json`（版本、ABI、各文件 SHA256/大小、源码与补丁哈希）和 `SHA256SUMS`。

## 构建

由 `.github/workflows/build-runtime.yml` 在 `ubuntu-24.04` 上执行：

- 推送到 `main` 或 PR：编译并上传 workflow artifacts，不发布 Release。
- 推送 `node-v*` tag：编译、校验、生成清单并创建 GitHub Release。

本地复现：

```bash
curl -fLO https://nodejs.org/dist/v24.24.0/node-v24.24.0.tar.gz
echo "df65a3fd8b2fb1a1b17f6d5dcc20c17345f702794784f41f1ca531273c893180  node-v24.24.0.tar.gz" | sha256sum -c -
tar -xzf node-v24.24.0.tar.gz
cd node-v24.24.0
base64 -d ../patches/nodejs-mobile-node24.24.0.patch.b64 | gzip -dc > /tmp/nodejs-mobile-node24.24.0.patch
patch -p1 < /tmp/nodejs-mobile-node24.24.0.patch
../tools/build-android.sh "$PWD" "$ANDROID_NDK_HOME" arm64
../tools/verify-libnode.sh out_android/package/libnode.so arm64-v8a 24.24.0
```

## 升级 Node.js

1. 下载新的官方 tarball，更新 workflow 中的 `NODE_VERSION` / `NODE_TARBALL_SHA256`。
2. 在干净的官方源码上 `patch -p1 --dry-run` 验证 `patches/` 中的补丁；如有冲突，先重新生成补丁。
3. 推送 `main` 验证编译与校验，再推 `node-v<version>-wempkg.1` tag 发布。
4. 在 `we-mpkg-rs` 更新运行时锁定文件中的 release tag、ABI asset 和 SHA256。

## 许可

Node.js 及本仓库补丁均以 MIT 许可发布；上游来源与修改范围见 `UPSTREAM.md` 和 `NOTICE.md`。每个运行时 tarball 中的 `LICENSE` 为官方 Node.js 源码包原样附带的完整许可证文本，仓库根目录的 `LICENSE` 为本仓库脚本与补丁的 MIT 许可证。
