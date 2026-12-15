import { codeToHtml } from "shiki";

export function atan2(y, x) {
  return Math.atan2(y, x);
}

export function prettyJson(json) {
  return JSON.stringify(JSON.parse(json), null, 2) + "\n";
}

export function highlightSamples(themeJson, samplesJson, done) {
  const theme = JSON.parse(themeJson);
  const samples = JSON.parse(samplesJson);
  Promise.all(
    samples.map(({ lang, code }) =>
      codeToHtml(code, { lang, theme }).then(
        (html) =>
          `    <div class="code-block"><span class="lang-label">${lang}</span>${html}</div>`,
      ),
    ),
  )
    .then((blocks) => done(blocks.join("\n")))
    .catch((error) => {
      console.error(error);
      process.exit(1);
    });
}
