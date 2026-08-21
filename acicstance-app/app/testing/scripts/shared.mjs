// Shared constants for the deterministic visual-testing harness (Phase 0).
// Viewport matches the source's own `.phone-frame` size (INDEX.HTML ~line 111:
// `width:390px; ... height:844px`), so reference and candidate captures are
// pixel-dimension-compatible for a direct pixelmatch diff.
export const VIEWPORT = { width: 390, height: 844 };
export const DEFAULT_CANDIDATE_URL = 'http://localhost:8090';
