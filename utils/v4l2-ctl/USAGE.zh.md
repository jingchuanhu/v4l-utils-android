# v4l2-ctl 快速使用教程（简体中文）

简短目标：帮助你快速用 `v4l2-ctl` 列出设备、查看/修改控件、列出/尝试格式，以及进行基本的流抓取/测试。

先决条件
- 已正确构建或安装 `v4l2-ctl`（可通过 `meson build/ && ninja -C build/` 构建）。
- 运行需要访问 `/dev/video*`，通常需要合适的权限（root 或调整 udev 规则）。

常见命令示例与解释

1) 列出系统上的视频设备及其关联的设备节点

```bash
# 列出所有已识别的视频设备
v4l2-ctl --list-devices

# 或指定设备节点查看详细信息
v4l2-ctl -d /dev/video0 --all
```

说明：`--list-devices` 会把驱动名和对应的 `/dev/video*` 节点显示出来；`--all` 给出更完整的信息（驱动、capabilities、格式等）。

2) 列出可用的视频像素格式和扩展信息

```bash
# 列出设备支持的像素格式（扩展）
v4l2-ctl -d /dev/video0 --list-formats-ext
```

说明：该命令会列出每个像素格式下支持的帧尺寸和帧率列表。

3) 列出并读写控件（brightness、contrast 等）

```bash
# 列出所有控件及其当前值
v4l2-ctl -d /dev/video0 --list-ctrls

# 获取单个控件的值
v4l2-ctl -d /dev/video0 --get-ctrl=brightness

# 设置控件的值
v4l2-ctl -d /dev/video0 --set-ctrl=brightness=128
```

说明：有些控件只能以特权（root）方式设置，或受驱动限制。

4) 列出并设置输入/输出、标准（PAL/NTSC）、调谐等

```bash
# 列出输入与输出
v4l2-ctl -d /dev/video0 --list-inputs

# 切换输入
v4l2-ctl -d /dev/video0 --set-input=1

# 列出视频标准
v4l2-ctl -d /dev/video0 --list-standards

# 设置视频标准
v4l2-ctl -d /dev/video0 --set-standard=PAL
```

5) 简单抓取（stream）示例

```bash
# 使用 mmap 抓取 3 帧并保存到文件（raw）
v4l2-ctl -d /dev/video0 --stream-mmap=3 --stream-count=3 --stream-to=frame.raw
```

说明：抓取到的是设备原始帧（取决于格式，可能需要后续转换）。`--stream-mmap`/`--stream-user`/`--stream-dmabuf` 用于选择不同缓冲方式。

6) 子设备（subdev）与媒体拓扑

```bash
# 列出子设备相关格式或媒体信息
v4l2-ctl --device=/dev/v4l-subdev0 --list-formats
media-ctl -p   # media controller 拓扑查看（来自 media-ctl 工具）
```

权限与常见问题
- 如果你看到 "permission denied"，请用 root 运行或修改 udev 规则来允许当前用户访问 `/dev/video*`。
- 如果 ioctl 返回错误，可能是驱动不支持该功能或内核/驱动版本不匹配。
- 在交叉/嵌入式环境构建时，缺少依赖（如 Qt、SDL）会导致部分工具不可用，但 `v4l2-ctl` 本身依赖较少。

调试建议
- 使用 `-v` / `--verbose` （如果当前二进制支持）查看更详细信息。
- 使用 `v4l2-ctl --list-formats-ext` + `--all` 来获取最全面的设备能力视图。

更多示例
- 列出控件菜单（如果控件是枚举类型）：
  - `v4l2-ctl -d /dev/video0 --list-ctrls-menus`
- 尝试设置（不提交）格式/缓冲：可以使用 `try-` 前缀的命令（例如 `--try-format`），注意这些命令并非所有内核/驱动都支持。

参考
- 本教程为常用命令速查，完整帮助请参阅 `v4l2-ctl --help` 或源码中的文档页（`v4l2-ctl.1`）。
