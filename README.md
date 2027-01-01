# ORBIT · 让电脑状态卡片悬浮起来

一个原生 HTML、CSS 和 JavaScript 写成的 3D 电脑状态面板。居中的卡片显示细节，左右两侧保留其他指标。想看磁盘时，把它转到眼前，直接读剩余 GB。

## 先看效果

[下载 ZIP](https://github.com/Willhyliu/Orbit-Desktop/archive/refs/heads/main.zip) 并解压，双击本目录里的 `index.html`。标有 DEMO 的读数是固定示例。点击卡片、左右拖动或按方向键切换内存、磁盘、电池、系统负载和 CPU。无需安装依赖，也无需 API Key。

## 在 Mac 上显示本机数据

阅读 `Launch.command` 后，在这个目录的终端执行：

```bash
bash Launch.command
```

脚本在临时目录打开一份本地页面。保持终端开启，按 Ctrl+C 停止并清理临时文件。想单独检查一次采样，可以运行 `bash Launch.command --test`。不启动网络服务，不上传数据，不改动仓库内的示例文件。

## 读数与限制

- 约每 4 秒刷新。数据超过 12 秒未更新会显示暂停。缺失值显示为 —。桌面 Mac 可能没有电池。
- 内存按活跃、固定和压缩器占用的物理页估算，单位 GiB。与活动监视器的统计口径可能不同。
- 磁盘取 macOS 数据卷的可用容量，单位十进制 GB。系统负载是 1 分钟平均值，图表满刻度为 10。CPU 取两次 iostat 报告中的第二次。
- 这是只读可视化原型。实时模式依赖本机命令输出格式、权限及浏览器对本地脚本的支持。若仍显示 DEMO，请确认打开的是启动脚本新开的页面。

## 自己改

在 `index.html` 搜索 `rotateY` 和 `translate3d` 调整角度、前后距离。搜索 `@keyframes flow` 调整下扫光效，搜索 `colors=` 修改配色。开启系统的减少动态效果选项可关闭持续动画。

本项目使用 [MIT 许可证](LICENSE)。
