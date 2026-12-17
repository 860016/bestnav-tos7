# BestNav — TerraMaster TOS 7 应用

一个自托管的 NAS 导航首页 / 多壳 UI 应用，支持服务监控、热榜、硬件信息、文件管理与内网穿透等功能。
本仓库是 BestNav 在 **TerraMaster TOS 7 开发者平台** 的发布源：平台只从本仓库的 **Release 附件** 拉取安装包。

- 应用 ID（app id）：`bestnav`
- 版本：`2.5.0`
- 架构：`x86_64`（amd64）—— arm64 版本见下方"多架构说明"
- 类型：Docker
- WebUI 端口：`10788`
- 镜像：`winchtester/bestnav:2.5.0`（Docker Hub，固定版本）

## 安装

在 TOS 7 应用中心搜索 "BestNav" 安装即可。安装后访问 `http://<你的TNAS-IP>:10788`。

首次打开需完成管理员账号初始化（当前没有任何账号，先到先得）。数据保存在 `/Volume1/DockerAppData/bestnav/data`，升级不会丢失。

## 功能

- 多套导航壳（classic / bento / magazine / mist / mdesktop / aurora）
- 服务状态监控与拓扑视图
- 微博 / 抖音 / 百度 / 头条热榜聚合
- 硬件信息与 SMART 硬盘健康（*）
- 网盘挂载与互传（*）
- Pro 功能（需单独激活）

> (*) 为在 TOS 合规基线中受限的功能：为通过安全审核，本包刻意未挂载 `/proc`、`/sys`、硬盘设备与 `docker.sock`，因此 SMART 硬盘健康与容器管理在 TOS 版中不可用。其余功能正常。

## 隐私与数据

- 所有数据本地存储，不上传第三方。
- 应用不申请特权模式，容器以非 root（uid 1000）运行，`cap_drop: ALL`、`no-new-privileges`。
- 无跨应用私有接口调用，无运行时用户上传可执行代码。

## 开发者 / 验证

本地可用 Docker 验证（无需实体 NAS）：

```bash
bash test-docker.sh     # 用包内同镜像 + TOS 同等安全配置，验证启动/WebUI/API/包结构
```

TOS 专有的"打开按钮"（x-app-meta）与 `/Volume1` 卷路径行为需在真机验证。

## 多架构说明

TOS 7 开发者平台要求 **arm64 与 x86_64 分开提交、分别审核**：

- 当前 Release `v2.5.0` 的 `bestnav.tar.gz` 为 **x86_64**，config.ini 中 `platform: "x86_64"`。
- arm64 版本需单独构建一个包（config.ini 中 `platform: "arm64"`、镜像指向 arm64 版本），另建 Release、另提交版本。
- 同一开发者账号下两个架构均审核通过后，符合奖励计划条件可领取双架构奖励（详见官方奖励公告）。

## 许可证

 BestNav 为独立开发的原创应用。第三方开源组件（如有）已在源码中标注来源与许可证。

## 支持

- 官方文档：<https://nav.bestu.top/docs/install>
- 问题反馈：通过应用中心内的反馈入口或开发者平台工单。
