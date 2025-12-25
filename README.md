# @weiwei/ui

[![License](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](LICENSE)
[![OpenHarmony](https://img.shields.io/badge/OpenHarmony-API%209%2B-green.svg)](https://gitee.com/openharmony)

**@weiwei/ui** 是一个专为 HarmonyOS/OpenHarmony 应用开发打造的通用 UI 组件库。它提供了一套简洁、美观且易于集成的界面元素，旨在帮助开发者快速构建一致的高质量用户界面，减少重复造轮子。

## ✨ 特性

- **开箱即用**: 提供卡片、图表、对话框等高频 UI 组件。
- **高度定制**: 支持丰富的属性配置，满足不同业务场景的视觉需求。
- **TypeScript**: 全面支持 TypeScript，提供完善的类型定义。
- **轻量级**: 基于原生 ArkUI 封装，无多余依赖，性能优异。

## 📦 安装

推荐使用 `ohpm` 包管理器进行安装：

在项目根目录或模块目录下执行安装命令：

```bash
ohpm install @weiwei/ui
```

或者在 `oh-package.json5` 配置文件中添加依赖：

```json
{
  "dependencies": {
    "@weiwei/ui": "^1.0.0"
  }
}
```

## 🔨 快速上手

### 1. 引入组件

在你的 ArkTS 文件中导入需要的组件：

```typescript
import { CommonCard, CommonLineChart, CommonConfirmDialog } from '@weiwei/ui';
```

### 2. 使用卡片组件 (CommonCard)

通用容器组件，自带圆角、阴影和边框，支持自定义背景色。

```typescript
@Entry
@Component
struct MyPage {
  build() {
    Column() {
      CommonCard({ 
        paddingSize: 16, 
        radius: 12,
        bgColor: '#FFFFFF' 
      }) {
        // 卡片内容区域
        Column({ space: 10 }) {
          Text('卡片标题').fontSize(18).fontWeight(FontWeight.Bold)
          Text('这里是卡片的主体内容...').fontSize(14).fontColor(Color.Gray)
        }
      }
    }
    .padding(20)
    .backgroundColor('#F5F5F5')
  }
}
```

### 3. 使用折线图 (CommonLineChart)

基于 Canvas 实现的轻量级折线图，支持自定义颜色和渐变填充。

```typescript
@Entry
@Component
struct ChartPage {
  build() {
    Column() {
      CommonLineChart({
        data: [120, 200, 150, 80, 70, 110, 130], // Y轴数值
        labels: ['周一', '周二', '周三', '周四', '周五', '周六', '周日'], // X轴标签
        chartHeight: 250,
        lineColor: '#409EFF',
        gradientStartColor: 'rgba(64, 158, 255, 0.4)',
        gradientEndColor: 'rgba(64, 158, 255, 0.0)'
      })
    }
    .padding(16)
  }
}
```

### 4. 使用确认弹窗 (CommonConfirmDialog)

标准化的二次确认弹窗，通常配合 `CustomDialogController` 使用。

```typescript
@Entry
@Component
struct DialogPage {
  // 定义弹窗控制器
  dialogController: CustomDialogController = new CustomDialogController({
    builder: CommonConfirmDialog({
      title: '删除警告',
      message: '您确定要彻底删除这条数据吗？此操作无法撤销。',
      confirmColor: '#FF4D4F', // 危险操作建议使用红色
      onConfirm: () => {
        console.info('用户点击了确认删除');
      },
      onCancel: () => {
        console.info('用户点击了取消');
      }
    }),
    autoCancel: true,
    alignment: DialogAlignment.Center
  })

  build() {
    Button('删除数据')
      .onClick(() => {
        this.dialogController.open()
      })
  }
}
```

## 📚 组件列表

| 组件名 | 描述 | 关键属性 |
| :--- | :--- | :--- |
| **CommonCard** | 通用卡片容器 | `paddingSize`, `radius`, `bgColor`, `shadowColor` |
| **CommonLineChart** | 折线图组件 | `data`, `labels`, `chartHeight`, `lineColor` |
| **CommonConfirmDialog** | 确认对话框 | `title`, `message`, `confirmText`, `onConfirm` |
| **CommonDataBackup** | 数据备份面板 | `exportFileName`, `onImportData`, `onProvideExportData` |
| **CommonTabBar** | 底部标签栏构建器 | `title`, `icon`, `selectedIcon` |

## 📅 版本与变更

详细变更历史请查看 [CHANGELOG.md](./CHANGELOG.md)。

## 🤝 贡献

我们非常欢迎社区贡献！如果您发现 Bug 或有新功能建议，请提交 Issue。

1. Fork 本仓库
2. 新建分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送分支 (`git push origin feature/AmazingFeature`)
5. 提交 Pull Request

## 📄 许可证

本项目遵循 [Apache-2.0](LICENSE) 开源协议。

Copyright 2025 Weiwei
