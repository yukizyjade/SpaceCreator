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

## 界面与录屏
- 编辑器布局、选中操作、重叠提示、底图切换、保存后列表与重启恢复界面见期末报告图 6.1～图 6.5。
- 完整操作流程另附真实录屏，覆盖新建方案、添加物件、拖动/缩放/旋转、重叠提示、保存与退出重启恢复。

## 作者
张玉（20230313149），独立完成。
