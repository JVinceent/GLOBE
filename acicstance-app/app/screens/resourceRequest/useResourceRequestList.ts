import { useState } from 'react';

/**
 * Shared state/logic behind the single-list "compact item-selection/
 * request" flow — ports `hgGetQty`/`hgChangeBrowseQty`/`hgAddItem`/
 * `hgChangeCartQty`/`hgRemoveItem` and Reviewer Hub's identical `rh*`
 * siblings (~line 2548-2571 / 2709-2732) as one hook both `HygieneScreen`
 * and `ReviewerHubScreen` call, since both screens' underlying logic is
 * structurally identical in the source — only the item fixture and the
 * Selected Items continue-label/toast text differ per screen.
 *
 * `getQty` is a pure read (defaults an unbrowsed item's quantity to 1, 0 if
 * out of stock) rather than the source's memoizing read — same technique
 * already used for School Supplies (Phase 12): nothing depends on the
 * quantity being persisted into state until it's actually changed or the
 * item is added, at which point `SelectedItemsCard`'s own `qty[name] ?? 1`
 * fallback covers an item added without ever touching its stepper.
 */
export function useResourceRequestList() {
  const [qty, setQty] = useState<Record<string, number>>({});
  const [added, setAdded] = useState<Record<string, boolean>>({});

  const getQty = (name: string, avail: number) => qty[name] ?? (avail > 0 ? 1 : 0);

  const changeBrowseQty = (name: string, avail: number, delta: number) => {
    setQty((prev) => ({ ...prev, [name]: Math.max(1, Math.min(avail, (prev[name] ?? (avail > 0 ? 1 : 0)) + delta)) }));
  };

  const addItem = (name: string) => setAdded((prev) => ({ ...prev, [name]: true }));

  const changeCartQty = (name: string, avail: number, delta: number) => {
    setQty((prev) => ({ ...prev, [name]: Math.max(1, Math.min(avail, (prev[name] ?? 1) + delta)) }));
  };

  const removeItem = (name: string) => {
    setQty((prev) => {
      const next = { ...prev };
      delete next[name];
      return next;
    });
    setAdded((prev) => {
      const next = { ...prev };
      delete next[name];
      return next;
    });
  };

  const reset = () => {
    setQty({});
    setAdded({});
  };

  const addedNames = Object.keys(added);

  return { qty, added, addedNames, getQty, changeBrowseQty, addItem, changeCartQty, removeItem, reset };
}
