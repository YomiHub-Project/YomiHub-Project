// The app's `Document` / `Element` for extensions (overlay/lib/eval/javascript/dom_selector.dart) on htmlparser2.
import { parseDocument } from 'htmlparser2';
import { select as cselect } from 'cheerio-select';
import * as DU from 'domutils';
import render from 'dom-serializer';

const own = el => (el.children || []).filter(c => c.type === 'text').map(c => c.data).join('');
const re = (s, f) => { try { return new RegExp(s, f); } catch (e) { return /$^/; } };
const pseudos = {
  'contains-ci': (el, v) => DU.textContent(el).toLowerCase().includes(String(v).toLowerCase()),
  containsOwn: (el, v) => own(el).toLowerCase().includes(String(v).toLowerCase()),
  containsData: (el, v) => DU.textContent(el).toLowerCase().includes(String(v).toLowerCase()),
  matches: (el, v) => re(v, 'i').test(DU.textContent(el)),
  matchesOwn: (el, v) => re(v, 'i').test(own(el)),
};
const fix = css => String(css).replace(/:contains\(/g, ':contains-ci(');
const query = (node, css, limit) => { try { return cselect(fix(css), node, { pseudos, lowerCaseTags: true }, limit); } catch (e) { return []; } };
const html = nodes => render(nodes, { decodeEntities: false });
const ATTR = { getSrc: ['src'], getHref: ['href'], getDataSrc: ['data-src'], getImg: ['data-lazy-src', 'data-src', 'src'] };

class Node_ {
  constructor(node) { this.node = node; }
  _wrap(list) { return list.map(n => new Element(n)); }
  select(css) { return this.node ? this._wrap(query(this.node, css)) : []; }
  selectFirst(css) { const n = this.node && query(this.node, css, 1)[0]; return n ? new Element(n) : null; }
  get text() { return this.node ? DU.textContent(this.node) : ''; }
  get innerHtml() { return this.node ? html(this.node.children || []) : ''; }
  get outerHtml() { return this.node ? html(this.node) : ''; }
  get children() { return this.node ? this._wrap((this.node.children || []).filter(DU.isTag)) : []; }
  attr(k) { return (this.node && this.node.attribs && this.node.attribs[String(k).toLowerCase()]) || ''; }
  hasAttr(k) { return !!(this.node && this.node.attribs && String(k).toLowerCase() in this.node.attribs); }
  _any(names) { for (const n of names) if (this.attr(n)) return this.attr(n); return ''; }
  getElementsByTagName(n) { return this.node ? this._wrap(DU.getElementsByTagName(String(n).toLowerCase(), this.node.children || [], true)) : []; }
  getElementsByClassName(n) { return this.select(String(n).trim().split(/\s+/).map(c => '.' + c).join('')); }
  xpath() { throw new Error('xpath chưa có trên TV'); }
  xpathFirst() { throw new Error('xpath chưa có trên TV'); }
}
export class Element extends Node_ {
  get className() { return this.attr('class'); }
  get localName() { return this.node ? this.node.name : ''; }
  get getSrc() { return this._any(ATTR.getSrc); }
  get getHref() { return this._any(ATTR.getHref); }
  get getDataSrc() { return this._any(ATTR.getDataSrc); }
  get getImg() { return this._any(ATTR.getImg); }
  get href() { return this.attr('href'); }
  get src() { return this.attr('src'); }
  get nextElementSibling() { return new Element(this.node ? DU.nextElementSibling(this.node) : null); }
  get previousElementSibling() { return new Element(this.node ? DU.prevElementSibling(this.node) : null); }
}
export class Document extends Node_ {
  constructor(text) { super(parseDocument(String(text === null || text === undefined ? '' : text))); }
  _tag(n) { return new Element(DU.getElementsByTagName(n, this.node.children, true, 1)[0] || null); }
  get body() { const b = this._tag('body'); return b.node ? b : new Element(this.node); }
  get head() { return this._tag('head'); }
  get documentElement() { const b = this._tag('html'); return b.node ? b : new Element(this.node); }
  get parent() { return new Element(null); }
  getElementById(id) { return new Element(DU.getElementById(String(id), this.node.children, true)); }
}
