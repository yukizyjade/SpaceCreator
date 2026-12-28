import { describe, it, expect } from '@ohos/hypium';
import { Editor, validatePlan } from '../../../main/ets/common/Editor';
import { CANVAS_WIDTH, CANVAS_HEIGHT } from '../../../main/ets/common/Models';
import { sofaKind, bedKind, plantKind } from '../common/Fixtures';

export default function editorTest() {
  describe('EditorBusinessTest', () => {
    it('add_and_move_normal', 0, () => {
      const editor: Editor = new Editor();
      const added = editor.add(sofaKind());
      expect(editor.getItemList().length).assertEqual(1);
      editor.move(added.id, 120, 80);
      const list = editor.getItemList();
      expect(list[0].x).assertEqual(120);
      expect(list[0].y).assertEqual(80);
    });

    it('move_clamped_boundary', 0, () => {
      const editor: Editor = new Editor();
      const bed = bedKind();
      const added = editor.add(bed);
      editor.move(added.id, -500, -500);
      let list = editor.getItemList();
      expect(list[0].x).assertEqual(0);
      expect(list[0].y).assertEqual(0);
      editor.move(added.id, CANVAS_WIDTH + 500, CANVAS_HEIGHT + 500);
      list = editor.getItemList();
      expect(list[0].x).assertEqual(CANVAS_WIDTH - bed.baseWidth);
      expect(list[0].y).assertEqual(CANVAS_HEIGHT - bed.baseHeight);
    });

    it('validate_plan_empty_name', 0, () => {
      const editor: Editor = new Editor();
      editor.add(sofaKind());
      const err: string | null = validatePlan('   ', editor.getItemList());
      expect(err).assertEqual('方案名称不能为空');
    });

    it('validate_plan_empty_items', 0, () => {
      const err: string | null = validatePlan('我的宿舍', []);
      expect(err).assertEqual('方案中至少摆放一件物件');
    });

    it('undo_redo_restores_items', 0, () => {
      const editor: Editor = new Editor();
      editor.add(sofaKind());
      editor.add(plantKind());
      expect(editor.getItemList().length).assertEqual(2);
      expect(editor.undo()).assertTrue();
      expect(editor.getItemList().length).assertEqual(1);
      expect(editor.redo()).assertTrue();
      expect(editor.getItemList().length).assertEqual(2);
    });

    it('overlap_detect', 0, () => {
      const editor: Editor = new Editor();
      const a = editor.add(sofaKind());
      const b = editor.add(sofaKind());
      editor.move(a.id, 0, 0);
      editor.move(b.id, 0, 0);
      const overlaps = editor.overlapWith(a.id);
      expect(overlaps.length).assertEqual(1);
      expect(overlaps[0].id).assertEqual(b.id);
    });

    it('resize_scale_clamped', 0, () => {
      const editor: Editor = new Editor();
      const added = editor.add(plantKind());
      for (let i = 0; i < 20; i++) {
        editor.resize(added.id, 0.1);
      }
      const list = editor.getItemList();
      expect(list[0].scale).assertEqual(1.8);
    });
  });
}
