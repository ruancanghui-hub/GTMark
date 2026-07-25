# Qing Water / 轻补水 — 法律文档

本目录用于托管 **App Store / Google Play 所需的隐私政策与用户协议**，可发布到 GitHub Pages。

## 文件说明

| 文件 | 用途 |
|------|------|
| [privacy-zh.md](./privacy-zh.md) | 隐私政策（中文）— **App Store Connect 隐私政策 URL 推荐指向此页** |
| [privacy-en.md](./privacy-en.md) | Privacy Policy (English) |
| [terms-zh.md](./terms-zh.md) | 用户协议（中文） |
| [terms-en.md](./terms-en.md) | Terms of Service (English) |

## GitHub Pages 发布步骤

1. 将本仓库推送到 GitHub（或仅将 `docs/legal/` 放入 Pages 源目录）。
2. 在仓库 **Settings → Pages** 中：
   - **Source**：Deploy from a branch
   - **Branch**：`main` / `master`，文件夹选 `/docs` 或 `/docs/legal`（按你的仓库结构）
3. 若使用 `docs/legal` 作为根目录，建议将本 `README.md` 重命名为 `index.md`，或配置 Jekyll `permalink`。

### 推荐对外 URL（已托管）

仓库：[ruancanghui-hub/QingWater](https://github.com/ruancanghui-hub/QingWater)  
站点源码：`docs/QingWater-pages/`

| 用途 | URL |
|------|-----|
| Support | https://ruancanghui-hub.github.io/QingWater/ |
| 隐私政策（中文） | https://ruancanghui-hub.github.io/QingWater/privacy-zh.html |
| Privacy (EN) | https://ruancanghui-hub.github.io/QingWater/privacy-en.html |
| 用户协议 | https://ruancanghui-hub.github.io/QingWater/terms-zh.html |

**App Store Connect** 的 Privacy Policy URL 请填写中文隐私政策页面。

首次部署后请在仓库 **Settings → Pages → Source: Deploy from a branch → `main` / `/ (root)`** 开启 Pages（若尚未开启）。

## 应用内同步

同内容副本位于 `assets/legal/`，供 App 内「我的 → 隐私政策 / 用户协议」展示。更新法律文案时请 **同时修改** `docs/legal/` 与 `assets/legal/` 两套文件。

## 联系

隐私相关问题：**ruancanghui@163.com**

---

**Qing Water · 轻补水 · 饮水追踪 · 健康习惯**
