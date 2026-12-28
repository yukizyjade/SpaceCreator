// entry/src/main/ets/common/Editor.ets
// 画布编辑引擎：物件增删改、选择、缩放/旋转、撤销重做、边界与重叠校验（纯逻辑，可单测）

import { PlacedItem, ItemKind, Plan, CANVAS_WIDTH, CANVAS_HEIGHT } from './Models';

const MIN_SCALE: number = 0.6;
const MAX_SCALE: number = 1.8;
const SCALE_STEP: number = 0.1;
const ROTATE_STEP: number = 15;
const MAX_HISTORY: number = 30;

function cloneItem(it: PlacedItem): PlacedItem {
  return {
    id: it.id, kindId: it.kindId, name: it.name, icon: it.icon,
    x: it.x, y: it.y, baseWidth: it.baseWidth, baseHeight: it.baseHeight,
    width: it.width, height: it.height, scale: it.scale, rotation: it.rotation
  };
}

function cloneItems(items: PlacedItem[]): PlacedItem[] {
  return items.map((it: PlacedItem): PlacedItem => cloneItem(it));
}

interface BBox {
  x: number;
  y: number;
  w: number;
  h: number;
}

/** 方案校验：返回错误提示；校验通过返回 null */
export function validatePlan(name: string, items: PlacedItem[]): string | null {
  const trimmed: string = name.trim();
  if (trimmed.length === 0) {
    return '方案名称不能为空';
  }
  if (trimmed.length > 20) {
    return '方案名称不超过20个字符';
  }
  if (items.length === 0) {
    return '方案中至少摆放一件物件';
  }
  return null;
}

export class Editor {
  private items: PlacedItem[] = [];
  private selectedId: string | undefined = undefined;
  private undoStack: PlacedItem[][] = [];
  private redoStack: PlacedItem[][] = [];
  private seq: number = 0;
  private canvasW: number = CANVAS_WIDTH;
  private canvasH: number = CANVAS_HEIGHT;

  /** 按画布实际可见尺寸更新边界（单位 vp），用于越界钳制 */
  setBounds(w: number, h: number): void {
    this.canvasW = w > 40 ? w : CANVAS_WIDTH;
    this.canvasH = h > 40 ? h : CANVAS_HEIGHT;
  }

  getItemList(): PlacedItem[] {
    return cloneItems(this.items);
  }

  get selectedIdValue(): string | undefined {
    return this.selectedId;
  }

  canUndo(): boolean {
    return this.undoStack.length > 0;
  }

  canRedo(): boolean {
    return this.redoStack.length > 0;
  }

  private clampX(x: number, width: number): number {
    if (width >= this.canvasW) {
      return 0;
    }
    if (x < 0) {
      return 0;
    }
    if (x > this.canvasW - width) {
      return this.canvasW - width;
    }
    return x;
  }

  private clampY(y: number, height: number): number {
    if (height >= this.canvasH) {
      return 0;
    }
    if (y < 0) {
      return 0;
    }
    if (y > this.canvasH - height) {
      return this.canvasH - height;
    }
    return y;
  }

  private pushHistory(): void {
    this.undoStack.push(cloneItems(this.items));
    if (this.undoStack.length > MAX_HISTORY) {
      this.undoStack.shift();
    }
    this.redoStack = [];
  }

  /** 添加一个物件，返回新增物件的副本 */
  add(kind: ItemKind): PlacedItem {
    this.pushHistory();
    this.seq += 1;
    const col: number = (this.seq - 1) % 2;
    const row: number = Math.floor((this.seq - 1) / 2) % 3;
    const width: number = kind.baseWidth;
    const height: number = kind.baseHeight;
    const item: PlacedItem = {
      id: 'item-' + this.seq,
      kindId: kind.kindId,
      name: kind.name,
      icon: kind.icon,
      x: this.clampX(col * 160 + 8, width),
      y: this.clampY(row * 90 + 8, height),
      baseWidth: kind.baseWidth,
      baseHeight: kind.baseHeight,
      width: width,
      height: height,
      scale: 1,
      rotation: 0
    };
    this.items.push(item);
    this.selectedId = item.id;
    return cloneItem(item);
  }

  select(id: string | undefined): void {
    this.selectedId = id;
  }

  private indexOf(id: string): number {
    for (let i = 0; i < this.items.length; i++) {
      if (this.items[i].id === id) {
        return i;
      }
    }
    return -1;
  }

