#!/usr/bin/env node
// Builds what the TV app needs to run film extensions on Chromium 47 (Samsung 2017):
//   tizen/ext/host.js          the worker host (this folder's host.js)
//   tizen/ext/src/<asset>.js   every film source of an extension repo, lowered to ES5
//   tizen/ext/icon/*.png       their icons
//   tizen/ext/index.json       their metadata, same fields as anime_index.json + tvFile
// Usage: npm ci && node build.mjs [--repo <folder of YomiHub-Extension-Repo> [--ref origin/main]]
// Without --repo only the host is rebuilt.
import fs from 'node:fs';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import * as esbuild from 'esbuild';
import ts from 'typescript';

const HERE = path.dirname(fileURLToPath(import.meta.url));
const OUT = path.resolve(HERE, '../../ext');
const arg = n => { const i = process.argv.indexOf(n); return i < 0 ? '' : process.argv[i + 1]; };

export function toEs5(code) {
  const r = ts.transpileModule(code, { reportDiagnostics: true, compilerOptions: { target: ts.ScriptTarget.ES5, module: ts.ModuleKind.None, downlevelIteration: true, removeComments: true, alwaysStrict: false } });
  // target es5 keeps esbuild's minifier from writing newer syntax back; charset ascii: the file is read as text in a worker
  return esbuild.transformSync(r.outputText, { target: 'es5', minifyWhitespace: true, minifySyntax: true, minifyIdentifiers: true, legalComments: 'none', charset: 'utf8' }).code;
}

const slim = { name: 'slim-entities', setup(b) {
  b.onResolve({ filter: /generated[\\/]encode-html(\.js)?$/ }, () => ({ path: 'x', namespace: 'slim' }));
  b.onLoad({ filter: /.*/, namespace: 'slim' }, () => ({ contents: "export default new Map([[38,'&amp;'],[60,'&lt;'],[62,'&gt;'],[34,'&quot;']]);", loader: 'js' }));
} };
const host = await esbuild.build({ entryPoints: [path.join(HERE, 'host.js')], bundle: true, write: false, format: 'iife', platform: 'browser', target: 'es2017', charset: 'utf8', plugins: [slim], legalComments: 'none' });
fs.mkdirSync(path.join(OUT, 'src'), { recursive: true });
fs.writeFileSync(path.join(OUT, 'host.js'), toEs5(host.outputFiles[0].text));
console.log('host.js', fs.statSync(path.join(OUT, 'host.js')).size);

const repo = arg('--repo');
if (repo) {
  const ref = arg('--ref');
  const raw = f => (ref ? execFileSync('git', ['-C', repo, 'show', `${ref}:${f}`], { maxBuffer: 64 << 20 }) : fs.readFileSync(path.join(repo, f)));
  const read = f => raw(f).toString('utf8');
  const list = JSON.parse(read('anime_index.json'));
  fs.mkdirSync(path.join(OUT, 'icon'), { recursive: true });
  for (const d of ['src', 'icon']) for (const f of fs.readdirSync(path.join(OUT, d))) if (/\.(js|png)$/.test(f)) fs.unlinkSync(path.join(OUT, d, f));
  let total = 0;
  const index = list.map(s => {
    const file = path.basename(s.pkgPath);
    const code = toEs5(read(s.pkgPath));
    fs.writeFileSync(path.join(OUT, 'src', file), code);
    total += code.length;
    const inRepo = /\/(repo\/icons\/([\w.-]+\.png))$/.exec(s.iconUrl); // a few sources point at the icon of their site
    if (inRepo) fs.writeFileSync(path.join(OUT, 'icon', inRepo[2]), raw(inRepo[1]));
    return { id: s.id, name: s.name, lang: s.lang, version: s.version, baseUrl: s.baseUrl, apiUrl: s.apiUrl || '', iconUrl: inRepo ? 'ext/icon/' + inRepo[2] : s.iconUrl, isNsfw: !!s.isNsfw, itemType: s.itemType, dateFormat: s.dateFormat || '', dateFormatLocale: s.dateFormatLocale || '', additionalParams: s.additionalParams || '', notes: s.notes || '', tvFile: file };
  });
  if (new Set(index.map(s => s.tvFile)).size !== index.length) throw new Error('two sources share a file name');
  fs.writeFileSync(path.join(OUT, 'index.json'), JSON.stringify(index, null, 1) + '\n');
  console.log(index.length, 'sources', (total / 1048576).toFixed(2), 'MB');
}
