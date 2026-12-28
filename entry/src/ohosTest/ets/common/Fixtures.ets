import { ItemKind } from '../../../main/ets/common/Models';
import { ITEM_KINDS } from '../../../main/ets/common/Catalog';

export function sofaKind(): ItemKind {
  return ITEM_KINDS[0];
}

export function bedKind(): ItemKind {
  return ITEM_KINDS[2];
}

export function plantKind(): ItemKind {
  return ITEM_KINDS[4];
}
