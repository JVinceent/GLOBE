import AsyncStorage from '@react-native-async-storage/async-storage';
import { create } from 'zustand';
import { createJSONStorage, persist } from 'zustand/middleware';

export type ThemeMode = 'dark' | 'light';

interface ThemeState {
  /**
   * INDEX.HTML boots with `<body class="light-mode">` — i.e. the prototype's default
   * appearance is LIGHT, toggled independently of the OS via Profile > Settings
   * (see .darkModeToggle in the source). We default to 'light' to match.
   */
  mode: ThemeMode;
  setMode: (mode: ThemeMode) => void;
  toggle: () => void;
}

/**
 * Persisted via AsyncStorage — this is a UI preference only (not app/business state),
 * so persisting it here doesn't invent backend behavior; it just survives an app
 * restart the way a native settings toggle is expected to. The source itself has no
 * persistence (no localStorage), so on web/first-run this simply falls back to 'light'.
 */
export const useThemeStore = create<ThemeState>()(
  persist(
    (set, get) => ({
      mode: 'light',
      setMode: (mode) => set({ mode }),
      toggle: () => set({ mode: get().mode === 'dark' ? 'light' : 'dark' }),
    }),
    {
      name: 'acicstance/theme',
      storage: createJSONStorage(() => AsyncStorage),
    }
  )
);
