# projects/ · 源码与设计文件

中期项目（ESP32-C3 触摸屏主控板）的固件源码。两个 PlatformIO 工程：

```
projects/
├─ esp32c3-display-128/     SPI 点屏 + I2C 触摸手势 → 滑动切换四张图
│  ├─ platformio.ini        espressif32@5.3.0 / arduino / esp32-c3-devkitm-1
│  ├─ src/main.cpp          主程序
│  ├─ include/              四张测试图（jpg）+ 图片转换参数说明
│  ├─ lib/CST816S/          触摸库（MIT，第三方）
│  ├─ lib/TFT_eSPI/User_Setup.h   只保留引脚配置，这是最关键的改动
│  └─ 引脚说明.xlsx          屏幕 FPC 14 脚定义
└─ esp32c3-wifi-test/       WiFi 扫描 + 连接测试
   ├─ platformio.ini
   └─ src/main.cpp
```

## 为什么没有全部入库

- `.pio/`：PlatformIO 的编译产物（52 MB），按惯例不入库；
- `lib/TFT_eSPI/` 的其余文件：第三方库（300+ 文件、约 2 MB），
  用 `lib_deps` 或 Arduino 库管理器装回即可，**只有 `User_Setup.h` 是改过的，必须保留**；
- `include/pic_1..4.h`：四张图转成的 RGB565 常量数组（2.1 MB），体积大，
  需要时用 `图片转换参数设置.JPG` 里的参数重新生成。

## 关于凭据

`esp32c3-wifi-test/src/main.cpp` 里原本**硬编码了真实的 WiFi SSID 和密码**，
提交到公开仓库前已替换成占位符 `YOUR_WIFI_SSID` / `YOUR_WIFI_PASSWORD`。

本地的完整原版在 `D:\BaiduNetdiskDownload\源码\` 下，不受影响。
以后请把这类信息放进 `.gitignore` 的 `secrets.h`，或写进 NVS（Arduino 的 `Preferences`）。

## 怎么编译

```bash
cd esp32c3-display-128
pio run                 # 编译
pio run -t upload       # 烧录（需先装好 espressif32@5.3.0 平台）
pio device monitor      # 串口 115200
```
