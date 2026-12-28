// entry/src/main/ets/pages/Index.ets
// 空间造物局主页面：方案列表 + 画布编辑（添加/选中/拖动/缩放/旋转/删除/撤销重做/持久化）

import { promptAction } from '@kit.ArkUI';
import common from '@ohos.app.ability.common';
import { Plan, PlacedItem, ItemKind, CANVAS_WIDTH, CANVAS_HEIGHT } from '../common/Models';
import { ITEM_KINDS, BACKGROUNDS, findBackground, Background } from '../common/Catalog';
import { Editor, validatePlan } from '../common/Editor';
import { PlanStore } from '../common/PlanStore';

@Entry
@Component
struct Index {
  @State plans: Plan[] = [];
  @State editing: boolean = false;
  @State items: PlacedItem[] = [];
  @State selectedId: string | undefined = undefined;
  @State planName: string = '';
  @State backgroundId: string = 'dorm';
  @State currentPlanId: string = '';
  @State message: string = '';
  @State busy: boolean = false;
  @State canUndo: boolean = false;
  @State canRedo: boolean = false;
  @State viewW: number = CANVAS_WIDTH;
  @State viewH: number = CANVAS_HEIGHT;

  private editor: Editor = new Editor();
  private store: PlanStore = new PlanStore();
  private dragStartX: number = 0;
  private dragStartY: number = 0;

  async aboutToAppear(): Promise<void> {
    try {
      const context = getContext(this) as common.UIAbilityContext;
      await this.store.init(context);
      this.plans = await this.store.loadPlans();
    } catch (err) {
      this.message = '本地方案读取失败，已按空白方案开始。';
    }
  }

  private sync(): void {
    this.items = this.editor.getItemList();
    this.selectedId = this.editor.selectedIdValue;
    this.canUndo = this.editor.canUndo();
    this.canRedo = this.editor.canRedo();
  }

  private refreshConflict(): void {
    if (this.selectedId === undefined) {
      this.message = '';
      return;
    }
    const overlaps: PlacedItem[] = this.editor.overlapWith(this.selectedId);
    if (overlaps.length > 0) {
      const names: string = overlaps.map((o: PlacedItem): string => o.name).join('、');
      this.message = `提示：与 ${names} 存在重叠，请调整位置。`;
    } else {
      this.message = '';
    }
  }

  private openNew(): void {
    this.editor = new Editor();
    this.editor.setBounds(this.viewW, this.viewH);
    this.backgroundId = 'dorm';
    this.planName = '';
    this.currentPlanId = '';
    this.editing = true;
    this.message = '';
    this.sync();
  }

  private openPlan(plan: Plan): void {
    this.editor.loadPlan(plan);
    this.editor.setBounds(this.viewW, this.viewH);
    this.planName = plan.name;
    this.backgroundId = plan.backgroundId;
    this.currentPlanId = plan.id;
    this.editing = true;
    this.message = '';
    this.sync();
  }

  private addKind(kind: ItemKind): void {
    if (this.busy) {
      return;
    }
    this.editor.add(kind);
    this.sync();
    this.refreshConflict();
  }

  private onItemTap(item: PlacedItem): void {
    this.editor.select(item.id);
    this.sync();
    this.refreshConflict();
  }

  private onPanStart(item: PlacedItem): void {
    this.editor.select(item.id);
    this.editor.startHistory();
    const cur: PlacedItem | undefined = this.editor.getItemList().find((it: PlacedItem) => it.id === item.id);
    this.dragStartX = cur === undefined ? item.x : cur.x;
    this.dragStartY = cur === undefined ? item.y : cur.y;
    this.sync();
  }

  private onPanUpdate(item: PlacedItem, event: GestureEvent): void {
    this.editor.move(item.id, this.dragStartX + event.offsetX, this.dragStartY + event.offsetY);
    this.sync();
    this.refreshConflict();
  }

  private resizeSelected(factor: number): void {
    if (this.selectedId === undefined) {
      return;
    }
    this.editor.resize(this.selectedId, factor);
    this.sync();
    this.refreshConflict();
  }

  private rotateSelected(): void {
    if (this.selectedId === undefined) {
      return;
    }
    this.editor.rotate(this.selectedId, 15);
    this.sync();
  }

  private removeSelected(): void {
    if (this.selectedId === undefined) {
      return;
    }
    this.editor.remove(this.selectedId);
    this.sync();
    this.message = '';
  }

  private undo(): void {
    this.editor.undo();
    this.sync();
  }

  private redo(): void {
    this.editor.redo();
    this.sync();
  }

  private switchBackground(): void {
    const idx: number = BACKGROUNDS.findIndex((bg: Background) => bg.backgroundId === this.backgroundId);
    const next: Background = BACKGROUNDS[(idx + 1) % BACKGROUNDS.length];
    this.backgroundId = next.backgroundId;
  }

  private async savePlan(): Promise<void> {
    if (this.busy) {
      return;
    }
    const items: PlacedItem[] = this.editor.getItemList();
    const err: string | null = validatePlan(this.planName, items);
    if (err !== null) {
      promptAction.showToast({ message: err });
      return;
    }
    this.busy = true;
    try {
      const planId: string = this.currentPlanId.length > 0 ? this.currentPlanId : 'plan-' + Date.now();
      const plan: Plan = this.editor.toPlan(this.planName.trim(), this.backgroundId, planId);
      const next: Plan[] = this.plans.filter((p: Plan) => p.id !== planId);
      next.push(plan);
      this.plans = next;
      this.currentPlanId = planId;
      await this.store.savePlans(this.plans);
      promptAction.showToast({ message: '方案已保存，重启应用后可继续编辑。' });
    } catch (err) {
      promptAction.showToast({ message: '方案保存失败，请稍后重试。' });
    } finally {
      this.busy = false;
    }
  }

