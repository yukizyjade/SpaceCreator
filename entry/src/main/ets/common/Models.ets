// entry/src/main/ets/common/Models.ets
// 空间造物局核心数据模型与画布常量

/** 画布逻辑坐标系宽高（与画布可见区域一致，单位 vp） */
export const CANVAS_WIDTH: number = 320;
export const CANVAS_HEIGHT: number = 290;

/** 可摆放物件的品类定义 */
export interface ItemKind {
  kindId: string;
  name: string;
  icon: string;
  category: string;
  baseWidth: number;
  baseHeight: number;
}

/** 已摆放到画布上的物件实例 */
export interface PlacedItem {
  id: string;
  kindId: string;
  name: string;
  icon: string;
  x: number;
  y: number;
  baseWidth: number;
  baseHeight: number;
  width: number;
  height: number;
  scale: number;
  rotation: number;
}

/** 一份可命名保存的空间布置方案 */
export interface Plan {
  id: string;
  name: string;
  backgroundId: string;
  items: PlacedItem[];
  updatedAt: number;
}
