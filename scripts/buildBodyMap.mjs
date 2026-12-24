// Builds ios/TitanTrack/Resources/body-map.json: the front and back body artwork of the muscle map.
//
// The artwork is from https://github.com/HichamELBSI/react-native-body-highlighter (MIT, notice in
// ios/TitanTrack/Resources/body-map-license.txt). Its SVG paths use relative curves and arcs; the
// app only draws absolute M, L, C and Z, so everything is converted here once.
//
//   npm pack react-native-body-highlighter && tar xzf react-native-body-highlighter-*.tgz
//   npm run build:body -- --package package
import { readFile, writeFile } from 'node:fs/promises';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { parseArgs } from 'node:util';

const OUTPUT_URL = new URL('../ios/TitanTrack/Resources/body-map.json', import.meta.url);
const ARGUMENT_COUNT = { m: 2, l: 2, h: 1, v: 1, c: 6, s: 4, q: 4, t: 2, a: 7, z: 0 };

// "M1 2c.5.5 1-1" -> [['M', 1, 2], ['c', …]]. Arc flags may be glued to the next number ("a1 1 0 011 2").
export const parsePath = d => {
  const commands = [];
  let index = 0;
  const skip = () => { while (/[\s,]/.test(d[index] ?? '')) index += 1; };
  const number = () => {
    skip();
    const match = /^[+-]?(\d+\.?\d*|\.\d+)(e[+-]?\d+)?/i.exec(d.slice(index));
    if (!match) throw new Error(`Bad number at ${index} in ${d.slice(0, 40)}…`);
    index += match[0].length;
    return Number(match[0]);
  };
  const flag = () => { skip(); index += 1; return Number(d[index - 1]); };

  let letter = '';
  for (skip(); index < d.length; skip()) {
    if (/[a-z]/i.test(d[index])) { letter = d[index]; index += 1; }
    else if (letter === 'M') letter = 'L';
    else if (letter === 'm') letter = 'l';
    const count = ARGUMENT_COUNT[letter.toLowerCase()];
    const isArc = letter.toLowerCase() === 'a';
    commands.push([letter, ...Array.from({ length: count }, (_, i) => (isArc && (i === 3 || i === 4) ? flag() : number()))]);
  }
  return commands;
};

// SVG arc -> cubic curves, following the "endpoint to center" steps of the SVG specification (F.6.5).
const arcToCubics = (x1, y1, rx, ry, rotation, largeArc, sweep, x2, y2) => {
  if (rx === 0 || ry === 0) return [[x1, y1, x2, y2, x2, y2]];
  const angle = rotation * Math.PI / 180;
  const cos = Math.cos(angle);
  const sin = Math.sin(angle);
  const px = (cos * (x1 - x2) + sin * (y1 - y2)) / 2;
  const py = (cos * (y1 - y2) - sin * (x1 - x2)) / 2;
  const grow = Math.max(1, Math.sqrt((px / rx) ** 2 + (py / ry) ** 2));
  const [a, b] = [Math.abs(rx) * grow, Math.abs(ry) * grow];
  const denominator = (a * py) ** 2 + (b * px) ** 2;
  const factor = (largeArc === sweep ? -1 : 1) * Math.sqrt(Math.max(0, ((a * b) ** 2 - denominator) / denominator));
  const [ux, uy] = [factor * a * py / b, -factor * b * px / a];
  const [cx, cy] = [cos * ux - sin * uy + (x1 + x2) / 2, sin * ux + cos * uy + (y1 + y2) / 2];
  const start = Math.atan2((py - uy) / b, (px - ux) / a);
  let delta = Math.atan2((-py - uy) / b, (-px - ux) / a) - start;
  if (sweep && delta < 0) delta += 2 * Math.PI;
  if (!sweep && delta > 0) delta -= 2 * Math.PI;

  const parts = Math.max(1, Math.ceil(Math.abs(delta) / (Math.PI / 2) - 1e-9));
  const step = delta / parts;
  const k = 4 / 3 * Math.tan(step / 4);
  const place = (x, y) => [cx + cos * a * x - sin * b * y, cy + sin * a * x + cos * b * y];
  return Array.from({ length: parts }, (_, i) => {
    const [t0, t1] = [start + i * step, start + (i + 1) * step];
    return [
      ...place(Math.cos(t0) - k * Math.sin(t0), Math.sin(t0) + k * Math.cos(t0)),
      ...place(Math.cos(t1) + k * Math.sin(t1), Math.sin(t1) - k * Math.cos(t1)),
      ...place(Math.cos(t1), Math.sin(t1)),
    ];
  });
};

