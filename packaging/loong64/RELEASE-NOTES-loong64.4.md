# dms — loong64 / Deepin 25 移植构建 `loong64.4`（预发布）

> 社区移植构建，**不是** `duxlabs-dev/dux-shell` 官方 release。

## 本版来源

- 上游：`duxlabs-dev/dux-shell` `master` @ `ee50dfb45d266006bda290f5ea33e1e579070514`（2026-12-15 12:37Z）
- fork master 已快进到同一提交。
- 移植分支：`port/loong64-deepin` @ `1c06a7f8`，由 `57be26ba` 合并上游 502 个提交而来；唯一冲突在 `distro/debian/dms-git/debian/rules`，按上游新的 `build-distro` 目标解决（原生 loong64 构建，产物 `core/bin/dms`）。
- QML 公共子模块 `dux-qml-common` @ `c38fe566`，已解引用进包，包内自包含。

## 构建与校验

- Go `1.27.3 linux/loong64`（官方 tarball，sha256 `90f4013bad9f641147dbaf847d57560a4f8df67b752d0bcda6309cb9f4d80282`）。
- `dms` / `duxinstall` 由源码重新编译，ELF `Machine: LoongArch`，已 strip；`dms version` 输出 `2.2~beta+loong64.4`。
- `quickshell` 仍为 `0.3.2`（Deepin 25 loong64 移植构建，`SCREENCOPY=ON`），与上版字节一致。
- QML 树取自合并后的源码，包内共 1978 个条目。
- `apt-get -s install` 模拟通过：从 `2.2~beta+loong64.3` 升级到 `2.2~beta+loong64.4`，依赖全部可解析。

## 产物

`dms_2.2-beta+loong64.4_loong64.deb` — 41,517,972 B

```text
eb557aecb3aa0ac71e0ee1106c4660d49581afa5d772b795ee573dd4d72ab803  dms_2.2-beta+loong64.4_loong64.deb
```

注：GitHub Release 会把资产名里的 `~` 静默改成 `.`，所以上传名用 `-`；包内 `Version` 仍是 `2.2~beta+loong64.4`。

## 安装

```sh
sudo dpkg -i dms_2.2-beta+loong64.4_loong64.deb
dms-user-setup                       # 每个桌面用户执行一次
# 在 ~/.config/scroll/config 加一行： exec /usr/bin/dms-session-hook
systemctl --user daemon-reload
```

会话 hook 会在下次登录时启动 `dms.service`；立即启动用 `systemctl --user start dms.service`。查看 hook 日志：`cat ~/.config/dux-shell-loong64/session-hook.log`。从 `loong64.3` 直接 `dpkg -i` 覆盖即可。

## 边界与已知问题

- 仅 loong64；amd64 / arm64 需各自架构重新编译。
- 需要带 layer-shell 的 Wayland 合成器（已在 Scroll 1.13 上验证旧版；本版未重新做完整登录链路验证）。
- Qt 6.8 运行时通过 `Depends` 声明，未内嵌。
- 上游 release 仍只提供 amd64/arm64 预编译二进制，`dms update` 在 loong64 上不适用。
- `postinst` 有意不写用户 HOME；`dms-user-setup` 和 compositor 配置两步仍需手动完成。
