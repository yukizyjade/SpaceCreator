// entry/src/main/ets/common/PlanStore.ets
// 方案数据持久化：基于 Preferences 保存/读取方案列表，进程重启后可恢复

import preferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';
import { Plan } from './Models';

const KEY_PLANS: string = 'plans';
const STORE_NAME: string = 'space_creator';

export class PlanStore {
  private store?: preferences.Preferences;

  async init(context: common.UIAbilityContext): Promise<void> {
    this.store = await preferences.getPreferences(context, { name: STORE_NAME });
  }

  /** 保存方案列表并落盘 */
  async savePlans(plans: Plan[]): Promise<void> {
    if (!this.store) {
      return;
    }
    await this.store.put(KEY_PLANS, JSON.stringify(plans));
    await this.store.flush();
  }

  /** 读取方案列表；读取或解析失败时返回空数组 */
  async loadPlans(): Promise<Plan[]> {
    if (!this.store) {
      return [];
    }
    const raw: string = await this.store.get(KEY_PLANS, '[]') as string;
    try {
      const parsed: Plan[] = JSON.parse(raw) as Plan[];
      return parsed;
    } catch (err) {
      return [];
    }
  }

  async clear(): Promise<void> {
    if (!this.store) {
      return;
    }
    await this.store.clear();
    await this.store.flush();
  }
}
