// @ts-check
/** @typedef {import('/Applications/Finicky.app/Contents/Resources/finicky.d.ts').FinickyConfig} FinickyConfig */
/** @typedef {import('/Applications/Finicky.app/Contents/Resources/finicky.d.ts').BrowserSpecification} BrowserSpecification */

const REX = "com.superlogical.rex";

/** @type {BrowserSpecification} */
const crest = { name: "com.pauldavis.crest", appType: "bundleId" };
/** @type {BrowserSpecification} */
const rexLinkOpener = { name: "com.gwenwindflower.rex-link-opener", appType: "bundleId" };

/** @type {FinickyConfig} */
export default {
  defaultBrowser: crest,
  options: {
    checkForUpdates: false,
  },
  handlers: [
    {
      match: (_url, { opener }) => opener?.bundleId === REX,
      browser: rexLinkOpener,
    },
  ],
};
