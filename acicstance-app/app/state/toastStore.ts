import { create } from 'zustand';

export type ToastType = 'default' | 'success' | 'error';

interface ToastState {
  message: string | null;
  type: ToastType;
  /** increments on every show() so the Toast component can retrigger its
   * enter animation even if the same message is shown twice in a row. */
  token: number;
  show: (message: string, type?: ToastType) => void;
}

/**
 * Ports the source's single global `showToast(msg, type)` — every screen calls
 * this instead of managing its own toast UI. Kept intentionally dumb (no queue):
 * the source only ever shows one toast at a time too, a new call simply replaces
 * whatever is currently shown.
 */
export const useToastStore = create<ToastState>((set, get) => ({
  message: null,
  type: 'default',
  token: 0,
  show: (message, type = 'default') => set({ message, type, token: get().token + 1 }),
}));

export function showToast(message: string, type?: ToastType) {
  useToastStore.getState().show(message, type);
}
