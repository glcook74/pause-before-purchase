/**
 * Dopamine Delay — Pro Status Checker
 *
 * Works in content scripts AND the popup. Checks Pro status from:
 *   1. Cached flag in extension storage (dd_pro)
 *   2. Licence key (Chrome / manual activation)
 *   3. Apple In-App Purchase (Safari) — asked via the background script,
 *      because only the background script is allowed to talk to the
 *      native Mac app (browser.runtime.sendNativeMessage is not available
 *      in content scripts on Safari).
 */

const DDProStatus = (() => {
  'use strict';

  // Safari is the only browser where the Apple IAP path exists.
  const isSafari = typeof navigator !== 'undefined' &&
    /apple/i.test(navigator.vendor || '') &&
    !/crios|fxios|chrome/i.test(navigator.userAgent || '');

  function storageGet(key) {
    return new Promise(resolve => {
      chrome.storage.local.get(key, result => resolve(result ? result[key] : undefined));
    });
  }

  function storageSet(obj) {
    return new Promise(resolve => chrome.storage.local.set(obj, resolve));
  }

  function askBackground(message) {
    return new Promise(resolve => {
      try {
        chrome.runtime.sendMessage(message, response => {
          // Swallow "receiving end does not exist" style errors
          void chrome.runtime.lastError;
          resolve(response || null);
        });
      } catch (_) {
        resolve(null);
      }
    });
  }

  async function setProStatus(isPro) {
    await storageSet({ dd_pro: isPro === true });
  }

  /**
   * Ask the Mac app (via background.js) whether an Apple subscription is active.
   * Resolves to true/false, or null if Safari native messaging is unavailable.
   */
  async function refreshFromApple() {
    if (!isSafari) return null;
    const response = await askBackground({ type: 'DD_CHECK_PRO' });
    if (!response || typeof response.isPro !== 'boolean') return null;
    await setProStatus(response.isPro);
    return response.isPro;
  }

  /**
   * Main check. Fast path uses the cached flag; on Safari it also
   * re-confirms with Apple so a lapsed subscription is picked up.
   */
  async function isPro() {
    // 1. Licence key (Chrome route)
    if (typeof DDKeys !== 'undefined') {
      const key = await storageGet('dd_pro_key');
      if (key && DDKeys.isValid(key)) {
        await setProStatus(true);
        return true;
      }
    }

    // 2. Apple IAP (Safari route) — authoritative when it answers
    if (isSafari) {
      const appleResult = await refreshFromApple();
      if (appleResult !== null) return appleResult;
    }

    // 3. Cached flag (set by licence activation or a previous Apple check)
    const cached = await storageGet('dd_pro');
    return cached === true;
  }

  /** Open the right upgrade path: Mac app on Safari, pricing page elsewhere. */
  function openUpgrade() {
    return askBackground({ type: 'DD_OPEN_UPGRADE' });
  }

  return { isPro, refreshFromApple, openUpgrade, isSafari };
})();
