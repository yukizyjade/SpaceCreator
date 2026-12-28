# 空间造物局（SpaceCreator）

鸿蒙 HarmonyOS 综合应用开发期末大作业，主题二：交互式空间布置与方案编辑 App。

## 功能
- 2 种空间底图：宿舍卧室、活动展位。
- 6 种物件：双人沙发、书桌、单人床、书架、绿植、落地灯。
- 画布编辑：添加、选中、单指拖动、放大/缩小、旋转、删除；撤销/重做。
- 边界钳制：物件拖出画布时自动钳制回画布内；物件重叠时给出提示。
- 方案管理：多份方案命名保存、列表预览、重新打开继续编辑。
- 数据持久化：方案列表通过 Preferences 落盘，重启应用后可恢复。
- 单元测试：7 条 Hypium 用例，覆盖正常、边界、异常。

## 开发环境
- DevEco Studio 5.0.13
- HarmonyOS SDK API 17（5.0.5）
- ArkTS / ArkUI，Stage 模型

## 目录结构
- `entry/src/main/ets/common/Models.ets`：数据模型与画布常量。
- `entry/src/main/ets/common/Catalog.ets`：物件品类与底图目录。
- `entry/src/main/ets/common/Editor.ets`：编辑引擎（增删改、缩放旋转、撤销重做、边界钳制、重叠检测、方案校验）。
- `entry/src/main/ets/common/PlanStore.ets`：Preferences 持久化。
- `entry/src/main/ets/pages/Index.ets`：页面与交互。
- `entry/src/ohosTest/ets/test/Editor.test.ets`：单元测试。

## 运行方式
1. 用 DevEco Studio 打开本工程，等待同步完成。
2. 连接手机/模拟器，运行 entry 模块。
3. 单元测试：在 ohosTest 目录运行 Editor.test.ets。

## 运行截图

| 截图 | 说明 |
| --- | --- |
| ![编辑器布局与选中](docs/screenshots/01-editor-layout.png) | 编辑器主界面，方案命名与 6 件物件布局，点击物件即可选中 |
| ![物件重叠提示](docs/screenshots/02-overlap-warning.png) | 物件位置重叠时，提示条标出与当前物件发生重叠的物件名 |
| ![展位底图切换](docs/screenshots/03-background-booth.png) | 同一方案切换为活动展位底图，物件布局保持不变 |
| ![保存后的方案列表](docs/screenshots/04-plan-list.png) | 首页方案列表，显示方案名与物件数，可打开或删除 |
| ![退出重启后恢复](docs/screenshots/05-restart-restore.png) | 退出应用重新进入，方案位置与样式完整恢复 |
| ![空物件列表提示](docs/screenshots/06-empty-items-warning.png) | 未摆放任何物件直接保存时，拦截并提示至少摆放一件物件 |
| ![空方案名提示](docs/screenshots/07-empty-name-warning.png) | 方案名称留空直接保存时，拦截并提示方案名称不能为空 |

## 演示录屏
完整操作流程录屏：新建方案 → 添加物件 → 拖动/缩放/旋转 → 重叠提示 → 保存 → 退出重启恢复。

- [演示录屏 demo.mp4](docs/videos/demo.mp4)（仓库内点击文件可直接在 GitHub 页面播放）

## 作者
张玉（20230313149），独立完成。