export const toAbsoluteCubics = d => {
  const output = [];
  let [x, y, startX, startY] = [0, 0, 0, 0];
  let control = null; // last control point, for the smooth commands S and T
  let previous = '';
  const emit = (letter, ...values) => output.push(letter, ...values.map(value => String(Number(value.toFixed(1)))));

  for (const [letter, ...raw] of parsePath(d)) {
    const type = letter.toUpperCase();
    const relative = letter !== type;
    const shift = (value, i) => value + (relative ? (i % 2 ? y : x) : 0);
    const reflect = kinds => (kinds.includes(previous) && control ? [2 * x - control[0], 2 * y - control[1]] : [x, y]);
    const cubic = (x1, y1, x2, y2, endX, endY) => { emit('C', x1, y1, x2, y2, endX, endY); [x, y] = [endX, endY]; };
    const quadratic = (qx, qy, endX, endY) => {
      cubic(x + 2 / 3 * (qx - x), y + 2 / 3 * (qy - y), endX + 2 / 3 * (qx - endX), endY + 2 / 3 * (qy - endY), endX, endY);
      control = [qx, qy];
    };

    if (type === 'Z') { output.push('Z'); [x, y] = [startX, startY]; }
    else if (type === 'M') { [x, y] = raw.map(shift); [startX, startY] = [x, y]; emit('M', x, y); }
    else if (type === 'L') { [x, y] = raw.map(shift); emit('L', x, y); }
    else if (type === 'H') { x = raw[0] + (relative ? x : 0); emit('L', x, y); }
    else if (type === 'V') { y = raw[0] + (relative ? y : 0); emit('L', x, y); }
    else if (type === 'C') { const p = raw.map(shift); cubic(...p); control = [p[2], p[3]]; }
    else if (type === 'S') { const p = raw.map(shift); cubic(...reflect('CS'), ...p); control = [p[0], p[1]]; }
    else if (type === 'Q') quadratic(...raw.map(shift));
    else if (type === 'T') quadratic(...reflect('QT'), ...raw.map(shift));
    else if (type === 'A') {
      const [endX, endY] = [raw[5], raw[6]].map(shift);
      for (const curve of arcToCubics(x, y, raw[0], raw[1], raw[2], raw[3], raw[4], endX, endY)) cubic(...curve);
    }
    previous = type;
  }
  return output.join(' ');
};

// Reads the package's data files as text; nothing from the package is executed.
export const readArtwork = source => source.split(/slug:\s*"/).slice(1).map(part => ({
  region: part.slice(0, part.indexOf('"')),
  path: [...part.matchAll(/"(m[^"]+)"/gi)].map(match => toAbsoluteCubics(match[1])).join(' '),
}));

const main = async () => {
  const { values } = parseArgs({ options: { package: { type: 'string' } } });
  if (!values.package) throw new Error('Pass --package <unpacked react-native-body-highlighter folder>.');
  const read = async file => readArtwork(await readFile(join(values.package, 'dist/assets', file), 'utf8'));
  const artwork = { front: await read('bodyFront.js'), back: await read('bodyBack.js') };
  await writeFile(OUTPUT_URL, `${JSON.stringify(artwork)}\n`);
  console.log(`Wrote ${artwork.front.length} front and ${artwork.back.length} back regions.`);
};

if (import.meta.url === pathToFileURL(process.argv[1] ?? '').href) await main();