  private async deletePlan(planId: string): Promise<void> {
    const next: Plan[] = this.plans.filter((p: Plan) => p.id !== planId);
    this.plans = next;
    await this.store.savePlans(this.plans);
  }

  private itemKey(item: PlacedItem): string {
    return `${item.id}|${item.x}|${item.y}|${item.width}|${item.height}|${item.rotation}`;
  }

  @Builder
  private planRow(plan: Plan) {
    Row({ space: 8 }) {
      Text(plan.name).layoutWeight(1).fontSize(18).fontWeight(FontWeight.Bold).fontColor('#1F2937');
      Text(plan.items.length + '件物件').fontSize(14).fontColor('#6B7280');
      Button('打开').onClick(() => { this.openPlan(plan); });
      Button('删除').backgroundColor('#B91C1C').onClick(() => { this.deletePlan(plan.id); });
    }
    .width('100%').padding(10).backgroundColor('#FFFFFF').borderRadius(8);
  }

  build() {
    Scroll() {
      Column({ space: 12 }) {
        if (!this.editing) {
          Text('空间造物局').fontSize(28).fontWeight(FontWeight.Bold);
          Text('为宿舍、展位等空间摆放物件，保存可继续编辑的布置方案。').fontSize(15).fontColor('#374151');
          Button('新建方案').width('100%').onClick(() => { this.openNew(); });
          ForEach(this.plans, (plan: Plan) => {
            this.planRow(plan);
          }, (plan: Plan) => plan.id);
          if (this.plans.length === 0) {
            Text('还没有已保存的方案，点击「新建方案」开始布置。').fontSize(14).fontColor('#6B7280');
          }
        } else {
          // 方案名称行（单独一行，白底大字，方便看清命名）
          Row({ space: 10 }) {
            Text('方案名称').fontSize(16).fontWeight(FontWeight.Bold).fontColor('#1F2937');
            TextInput({ text: this.planName, placeholder: '请输入方案名称（不超过20字）' })
              .layoutWeight(1).maxLength(20).fontSize(16).height(44)
              .backgroundColor('#FFFFFF')
              .borderRadius(8)
              .padding({ left: 10, right: 10 })
              .onChange((value: string) => { this.planName = value; });
          }.width('100%');

          // 顶部操作按钮行
          Row({ space: 8 }) {
            Button('返回').onClick(() => { this.editing = false; });
            Button('底图').onClick(() => { this.switchBackground(); });
            Button('撤销').enabled(this.canUndo).onClick(() => { this.undo(); });
            Button('重做').enabled(this.canRedo).onClick(() => { this.redo(); });
            Button('保存').onClick(() => { this.savePlan(); });
          }.width('100%');

          // 物件品类选择区
          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(ITEM_KINDS, (kind: ItemKind) => {
              Button(kind.icon + ' ' + kind.name)
                .fontSize(13)
                .margin({ top: 4, right: 4, bottom: 4, left: 4 })
                .onClick(() => { this.addKind(kind); });
            }, (kind: ItemKind) => kind.kindId);
          }.width('100%');

          // 画布
          Stack() {
            ForEach(this.items, (item: PlacedItem) => {
              Stack() {
                Text(item.icon).fontSize(28);
              }
              .width(item.width).height(item.height)
              .border({ width: this.selectedId === item.id ? 2 : 1, color: this.selectedId === item.id ? '#2563EB' : '#D1D5DB' })
              .backgroundColor('#FFFFFF')
              .position({ x: item.x, y: item.y })
              .rotate({ angle: item.rotation })
              .parallelGesture(
                TapGesture({ count: 1 })
                  .onAction(() => { this.onItemTap(item); })
              )
              .priorityGesture(
                PanGesture({ fingers: 1, direction: PanDirection.All })
                  .onActionStart(() => { this.onPanStart(item); })
                  .onActionUpdate((event: GestureEvent) => { this.onPanUpdate(item, event); })
              );
            }, (item: PlacedItem) => this.itemKey(item));
          }
          .width('100%').height(CANVAS_HEIGHT)
          .alignContent(Alignment.TopStart)
          .onAreaChange((old: Area, n: Area) => {
            this.viewW = n.width as number;
            this.viewH = n.height as number;
            this.editor.setBounds(this.viewW, this.viewH);
          })
          .backgroundColor(findBackground(this.backgroundId).color)
          .borderRadius(8)
          .clip(true);

          // 选中物件操作区
          Row({ space: 8 }) {
            Button('放大').enabled(this.selectedId !== undefined).onClick(() => { this.resizeSelected(0.1); });
            Button('缩小').enabled(this.selectedId !== undefined).onClick(() => { this.resizeSelected(-0.1); });
            Button('旋转').enabled(this.selectedId !== undefined).onClick(() => { this.rotateSelected(); });
            Button('删除').backgroundColor('#B91C1C').enabled(this.selectedId !== undefined)
              .onClick(() => { this.removeSelected(); });
          }.width('100%');

          if (this.message.length > 0) {
            Text(this.message).fontSize(14).fontColor('#B45309')
              .padding(10).width('100%').backgroundColor('#FEF3C7');
          }
          Text(`画布尺寸：${CANVAS_WIDTH} × ${CANVAS_HEIGHT}，当前物件 ${this.items.length} 件。`)
            .fontSize(13).fontColor('#6B7280');
        }
      }
      .padding(16).width('100%');
    }
    .width('100%').height('100%');
  }
}
