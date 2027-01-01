// Astaanta app-ka: buugga An-Nuur + xiddigta, oo ku dhex jira wareeg ku
// celcelin ah (wareeg aan dhammaan oo dhibic leh). Orod: node brand/icon.mjs
import { createRequire } from 'module';
import fs from 'fs';
import path from 'path';
const { chromium } = createRequire(import.meta.url)('playwright');
const root = path.resolve(import.meta.dirname, '..');

const mark = (c, tx, ty, k) => `<g transform="translate(${tx} ${ty}) scale(${k}) translate(-60 -56)">
<g fill="${c.star}"><rect x="49" y="9" width="22" height="22" rx="2"/><rect x="49" y="9" width="22" height="22" rx="2" transform="rotate(45 60 20)"/></g>
<path fill="${c.cover}" d="M60 108 C48 100 30 97 8 99 V54 H12 V95 C30 93 46 96 57.5 104 H62.5 C74 96 90 93 108 95 V54 H112 V99 C90 97 72 100 60 108 Z"/>
<path fill="${c.left}" d="M57 100 C46 92 31 89 15 91 V48 C31 46 46 49 57 58 Z"/>
<path fill="${c.right}" d="M63 100 C74 92 89 89 105 91 V48 C89 46 74 49 63 58 Z"/></g>`;
const dark = { star: '#A9CDB8', cover: '#3E8E7E', left: '#E4EEEA', right: '#A9CDB8' };
const light = { star: '#3E8E7E', cover: '#A9CDB8', left: '#123B36', right: '#3E8E7E' };
const rad = (d) => (d * Math.PI) / 180;
const ring = (r, w, c) => {
  const p = (d) => `${(54 + r * Math.sin(rad(d))).toFixed(3)} ${(54 - r * Math.cos(rad(d))).toFixed(3)}`;
  return `<circle cx="54" cy="54" r="${r}" fill="none" stroke="${c.track}" stroke-width="${w}"/>
<path d="M${p(0)} A${r} ${r} 0 1 1 ${p(285)}" fill="none" stroke="${c.arc}" stroke-width="${w}" stroke-linecap="round"/>
<circle cx="${p(285).split(' ')[0]}" cy="${p(285).split(' ')[1]}" r="${w * 1.05}" fill="${c.dot}"/>`;
};
const ringDark = { track: '#235650', arc: '#3E8E7E', dot: '#E4EEEA' };
const ringLight = { track: '#CBDDD5', arc: '#3E8E7E', dot: '#123B36' };
// 108dp: qaybta badbaadada ah waa wareeg 66dp ah (adaptive icon).
const art = (m, r, tx = 54, ty = 54) => ring(30, 2.6, r) + mark(m, tx, ty, 0.36);
const svg = (view, body, bg = '') => `<svg xmlns="http://www.w3.org/2000/svg" viewBox="${view}">${bg}${body}</svg>`;
const full = '0 0 108 108', tight = '15 15 78 78';
const files = {
  foreground: svg(full, art(dark, ringDark)),
  mono: svg(full, art({ star: '#fff', cover: '#fff', left: '#fff', right: '#fff' }, { track: '#ffffff00', arc: '#fff', dot: '#fff' })),
  legacy: svg(tight, art(dark, ringDark), '<rect x="16.5" y="16.5" width="75" height="75" rx="17" fill="#123B36"/>'),
  ios: svg(tight, art(dark, ringDark), '<rect width="108" height="108" fill="#123B36"/>'),
  splash: svg('21 21 66 66', art(light, ringLight)),
};
fs.writeFileSync(path.join(root, 'brand/app_icon.svg'), files.ios);
fs.writeFileSync(path.join(root, 'brand/logo_mark.svg'), svg('0 0 120 120', mark(light, 60, 60, 1)));
fs.writeFileSync(path.join(root, 'brand/logo_mark_dark.svg'), svg('0 0 120 120', mark(dark, 60, 60, 1)));

const b = await chromium.launch();
const page = await b.newPage();
async function png(name, px, out, transparent = true) {
  await page.setViewportSize({ width: px, height: px });
  await page.setContent(`<style>*{margin:0}svg{display:block;width:${px}px;height:${px}px}</style>${files[name]}`);
  fs.mkdirSync(path.dirname(path.join(root, out)), { recursive: true });
  await page.screenshot({ path: path.join(root, out), omitBackground: transparent });
}
const res = 'android/app/src/main/res';
for (const [d, k] of [['mdpi', 1], ['hdpi', 1.5], ['xhdpi', 2], ['xxhdpi', 3], ['xxxhdpi', 4]]) {
  await png('foreground', 108 * k, `${res}/mipmap-${d}/ic_launcher_foreground.png`);
  await png('mono', 108 * k, `${res}/mipmap-${d}/ic_launcher_monochrome.png`);
  await png('legacy', 48 * k, `${res}/mipmap-${d}/ic_launcher.png`);
  await png('splash', 160 * k, `${res}/drawable-${d}/splash_logo.png`);
}
const set = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
for (const i of JSON.parse(fs.readFileSync(path.join(root, set, 'Contents.json'))).images) {
  if (i.filename) await png('ios', Math.round(parseFloat(i.size) * parseFloat(i.scale)), `${set}/${i.filename}`, false);
}
for (const [s, k] of [['', 1], ['@2x', 2], ['@3x', 3]]) {
  await png('splash', 160 * k, `ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage${s}.png`);
}
await png('ios', 512, 'brand/app_icon.png', false);
await b.close();