  /** 拖动开始时记录一次历史快照，拖动过程中不再重复入栈 */
  startHistory(): void {
    this.pushHistory();
  }

  /** 拖动物件到指定坐标，越界部分被边界钳制 */
  move(id: string, x: number, y: number): void {
    const idx: number = this.indexOf(id);
    if (idx < 0) {
      return;
    }
    const it: PlacedItem = this.items[idx];
    it.x = this.clampX(x, it.width);
    it.y = this.clampY(y, it.height);
  }

  /** 按步长缩放物件，缩放系数限制在 0.6~1.8 */
  resize(id: string, factor: number): void {
    const idx: number = this.indexOf(id);
    if (idx < 0) {
      return;
    }
    this.pushHistory();
    const it: PlacedItem = this.items[idx];
    let next: number = it.scale + factor;
    if (next < MIN_SCALE) {
      next = MIN_SCALE;
    }
    if (next > MAX_SCALE) {
      next = MAX_SCALE;
    }
    it.scale = next;
    it.width = Math.round(it.baseWidth * next);
    it.height = Math.round(it.baseHeight * next);
    it.x = this.clampX(it.x, it.width);
    it.y = this.clampY(it.y, it.height);
  }

  /** 旋转指定角度（默认 15°），角度归一化到 0~360 */
  rotate(id: string, deg: number): void {
    const idx: number = this.indexOf(id);
    if (idx < 0) {
      return;
    }
    this.pushHistory();
    const it: PlacedItem = this.items[idx];
    it.rotation = ((it.rotation + deg) % 360 + 360) % 360;
  }

  remove(id: string): void {
    const idx: number = this.indexOf(id);
    if (idx < 0) {
      return;
    }
    this.pushHistory();
    this.items.splice(idx, 1);
    if (this.selectedId === id) {
      this.selectedId = undefined;
    }
  }

  undo(): boolean {
    if (!this.canUndo()) {
      return false;
    }
    this.redoStack.push(cloneItems(this.items));
    this.items = this.undoStack.pop() as PlacedItem[];
    return true;
  }

  redo(): boolean {
    if (!this.canRedo()) {
      return false;
    }
    this.undoStack.push(cloneItems(this.items));
    this.items = this.redoStack.pop() as PlacedItem[];
    return true;
  }

  /** 计算物件旋转后的轴向外接矩形（AABB），用于与画面实际占位一致的重叠判断 */
  private aabb(it: PlacedItem): BBox {
    const rad: number = it.rotation * Math.PI / 180;
    const c: number = Math.abs(Math.cos(rad));
    const s: number = Math.abs(Math.sin(rad));
    const ew: number = it.width * c + it.height * s;
    const eh: number = it.width * s + it.height * c;
    const cx: number = it.x + it.width / 2;
    const cy: number = it.y + it.height / 2;
    return { x: cx - ew / 2, y: cy - eh / 2, w: ew, h: eh };
  }

  private static aabbOverlap(a: BBox, b: BBox): boolean {
    return a.x < b.x + b.w && b.x < a.x + a.w && a.y < b.y + b.h && b.y < a.y + a.h;
  }

  /** 返回与指定物件发生矩形重叠的其他物件副本（按旋转后的外接矩形判断） */
  overlapWith(id: string): PlacedItem[] {
    const idx: number = this.indexOf(id);
    if (idx < 0) {
      return [];
    }
    const cur: BBox = this.aabb(this.items[idx]);
    const result: PlacedItem[] = [];
    for (const other of this.items) {
      if (other.id === id) {
        continue;
      }
      const otherBox: BBox = this.aabb(other);
      const overlap: boolean = Editor.aabbOverlap(cur, otherBox);
      if (overlap) {
        result.push(cloneItem(other));
      }
    }
    return result;
  }

  /** 从已保存方案恢复编辑器状态 */
  loadPlan(plan: Plan): void {
    this.items = cloneItems(plan.items);
    this.selectedId = undefined;
    this.undoStack = [];
    this.redoStack = [];
  }

  /** 将当前编辑器状态导出为方案 */
  toPlan(name: string, backgroundId: string, planId: string): Plan {
    return {
      id: planId,
      name: name,
      backgroundId: backgroundId,
      items: cloneItems(this.items),
      updatedAt: Date.now()
    };
  }
}
