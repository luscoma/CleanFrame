// Fork only: run the browser checks with Playwright's Chromium when Google Chrome isn't installed.
// Usage: node --import ./scripts/use-chromium.mjs scripts/check-browser.mjs
import { chromium } from 'playwright';

const launch = chromium.launch.bind(chromium);
chromium.launch = (options = {}) => launch({ ...options, channel: undefined });
