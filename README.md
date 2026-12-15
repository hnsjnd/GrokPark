# GrokPark

手机端成人内容聚合客户端（安卓优先）。

- **Grok 账号登录**：使用设备码（Device Code）流程，与 Mika 类似，无需手动填 API Key
- **抖音式视频流**：垂直滑动、自动播放
- **分类推荐**
- 现代化深色 UI

## 登录说明

使用 xAI 官方 CLI 公开的 client_id 进行 Device Code 登录：
- Client ID: `b1a00492-073a-47ea-816f-4c329264a828`
- Scope: `openid profile email offline_access grok-cli:access api:access`
- 验证页：`https://auth.x.ai` / `https://accounts.x.ai`

**注意**：这不是 xAI 官方为本应用注册的客户端，存在账号被限制的风险。仅供个人测试使用。

## 构建

```bash
flutter pub get
flutter run
```

目标平台：Android 7.0+（arm64-v8a 优先）

## 当前状态

- 登录页（设备码）
- 首页分类
- 垂直视频流骨架（暂用示例数据）
- 深色现代 UI

后续会接入真实视频源插件与推荐逻辑。
