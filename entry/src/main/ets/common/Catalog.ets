// entry/src/main/ets/common/Catalog.ets
// 物件品类目录与空间底图目录

import { ItemKind } from './Models';

/** 空间底图定义 */
export interface Background {
  backgroundId: string;
  name: string;
  color: number;
}

/** 可选物件品类（不少于 6 种） */
export const ITEM_KINDS: ItemKind[] = [
  { kindId: 'sofa', name: '双人沙发', icon: '🛋️', category: '家具', baseWidth: 150, baseHeight: 75 },
  { kindId: 'desk', name: '书桌', icon: '🪑', category: '家具', baseWidth: 120, baseHeight: 55 },
  { kindId: 'bed', name: '单人床', icon: '🛏️', category: '家具', baseWidth: 150, baseHeight: 85 },
  { kindId: 'shelf', name: '书架', icon: '📚', category: '家具', baseWidth: 75, baseHeight: 110 },
  { kindId: 'plant', name: '绿植', icon: '🪴', category: '绿植', baseWidth: 60, baseHeight: 75 },
  { kindId: 'lamp', name: '落地灯', icon: '💡', category: '电器', baseWidth: 55, baseHeight: 95 }
];

/** 可选空间底图（不少于 2 种） */
export const BACKGROUNDS: Background[] = [
  { backgroundId: 'dorm', name: '宿舍卧室', color: 0xE8EEF7 },
  { backgroundId: 'booth', name: '活动展位', color: 0xF3EDE2 }
];

/** 按 kindId 查找品类；找不到返回 undefined */
export function findKind(kindId: string): ItemKind | undefined {
  for (const kind of ITEM_KINDS) {
    if (kind.kindId === kindId) {
      return kind;
    }
  }
  return undefined;
}

/** 按 backgroundId 查找底图；找不到返回默认宿舍底图 */
export function findBackground(backgroundId: string): Background {
  for (const bg of BACKGROUNDS) {
    if (bg.backgroundId === backgroundId) {
      return bg;
    }
  }
  return BACKGROUNDS[0];
}
