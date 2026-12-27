# 上游来源与改动说明

## 官方源码

- 项目：Node.js
- 版本：**v24.24.0**
- 源码：https://nodejs.org/dist/v24.24.0/node-v24.24.0.tar.gz
- SHA256：`df65a3fd8b2fb1a1b17f6d5dcc20c17345f702794784f41f1ca531273c893180`
- 许可证：MIT；官方完整许可证文本随运行时 tarball 打包为 `LICENSE`，仓库根目录 `LICENSE` 为本仓库脚本与补丁的 MIT 许可证

## Android 移动端补丁基线

- 原项目：https://github.com/nodejs-mobile/nodejs-mobile
- 24.x 分支基线：https://github.com/capawesome-team/nodejs-mobile（分支 `v24.x`）
  - 基线 commit：`2df1e2c32e0b88c7795155577fae13945d4da1ac`
  - 该分支内容：Node.js 24.5.0 官方源码 + nodejs-mobile Android/iOS 补丁
- 相关上游讨论：
  - https://github.com/nodejs-mobile/nodejs-mobile/pull/151
  - https://github.com/nodejs-mobile/nodejs-mobile/issues/133
  - https://github.com/nodejs-mobile/nodejs-mobile/issues/152
- 16 KB page size 链接参数与对齐检查参考：nodejs-mobile 官方 `release18-20-4+16kb-fix` 及 capawesome 构建工作流。

## 本仓库的改动

`patches/nodejs-mobile-node24.24.0.patch`（仓库中以 `patches/nodejs-mobile-node24.24.0.patch.b64` 的 gzip + base64 形式存储，构建时解码）将上述 `v24.x` 移动端改动迁移到 **Node.js 24.24.0**，并针对 24.24.0 做了以下调整：

- 保留 24.24.0 `common.gypi` 的 `v8_embedder_string` 版本值，不套用 24.5.0 的值。
- 跳过 24.24.0 已自带的重复修复（`deps/ngtcp2/ngtcp2.gyp` 的 Android `HAVE_UNISTD_H`、`node.gyp` 的 Android 共享库 cctest / snapshot stub 条件）；未强行套用 iOS 专属 hunk。
- 将 `NODE_VERSIONS_KEY_MOBILE` 插入 24.24.0 的 `src/node_metadata.h` 版本元数据表。
- `tools/gyp/pylib/gyp/generator/ninja.py` 仅保留按 toolset 区分 `SHARED_INTERMEDIATE_DIR` 的关键修复。
- `android_configure.py` 的 ICU 模式改为读取 `NODE_INTL` 环境变量（`none` / `small-icu` / `full-icu`，默认 `none`），以贴近旧 Node 18.20.4 移动端无 ICU 基线并控制产物体积。
- `src/node_mobile_version.h` 更新为 `24.24.0`。
- 保留 `common.gypi` 中 Android 16 KB 页对齐链接参数 `-Wl,-z,max-page-size=16384`。
- 补丁文件共 35 个 diff 段，已在官方 Node 24.24.0 原始源码树上通过 `patch -p1 --dry-run` 验证。

## 与上游的关系

本仓库是构建与分发仓库，不是 nodejs-mobile 的官方分支，也不代表 Node.js 项目或 nodejs-mobile 项目认可。补丁中的原始移动端逻辑版权归 nodejs-mobile / capawesome 及 Node.js 贡献者所有，按 MIT 许可使用。