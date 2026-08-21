import { create } from 'zustand';
import type { User } from '../data/types';

/**
 * Local fixture authentication only — mirrors INDEX.HTML's `studentProfiles`
 * object and `currentUser` variable (~line 1682) exactly:
 *   - `studentProfiles` starts EMPTY on every launch and only ever gains
 *     entries via Sign Up in the current session. There is no seeded demo
 *     account and no persistence (the source has no localStorage at all) —
 *     so logging in only works after signing up in the same session, same
 *     as the source. Do NOT add AsyncStorage/persist here; that would be
 *     inventing behavior the source doesn't have (Migration.md Phase 2:
 *     "front-end phase: local fixture authentication").
 *   - A later backend phase replaces this store's internals with a real
 *     auth service without changing the screen code that calls it.
 */

export interface StoredProfile extends User {
  sr: string;
  section: string;
  program: string;
  password: string;
}

export interface SignupInput {
  name: string;
  sr: string;
  section: string;
  program: string;
  password: string;
  referral?: string;
}

interface AuthState {
  studentProfiles: Record<string, StoredProfile>;
  currentUser: User | null;
  /** Mirrors the source's login handler: unknown SR or wrong password both
   * just fail (no distinction shown to the user — see loginForm's submit
   * handler in INDEX.HTML). */
  login: (sr: string, password: string) => { ok: boolean; user?: User };
  /** Mirrors the source's signup handler: an existing SR Code fails with
   * `duplicate: true` instead of overwriting the profile. */
  signup: (input: SignupInput) => { ok: boolean; duplicate?: boolean; user?: User };
  continueAsGuest: () => User;
  logout: () => void;
}

export const useAuthStore = create<AuthState>((set, get) => ({
  studentProfiles: {},
  currentUser: null,

  login: (sr, password) => {
    const profile = get().studentProfiles[sr];
    if (!profile || profile.password !== password) return { ok: false };
    set({ currentUser: profile });
    return { ok: true, user: profile };
  },

  signup: (input) => {
    if (get().studentProfiles[input.sr]) return { ok: false, duplicate: true };
    const profile: StoredProfile = { ...input };
    set((state) => ({
      studentProfiles: { ...state.studentProfiles, [input.sr]: profile },
      currentUser: profile,
    }));
    return { ok: true, user: profile };
  },

  continueAsGuest: () => {
    const guest: User = { name: 'Guest', guest: true };
    set({ currentUser: guest });
    return guest;
  },

  logout: () => set({ currentUser: null }),
}));
