#!/usr/bin/env node
// Builds tizen/ext/lower.js (TypeScript in ES5 + lower.js) and tizen/ext/page_polyfills.js. Usage: node build_lower.mjs
import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';
import * as esbuild from 'esbuild';
import ts from 'typescript';
const HERE = path.dirname(fileURLToPath(import.meta.url)), OUT = path.resolve(HERE, '../../ext');
const es5 = code => esbuild.transformSync(ts.transpileModule(code, { compilerOptions: { target: 1, module: 0, downlevelIteration: true, removeComments: true, alwaysStrict: false } }).outputText, { target: 'es5', minify: true, legalComments: 'none', charset: 'utf8' }).code;
const source = f => fs.readFileSync(path.join(HERE, f), 'utf8');
const compiler = fs.readFileSync(createRequire(import.meta.url).resolve('typescript'), 'utf8');
const poly = (await esbuild.build({ entryPoints: [path.join(HERE, 'polyfills.js')], bundle: true, write: false, format: 'iife', target: 'es2017' })).outputFiles[0].text;
const page = (await esbuild.build({ entryPoints: [path.join(HERE, 'page_polyfills.js')], bundle: true, write: false, format: 'iife', target: 'es2017' })).outputFiles[0].text;
const write = (f, s) => { fs.writeFileSync(path.join(OUT, f), s); console.log(f, s.length); };
write('lower.js', `/* Includes TypeScript ${ts.version}, Apache-2.0, (c) Microsoft Corporation, lowered to ES5. */\n${es5(poly)}\nvar module={exports:{}},require,process;\n${es5(compiler)}\nvar ts=module.exports;\n${es5(source('lower.js'))}`);
write('page_polyfills.js', es5(page));
