/**
 * Dopamine Delay — Pro Status Checker
 * Checks Pro status from multiple sources:
 *   1. Licence key (Chrome / manual activation)
 *   2. Apple In-App Purchase (Safari via native messaging)
 *   3. Local storage flag (cached result)
 */

const DDProStatus = (() => {
  'use strict';

  const isSafari = typeof browser !== 'undefined' &&
    typeof browser.runtime !== 'undefined' &&
    typeof browser.runtime.sendNativeMessage === 'function';

  async function isPro() {
    const stored = await getStoredProStatus();
    if (stored === true) return true;

    if (typeof DDKeys !== 'undefined') {
      const keyResult = await new Promise(resolve => {
        chrome.storage.local.get('dd_pro_key', result => resolve(result.dd_pro_key));
      });
      if (keyResult && DDKeys.isValid(keyResult)) {
        await setProStatus(true);
        return true;
      }
    }

    const localFlag = await new Promise(resolve => {
      chrome.storage.local.get('dd_pro', result => resolve(result.dd_pro));
    });
    if (localFlag === true) return true;

    if (isSafari) {
      try {
        const response = await browser.runtime.sendNativeMessage(
          'com.kailietech.dopaminedelay',
          { action: 'checkProStatus' }
        );
        if (response && response.isPro === true) {
          await setProStatus(true);
          return true;
        }
      } catch (_) {
        // Native messaging not available — fall through
      }
    }

    return false;
  }

  async function refreshFromApple() {
    if (!isSafari) return false;

    try {
      const response = await browser.runtime.sendNativeMessage(
        'com.kailietech.dopaminedelay',
        { action: 'getProStatus' }
      );
      const isActive = response && response.isPro === true;
      await setProStatus(isActive);
      return isActive;
    } catch (_) {
      return false;
    }
  }

  async function getStoredProStatus() {
    return new Promise(resolve => {
      chrome.storage.local.get('dd_pro', result => {
        resolve(result.dd_pro === true);
      });
    });
  }

  async function setProStatus(isPro) {
    return new Promise(resolve => {
      chrome.storage.local.set({ dd_pro: isPro }, resolve);
    });
  }

  return { isPro, refreshFromApple, isSafari };
})();
