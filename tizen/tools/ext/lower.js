// The worker that turns current script syntax into ES5 for the watch pages of old TVs (js/webmodern.js).
// Only the syntax changes: nothing is taken out of a page's script. TypeScript is Apache-2.0, (c) Microsoft.
// build_lower.mjs puts the compiler in front of this as `ts`.
const OPTIONS = { target: 1, module: 0, removeComments: true, alwaysStrict: false, downlevelIteration: true };

// Patterns Chromium 47 refuses to read at all. A flag it lacks is written out where that is possible; the rest is built
// when it is first used, so that one pattern does not stop the whole script.
function pattern(text) {
  const end = text.lastIndexOf('/');
  let body = text.slice(1, end), flags = text.slice(end + 1);
  if (!/[usydv]/.test(flags) && !/\(\?<|\\p\{/i.test(body)) return null;
  if (flags.includes('s')) body = body.replace(/\\[\s\S]|\[(?:\\[\s\S]|[^\]\\])*\]|\./g, m => (m === '.' ? '[\\s\\S]' : m));
  flags = flags.replace(/[sudv]/g, '');
  return [body.replace(/\(\?<([A-Za-z_$][\w$]*)>/g, '('), flags];
}

const patterns = context => root => {
  const f = context.factory;
  const visit = node => {
    if (node.kind === ts.SyntaxKind.RegularExpressionLiteral) {
      const p = pattern(node.text);
      if (p) return f.createCallExpression(f.createIdentifier('__yhRe'), undefined, [f.createStringLiteral(p[0]), f.createStringLiteral(p[1])]);
    }
    return ts.visitEachChild(node, visit, context);
  };
  return ts.visitNode(root, visit);
};

self.onmessage = e => {
  const { id, code } = e.data;
  try {
    const out = ts.transpileModule(code, { compilerOptions: OPTIONS, fileName: 'page.js', transformers: { before: [patterns] } }).outputText;
    self.postMessage({ id, code: out });
  } catch (err) {
    self.postMessage({ id, error: String((err && err.message) || err) });
  }
};
