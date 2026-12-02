// FINORA Design Generator — plugin Figma lokal.
// Membangun design system (variabel warna terang & gelap, spacing, text style
// Inter, ikon, komponen) dan 12 layar aplikasi FINORA untuk mode terang dan
// gelap, seluruhnya sebagai layer yang bisa diedit.
//
// Cara pakai: Figma Desktop → Plugins → Development → Import plugin from
// manifest… → pilih manifest.json di folder ini → jalankan di file kosong.
// Aman dijalankan ulang: aset FINORA lama dihapus lalu dibuat ulang.

const W = 390;
const H = 844;
const FONT = 'Inter';

// ---------------------------------------------------------------- utilitas
function rgb(hex) {
  const h = hex.replace('#', '');
  return {
    r: parseInt(h.slice(0, 2), 16) / 255,
    g: parseInt(h.slice(2, 4), 16) / 255,
    b: parseInt(h.slice(4, 6), 16) / 255,
  };
}
function rgba(hex, a) {
  const c = rgb(hex);
  return { r: c.r, g: c.g, b: c.b, a: a };
}
function mixWhite(hex, t) {
  const c = rgb(hex);
  const m = (v) => Math.round((v + (1 - v) * t) * 255).toString(16).padStart(2, '0');
  return '#' + m(c.r) + m(c.g) + m(c.b);
}
function solid(hex, opacity) {
  return { type: 'SOLID', color: rgb(hex), opacity: opacity === undefined ? 1 : opacity };
}

const TOKENS = {
  'bg/page': ['#F7F8F3', '#0F1513', ['FRAME_FILL']],
  'bg/surface': ['#FFFFFF', '#1A2220', ['FRAME_FILL', 'SHAPE_FILL']],
  'bg/surface-high': ['#F2F4EE', '#232D2A', ['FRAME_FILL', 'SHAPE_FILL']],
  'bg/brand-soft': ['#E6EFE3', '#1F3A31', ['FRAME_FILL', 'SHAPE_FILL']],
  'text/primary': ['#202A26', '#E9EEEA', ['TEXT_FILL', 'SHAPE_FILL']],
  'text/muted': ['#66736D', '#9DAAA4', ['TEXT_FILL', 'SHAPE_FILL']],
  'text/on-primary': ['#FFFFFF', '#07211A', ['TEXT_FILL', 'SHAPE_FILL']],
  'text/on-brand': ['#FFFFFF', '#FFFFFF', ['TEXT_FILL', 'SHAPE_FILL']],
  'border/subtle': ['#E3E7DE', '#2E3A36', ['STROKE_COLOR', 'SHAPE_FILL']],
  'brand/primary': ['#123C32', '#8FC7A7', ['FRAME_FILL', 'SHAPE_FILL', 'TEXT_FILL', 'STROKE_COLOR']],
  'brand/forest': ['#123C32', '#123C32', ['FRAME_FILL', 'SHAPE_FILL', 'TEXT_FILL']],
  'brand/soft-green': ['#B9D7B0', '#B9D7B0', ['FRAME_FILL', 'SHAPE_FILL', 'TEXT_FILL']],
  'chart/expense': ['#B9D7B0', '#4E7A6A', ['SHAPE_FILL']],
  'chart/income': ['#123C32', '#B9D7B0', ['SHAPE_FILL']],
  'status/success': ['#16A34A', '#4ADE80', ['FRAME_FILL', 'SHAPE_FILL', 'TEXT_FILL']],
  'status/success-text': ['#15803D', '#4ADE80', ['TEXT_FILL', 'SHAPE_FILL']],
  'status/success-soft': ['#E3F5E9', '#143323', ['FRAME_FILL', 'SHAPE_FILL']],
  'status/warning': ['#F59E0B', '#FBBF24', ['FRAME_FILL', 'SHAPE_FILL', 'TEXT_FILL']],
  'status/warning-soft': ['#FEF3DC', '#3A2E10', ['FRAME_FILL', 'SHAPE_FILL']],
  'status/danger': ['#DC2626', '#F87171', ['FRAME_FILL', 'SHAPE_FILL', 'TEXT_FILL']],
  'status/danger-soft': ['#FDE4E4', '#3B1717', ['FRAME_FILL', 'SHAPE_FILL']],
};

const TEXT_STYLES = [
  ['FINORA/Display', 28, 'Bold', -0.6, 120],
  ['FINORA/Heading 1', 22, 'Bold', -0.4, 125],
  ['FINORA/Heading 2', 18, 'Semi Bold', -0.2, 130],
  ['FINORA/Title Medium', 16, 'Semi Bold', 0, 135],
  ['FINORA/Title Small', 14, 'Semi Bold', 0, 135],
  ['FINORA/Body Large', 16, 'Regular', 0, 150],
  ['FINORA/Body Medium', 14, 'Regular', 0, 145],
  ['FINORA/Caption', 12, 'Regular', 0, 140],
  ['FINORA/Label Medium', 13, 'Medium', 0, 120],
  ['FINORA/Label Small', 11, 'Medium', 0.2, 120],
];

const ICON_PATHS = {
  home: 'M10 20v-6h4v6h5v-8h3L12 3 2 12h3v8z',
  receipt: 'M18 17H6v-2h12v2zm0-4H6v-2h12v2zm0-4H6V7h12v2zM3 22l1.5-1.5L6 22l1.5-1.5L9 22l1.5-1.5L12 22l1.5-1.5L15 22l1.5-1.5L18 22l1.5-1.5L21 22V2l-1.5 1.5L18 2l-1.5 1.5L15 2l-1.5 1.5L12 2l-1.5 1.5L9 2 7.5 3.5 6 2 4.5 3.5 3 2v20z',
  pie: 'M11 2v20c-5.07-.5-9-4.79-9-10s3.93-9.5 9-10zm2.03 0v8.99H22c-.47-4.74-4.24-8.52-8.97-8.99zm0 11.01V22c4.74-.47 8.5-4.25 8.97-8.99h-8.97z',
  person: 'M12 12c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm0 2c-2.67 0-8 1.34-8 4v2h16v-2c0-2.66-5.33-4-8-4z',
  add: 'M19 13h-6v6h-2v-6H5v-2h6V5h2v6h6v2z',
  search: 'M15.5 14h-.79l-.28-.27C15.41 12.59 16 11.11 16 9.5 16 5.91 13.09 3 9.5 3S3 5.91 3 9.5 5.91 16 9.5 16c1.61 0 3.09-.59 4.23-1.57l.27.28v.79l5 4.99L20.49 19l-4.99-5zm-6 0C7.01 14 5 11.99 5 9.5S7.01 5 9.5 5 14 7.01 14 9.5 11.99 14 9.5 14z',
  chevronRight: 'M10 6 8.59 7.41 13.17 12l-4.58 4.59L10 18l6-6z',
  chevronLeft: 'M15.41 7.41 14 6l-6 6 6 6 1.41-1.41L10.83 12z',
  arrowUp: 'M4 12l1.41 1.41L11 7.83V20h2V7.83l5.58 5.59L20 12l-8-8-8 8z',
  arrowDown: 'M20 12l-1.41-1.41L13 16.17V4h-2v12.17l-5.58-5.59L4 12l8 8 8-8z',
  eye: 'M12 4.5C7 4.5 2.73 7.61 1 12c1.73 4.39 6 7.5 11 7.5s9.27-3.11 11-7.5c-1.73-4.39-6-7.5-11-7.5zM12 17c-2.76 0-5-2.24-5-5s2.24-5 5-5 5 2.24 5 5-2.24 5-5 5zm0-8c-1.66 0-3 1.34-3 3s1.34 3 3 3 3-1.34 3-3-1.34-3-3-3z',
  chart: 'M5 9.2h3V19H5zM10.6 5h2.8v14h-2.8zm5.6 8H19v6h-2.8z',
  trendUp: 'M16 6l2.29 2.29-4.88 4.88-4-4L2 16.59 3.41 18l6-6 4 4 6.3-6.29L22 12V6z',
  restaurant: 'M11 9H9V2H7v7H5V2H3v7c0 2.12 1.66 3.84 3.75 3.97V22h2.5v-9.03C11.34 12.84 13 11.12 13 9V2h-2v7zm5-3v8h2.5v8H21V2c-2.76 0-5 2.24-5 4z',
  motorcycle: 'M19.44 9.03L15.41 5H11v2h3.59l2 2H5c-2.8 0-5 2.2-5 5s2.2 5 5 5c2.46 0 4.45-1.69 4.9-4h1.65l2.77-2.77c-.21.54-.32 1.14-.32 1.77 0 2.8 2.2 5 5 5s5-2.2 5-5c0-2.65-1.97-4.77-4.56-4.97zM7.82 15C7.4 16.15 6.28 17 5 17c-1.63 0-3-1.37-3-3s1.37-3 3-3c1.28 0 2.4.85 2.82 2H5v2h2.82zM19 17c-1.66 0-3-1.34-3-3s1.34-3 3-3 3 1.34 3 3-1.34 3-3 3z',
  wifi: 'M1 9l2 2c4.97-4.97 13.03-4.97 18 0l2-2C16.93 2.93 7.08 2.93 1 9zm8 8l3 3 3-3c-1.65-1.66-4.34-1.66-6 0zm-4-4l2 2c2.76-2.76 7.24-2.76 10 0l2-2C15.14 9.14 8.87 9.14 5 13z',
  bolt: 'M7 2v11h3v9l7-12h-4l4-8z',
  bag: 'M18 6h-2c0-2.21-1.79-4-4-4S8 3.79 8 6H6c-1.1 0-2 .9-2 2v12c0 1.1.9 2 2 2h12c1.1 0 2-.9 2-2V8c0-1.1-.9-2-2-2zm-6-2c1.1 0 2 .9 2 2h-4c0-1.1.9-2 2-2zm6 16H6V8h2v2c0 .55.45 1 1 1s1-.45 1-1V8h4v2c0 .55.45 1 1 1s1-.45 1-1V8h2v12z',
  school: 'M5 13.18v4L12 21l7-3.82v-4L12 17l-7-3.82zM12 3L1 9l11 6 9-4.91V17h2V9L12 3z',
  wallet: 'M21 18v1c0 1.1-.9 2-2 2H5c-1.11 0-2-.9-2-2V5c0-1.1.89-2 2-2h14c1.1 0 2 .9 2 2v1h-9c-1.11 0-2 .9-2 2v8c0 1.1.89 2 2 2h9zm-9-2h10V8H12v8zm4-2.5c-.83 0-1.5-.67-1.5-1.5s.67-1.5 1.5-1.5 1.5.67 1.5 1.5-.67 1.5-1.5 1.5z',
  heart: 'M12 21.35l-1.45-1.32C5.4 15.36 2 12.28 2 8.5 2 5.42 4.42 3 7.5 3c1.74 0 3.41.81 4.5 2.09C13.09 3.81 14.76 3 16.5 3 19.58 3 22 5.42 22 8.5c0 3.78-3.4 6.86-8.55 11.54L12 21.35z',
  laptop: 'M20 18c1.1 0 1.99-.9 1.99-2L22 6c0-1.1-.9-2-2-2H4c-1.1 0-2 .9-2 2v10c0 1.1.9 2 2 2H0v2h24v-2h-4zM4 6h16v10H4V6z',
  tune: 'M3 17v2h6v-2H3zM3 5v2h10V5H3zm10 16v-2h8v-2h-8v-2h-2v6h2zM7 9v2H3v2h4v2h2V9H7zm14 4v-2H11v2h10zm-6-4h2V7h4V5h-4V3h-2v6z',
  settings: 'M19.14 12.94c.04-.3.06-.61.06-.94 0-.32-.02-.64-.07-.94l2.03-1.58c.18-.14.23-.41.12-.61l-1.92-3.32c-.12-.22-.37-.29-.59-.22l-2.39.96c-.5-.38-1.03-.7-1.62-.94l-.36-2.54c-.04-.24-.24-.41-.48-.41h-3.84c-.24 0-.43.17-.47.41l-.36 2.54c-.59.24-1.13.57-1.62.94l-2.39-.96c-.22-.08-.47 0-.59.22L2.74 8.87c-.12.21-.08.47.12.61l2.03 1.58c-.05.3-.09.63-.09.94s.02.64.07.94l-2.03 1.58c-.18.14-.23.41-.12.61l1.92 3.32c.12.22.37.29.59.22l2.39-.96c.5.38 1.03.7 1.62.94l.36 2.54c.05.24.24.41.48.41h3.84c.24 0 .44-.17.47-.41l.36-2.54c.59-.24 1.13-.56 1.62-.94l2.39.96c.22.08.47 0 .59-.22l1.92-3.32c.12-.22.07-.47-.12-.61l-2.01-1.58zM12 15.6c-1.98 0-3.6-1.62-3.6-3.6s1.62-3.6 3.6-3.6 3.6 1.62 3.6 3.6-1.62 3.6-3.6 3.6z',
  moon: 'M12 3c-4.97 0-9 4.03-9 9s4.03 9 9 9 9-4.03 9-9c0-.46-.04-.92-.1-1.36-.98 1.37-2.58 2.26-4.4 2.26-2.98 0-5.4-2.42-5.4-5.4 0-1.81.89-3.42 2.26-4.4-.44-.06-.9-.1-1.36-.1z',
  logout: 'M17 7l-1.41 1.41L18.17 11H8v2h10.17l-2.58 2.58L17 17l5-5zM4 5h8V3H4c-1.1 0-2 .9-2 2v14c0 1.1.9 2 2 2h8v-2H4V5z',
  edit: 'M3 17.25V21h3.75L17.81 9.94l-3.75-3.75L3 17.25zM20.71 7.04c.39-.39.39-1.02 0-1.41l-2.34-2.34a.9959.9959 0 0 0-1.41 0l-1.83 1.83 3.75 3.75 1.83-1.83z',
  trash: 'M6 19c0 1.1.9 2 2 2h8c1.1 0 2-.9 2-2V7H6v12zM19 4h-3.5l-1-1h-5l-1 1H5v2h14V4z',
  calendar: 'M20 3h-1V1h-2v2H7V1H5v2H4c-1.1 0-2 .9-2 2v16c0 1.1.9 2 2 2h16c1.1 0 2-.9 2-2V5c0-1.1-.9-2-2-2zm0 18H4V8h16v13z',
  bell: 'M12 22c1.1 0 2-.9 2-2h-4c0 1.1.89 2 2 2zm6-6v-5c0-3.07-1.64-5.64-4.5-6.32V4c0-.83-.67-1.5-1.5-1.5s-1.5.67-1.5 1.5v.68C7.63 5.36 6 7.92 6 11v5l-2 2v1h16v-1l-2-2z',
  check: 'M9 16.17L4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41z',
  close: 'M19 6.41L17.59 5 12 10.59 6.41 5 5 6.41 10.59 12 5 17.59 6.41 19 12 13.41 17.59 19 19 17.59 13.41 12z',
  warning: 'M1 21h22L12 2 1 21zm12-3h-2v-2h2v2zm0-4h-2v-4h2v4z',
  bulb: 'M9 21c0 .55.45 1 1 1h4c.55 0 1-.45 1-1v-1H9v1zm3-19C8.14 2 5 5.14 5 9c0 2.38 1.19 4.47 3 5.74V17c0 .55.45 1 1 1h6c.55 0 1-.45 1-1v-2.26c1.81-1.27 3-3.36 3-5.74 0-3.86-3.14-7-7-7z',
  qr: 'M3 11h8V3H3v8zm2-6h4v4H5V5zM3 21h8v-8H3v8zm2-6h4v4H5v-4zM13 3v8h8V3h-8zm6 6h-4V5h4v4zm-6 4h2v2h-2zm2 2h2v2h-2zm-2 2h2v2h-2zm4 0h2v2h-2zm2 2h2v2h-2zm0-4h2v2h-2zm2-2h2v2h-2z',
  payments: 'M19 14V6c0-1.1-.9-2-2-2H3c-1.1 0-2 .9-2 2v8c0 1.1.9 2 2 2h14c1.1 0 2-.9 2-2zm-9-1c-1.66 0-3-1.34-3-3s1.34-3 3-3 3 1.34 3 3-1.34 3-3 3zm13-6v11c0 1.1-.9 2-2 2H4v-2h17V7h2z',
  movie: 'M18 4l2 4h-3l-2-4h-2l2 4h-3l-2-4H8l2 4H7L5 4H4c-1.1 0-1.99.9-1.99 2L2 18c0 1.1.9 2 2 2h16c1.1 0 2-.9 2-2V4h-4z',
  health: 'M19 3H5c-1.1 0-1.99.9-1.99 2L3 19c0 1.1.9 2 2 2h14c1.1 0 2-.9 2-2V5c0-1.1-.9-2-2-2zm-1 11h-4v4h-4v-4H6v-4h4V6h4v4h4v4z',
  more: 'M6 10c-1.1 0-2 .9-2 2s.9 2 2 2 2-.9 2-2-.9-2-2-2zm12 0c-1.1 0-2 .9-2 2s.9 2 2 2 2-.9 2-2-.9-2-2-2zm-6 0c-1.1 0-2 .9-2 2s.9 2 2 2 2-.9 2-2-.9-2-2-2z',
  lock: 'M18 8h-1V6c0-2.76-2.24-5-5-5S7 3.24 7 6v2H6c-1.1 0-2 .9-2 2v10c0 1.1.9 2 2 2h12c1.1 0 2-.9 2-2V10c0-1.1-.9-2-2-2zm-6 9c-1.1 0-2-.9-2-2s.9-2 2-2 2 .9 2 2-.9 2-2 2zm3.1-9H8.9V6c0-1.71 1.39-3.1 3.1-3.1 1.71 0 3.1 1.39 3.1 3.1v2z',
  mail: 'M20 4H4c-1.1 0-1.99.9-1.99 2L2 18c0 1.1.9 2 2 2h16c1.1 0 2-.9 2-2V6c0-1.1-.9-2-2-2zm0 4l-8 5-8-5V6l8 5 8-5v2z',
  store: 'M20 4H4v2h16V4zm1 10v-2l-1-5H4l-1 5v2h1v6h10v-6h4v6h2v-6h1zm-9 4H6v-4h6v4z',
  gift: 'M20 6h-2.18c.11-.31.18-.65.18-1 0-1.66-1.34-3-3-3-1.05 0-1.96.54-2.5 1.35l-.5.67-.5-.68C10.96 2.54 10.05 2 9 2 7.34 2 6 3.34 6 5c0 .35.07.69.18 1H4c-1.11 0-1.99.89-1.99 2L2 19c0 1.11.89 2 2 2h16c1.11 0 2-.89 2-2V8c0-1.11-.89-2-2-2zm-5-2c.55 0 1 .45 1 1s-.45 1-1 1-1-.45-1-1 .45-1 1-1zM9 4c.55 0 1 .45 1 1s-.45 1-1 1-1-.45-1-1 .45-1 1-1zm11 15H4v-2h16v2zm0-5H4V8h5.08L7 10.83 8.62 12 11 8.76l1-1.36 1 1.36L15.38 12 17 10.83 14.92 8H20v6z',
  bank: 'M4 10v7h3v-7H4zm6 0v7h3v-7h-3zM2 22h19v-3H2v3zm14-12v7h3v-7h-3zm-4.5-9L2 6v2h19V6l-9.5-5z',
};

// Kategori (nama, ikon, warna)
const CAT = {
  makanan: ['Makanan & Minuman', 'restaurant', '#EA580C'],
  transportasi: ['Transportasi', 'motorcycle', '#2563EB'],
  belanja: ['Belanja', 'bag', '#DB2777'],
  pendidikan: ['Pendidikan', 'school', '#7C3AED'],
  pulsa: ['Pulsa & Internet', 'wifi', '#0E7490'],
  listrik: ['Tagihan Listrik', 'bolt', '#F59E0B'],
  rumah: ['Kebutuhan Rumah', 'home', '#A16207'],
  kesehatan: ['Kesehatan', 'health', '#DC2626'],
  hiburan: ['Hiburan', 'movie', '#16A34A'],
  sedekah: ['Sedekah & Donasi', 'heart', '#123C32'],
  lainnyaExp: ['Lainnya', 'more', '#64748B'],
  gaji: ['Gaji', 'payments', '#123C32'],
  uangSaku: ['Uang Saku', 'wallet', '#2F7D5B'],
  usaha: ['Hasil Usaha', 'store', '#0E7490'],
  freelance: ['Freelance', 'laptop', '#2563EB'],
  beasiswa: ['Beasiswa', 'school', '#7C3AED'],
  bonus: ['Bonus', 'trendUp', '#F59E0B'],
  hadiah: ['Hadiah', 'gift', '#DB2777'],
};

// ------------------------------------------------------------- state global
const V = { light: {}, dark: {} };
const TS = {};
const ICON = {};
const C = { light: {}, dark: {} };

function paint(theme, token) {
  const v = V[theme][token];
  if (!v) throw new Error('Token tidak ditemukan: ' + token);
  return figma.variables.setBoundVariableForPaint(
    { type: 'SOLID', color: { r: 0, g: 0, b: 0 } }, 'color', v);
}
function fill(node, theme, token) { node.fills = [paint(theme, token)]; return node; }
function stroke(node, theme, token, w) {
  node.strokes = [paint(theme, token)];
  node.strokeWeight = w || 1;
  node.strokeAlign = 'INSIDE';
  return node;
}

function frame(dir, o) {
  o = o || {};
  const f = figma.createFrame();
  f.name = o.name || 'Frame';
  f.fills = [];
  f.clipsContent = false;
  if (dir) {
    f.layoutMode = dir;
    f.primaryAxisSizingMode = 'AUTO';
    f.counterAxisSizingMode = 'AUTO';
    f.itemSpacing = o.gap || 0;
    const p = o.pad === undefined ? 0 : o.pad;
    const [pt, pr, pb, pl] = Array.isArray(p)
      ? (p.length === 2 ? [p[0], p[1], p[0], p[1]] : p)
      : [p, p, p, p];
    f.paddingTop = pt; f.paddingRight = pr; f.paddingBottom = pb; f.paddingLeft = pl;
    if (o.align) f.counterAxisAlignItems = o.align;
    if (o.justify) f.primaryAxisAlignItems = o.justify;
  }
  if (o.radius !== undefined) f.cornerRadius = o.radius;
  if (o.w !== undefined || o.h !== undefined) {
    f.resize(o.w || 100, o.h || 100);
    if (dir) {
      if (o.w !== undefined) {
        if (dir === 'HORIZONTAL') f.primaryAxisSizingMode = 'FIXED';
        else f.counterAxisSizingMode = 'FIXED';
      }
      if (o.h !== undefined) {
        if (dir === 'VERTICAL') f.primaryAxisSizingMode = 'FIXED';
        else f.counterAxisSizingMode = 'FIXED';
      }
    }
  }
  return f;
}
function put(parent, child, o) {
  o = o || {};
  parent.appendChild(child);
  if (o.fillW) child.layoutSizingHorizontal = 'FILL';
  if (o.fillH) child.layoutSizingVertical = 'FILL';
  if (o.grow) child.layoutGrow = 1;
  return child;
}

async function text(str, style, theme, token, o) {
  o = o || {};
  const t = figma.createText();
  const def = TEXT_STYLES.find((s) => s[0] === 'FINORA/' + style);
  t.fontName = { family: FONT, style: def ? def[2] : 'Regular' };
  t.characters = str;
  await t.setTextStyleIdAsync(TS[style].id);
  if (o.color) t.fills = [solid(o.color, o.opacity)];
  else fill(t, theme, token || 'text/primary');
  if (o.align) t.textAlignHorizontal = o.align;
  t.name = o.name || str.slice(0, 32);
  return t;
}
async function textFill(parent, str, style, theme, token, o) {
  const t = await text(str, style, theme, token, o);
  parent.appendChild(t);
  t.layoutSizingHorizontal = 'FILL';
  t.textAutoResize = 'HEIGHT';
  return t;
}

function icon(name, color, size) {
  const inst = ICON[name].createInstance();
  inst.name = 'Icon';
  if (size && size !== 24) inst.rescale(size / 24);
  recolor(inst, color);
  return inst;
}
function recolor(node, color) {
  const vectors = node.findAll((n) => n.type === 'VECTOR');
  for (const v of vectors) v.fills = [color];
}

function categoryAvatar(theme, catKey, size) {
  size = size || 44;
  const [name, ic, col] = CAT[catKey];
  const box = frame('HORIZONTAL', { name: 'Avatar', w: size, h: size, radius: Math.round(size * 0.32), align: 'CENTER', justify: 'CENTER' });
  box.fills = [solid(col, theme === 'dark' ? 0.22 : 0.12)];
  const fg = theme === 'dark' ? mixWhite(col, 0.35) : col;
  box.appendChild(icon(ic, solid(fg), size * 0.5));
  box.name = 'Avatar · ' + name;
  return box;
}

function textKey(comp, node, label) {
  const key = comp.addComponentProperty(label, 'TEXT', node.characters);
  node.componentPropertyReferences = { characters: key };
  return key;
}
function addSetTextProps(set, map) {
  const keys = {};
  for (const name of Object.keys(map)) {
    const nodes = map[name];
    const key = set.addComponentProperty(name, 'TEXT', nodes[0].characters);
    for (const n of nodes) n.componentPropertyReferences = { characters: key };
    keys[name] = key;
  }
  return keys;
}
function rupiah(n) {
  const s = String(Math.abs(n)).replace(/\B(?=(\d{3})+(?!\d))/g, '.');
  return (n < 0 ? '-' : '') + 'Rp' + s;
}
function setText(inst, entry, values) {
  const props = {};
  for (const k of Object.keys(values)) props[entry.props[k]] = values[k];
  inst.setProperties(props);
  return inst;
}
function swapAvatar(inst, theme, catKey) {
  const av = inst.findOne((n) => n.name.indexOf('Avatar') === 0);
  if (!av) return;
  const [, ic, col] = CAT[catKey];
  av.fills = [solid(col, theme === 'dark' ? 0.22 : 0.12)];
  const ico = av.findOne((n) => n.type === 'INSTANCE' && n.name === 'Icon');
  if (ico) {
    ico.swapComponent(ICON[ic]);
    recolor(ico, solid(theme === 'dark' ? mixWhite(col, 0.35) : col));
  }
}

// ------------------------------------------------------------ fondasi
async function cleanUp() {
  for (const c of await figma.variables.getLocalVariableCollectionsAsync()) {
    if (c.name.indexOf('FINORA') === 0) c.remove();
  }
  for (const s of await figma.getLocalTextStylesAsync()) {
    if (s.name.indexOf('FINORA/') === 0) s.remove();
  }
}

async function getPage(name, first) {
  let p = figma.root.children.find((x) => x.name === name);
  if (!p) {
    if (first && figma.root.children.length === 1 && figma.root.children[0].children.length === 0) {
      p = figma.root.children[0];
      p.name = name;
    } else {
      p = figma.createPage();
      p.name = name;
    }
  }
  await p.loadAsync();
  for (const ch of [...p.children]) ch.remove();
  return p;
}

async function createTokens() {
  for (const [theme, idx, title] of [['light', 0, 'FINORA Light'], ['dark', 1, 'FINORA Dark']]) {
    const col = figma.variables.createVariableCollection(title);
    col.renameMode(col.modes[0].modeId, theme === 'light' ? 'Light' : 'Dark');
    for (const [name, def] of Object.entries(TOKENS)) {
      const v = figma.variables.createVariable(name, col, 'COLOR');
      v.setValueForMode(col.modes[0].modeId, rgb(def[idx]));
      v.scopes = def[2];
      V[theme][name] = v;
    }
  }
  const sp = figma.variables.createVariableCollection('FINORA Spacing');
  sp.renameMode(sp.modes[0].modeId, 'Default');
  for (const [n, val, sc] of [
    ['space/xxs', 4, ['GAP']], ['space/xs', 8, ['GAP']], ['space/sm', 12, ['GAP']],
    ['space/md', 16, ['GAP']], ['space/page', 20, ['GAP']], ['space/xl', 24, ['GAP']],
    ['space/xxl', 32, ['GAP']], ['radius/sm', 10, ['CORNER_RADIUS']], ['radius/md', 14, ['CORNER_RADIUS']],
    ['radius/lg', 20, ['CORNER_RADIUS']], ['radius/xl', 28, ['CORNER_RADIUS']],
  ]) {
    const v = figma.variables.createVariable(n, sp, 'FLOAT');
    v.setValueForMode(sp.modes[0].modeId, val);
    v.scopes = sc;
  }
  for (const [name, size, style, ls, lh] of TEXT_STYLES) {
    await figma.loadFontAsync({ family: FONT, style: style });
    const t = figma.createTextStyle();
    t.name = name;
    t.fontName = { family: FONT, style: style };
    t.fontSize = size;
    t.letterSpacing = { unit: 'PIXELS', value: ls };
    t.lineHeight = { unit: 'PERCENT', value: lh };
    TS[name.replace('FINORA/', '')] = t;
  }
}

function createIcons(page) {
  const holder = frame('HORIZONTAL', { name: 'Ikon (24px)', gap: 16, pad: 24, radius: 20 });
  holder.layoutWrap = 'WRAP';
  holder.resize(1100, 100);
  holder.primaryAxisSizingMode = 'FIXED';
  holder.counterAxisSpacing = 16;
  holder.fills = [solid('#FFFFFF')];
  for (const [name, d] of Object.entries(ICON_PATHS)) {
    const svg = '<svg width="24" height="24" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg"><path d="' + d + '" fill="#202A26"/></svg>';
    const f = figma.createNodeFromSvg(svg);
    const comp = figma.createComponent();
    comp.name = 'Icon/' + name;
    comp.resize(24, 24);
    comp.fills = [];
    for (const ch of [...f.children]) {
      comp.appendChild(ch);
      if ('constraints' in ch) ch.constraints = { horizontal: 'SCALE', vertical: 'SCALE' };
    }
    f.remove();
    holder.appendChild(comp);
    ICON[name] = comp;
  }
  page.appendChild(holder);
  return holder;
}

// -------------------------------------------------------------- komponen
async function buildComponents(theme, page, x, y) {
  const T = theme;
  const col = frame('VERTICAL', { name: 'Komponen — ' + (T === 'light' ? 'Terang' : 'Gelap'), gap: 32, pad: 32, radius: 24 });
  fill(col, T, 'bg/page');
  col.x = x; col.y = y;
  page.appendChild(col);
  col.appendChild(await text('Komponen · ' + (T === 'light' ? 'Mode Terang' : 'Mode Gelap'), 'Heading 1', T));
  const reg = (key, comp, props) => { C[T][key] = { comp: comp, props: props }; };

  // Primary Button
  {
    const c = figma.createComponent();
    c.name = 'Button/Primary';
    c.layoutMode = 'HORIZONTAL'; c.primaryAxisAlignItems = 'CENTER'; c.counterAxisAlignItems = 'CENTER';
    c.primaryAxisSizingMode = 'FIXED'; c.counterAxisSizingMode = 'FIXED'; c.resize(350, 54);
    c.cornerRadius = 14; c.itemSpacing = 8; fill(c, T, 'brand/primary');
    const t = await text('Simpan Transaksi', 'Title Medium', T, 'text/on-primary');
    c.appendChild(t);
    reg('btnPrimary', c, { label: textKey(c, t, 'Label') });
    col.appendChild(c);
    c.description = 'Tombol utama FINORA (PrimaryButton, varian filled). Tinggi 54, radius 14.';
  }
  // Outlined Button
  {
    const c = figma.createComponent();
    c.name = 'Button/Outlined';
    c.layoutMode = 'HORIZONTAL'; c.primaryAxisAlignItems = 'CENTER'; c.counterAxisAlignItems = 'CENTER';
    c.primaryAxisSizingMode = 'FIXED'; c.counterAxisSizingMode = 'FIXED'; c.resize(350, 54);
    c.cornerRadius = 14; c.itemSpacing = 8; fill(c, T, 'bg/surface'); stroke(c, T, 'border/subtle');
    const t = await text('Coba dengan Akun Demo', 'Title Medium', T, 'text/primary');
    c.appendChild(t);
    reg('btnOutlined', c, { label: textKey(c, t, 'Label') });
    col.appendChild(c);
    c.description = 'Tombol sekunder (PrimaryButton varian outlined).';
  }
  // Input Field
  {
    const c = figma.createComponent();
    c.name = 'Input Field';
    c.layoutMode = 'VERTICAL'; c.itemSpacing = 8; c.primaryAxisSizingMode = 'AUTO';
    c.counterAxisSizingMode = 'FIXED'; c.resize(350, 80); c.fills = [];
    const label = await text('Email', 'Label Medium', T, 'text/primary');
    c.appendChild(label);
    const box = frame('HORIZONTAL', { name: 'Field', gap: 10, pad: [0, 16], h: 52, align: 'CENTER', radius: 14 });
    fill(box, T, 'bg/surface'); stroke(box, T, 'border/subtle');
    put(c, box, { fillW: true });
    box.appendChild(icon('mail', paint(T, 'text/muted'), 20));
    const ph = await text('nama@email.com', 'Body Large', T, 'text/muted');
    put(box, ph, { grow: true });
    reg('input', c, { label: textKey(c, label, 'Label'), value: textKey(c, ph, 'Value') });
    col.appendChild(c);
    c.description = 'AppInputField: label selalu terlihat di atas field.';
  }
  // Transaction Item
  {
    const c = figma.createComponent();
    c.name = 'Transaction Item';
    c.layoutMode = 'HORIZONTAL'; c.itemSpacing = 12; c.counterAxisAlignItems = 'CENTER';
    c.paddingTop = 10; c.paddingBottom = 10; c.paddingLeft = 8; c.paddingRight = 8;
    c.primaryAxisSizingMode = 'FIXED'; c.counterAxisSizingMode = 'AUTO'; c.resize(342, 64); c.fills = [];
    c.appendChild(categoryAvatar(T, 'makanan'));
    const mid = frame('VERTICAL', { name: 'Teks', gap: 2 });
    put(c, mid, { grow: true });
    const title = await textFill(mid, 'Makan di warung', 'Title Small', T);
    const sub = await textFill(mid, 'Makanan & Minuman • Tunai', 'Caption', T, 'text/muted');
    const amt = await text('-Rp15.000', 'Title Small', T, 'text/primary');
    c.appendChild(amt);
    reg('txItem', c, { title: textKey(c, title, 'Judul'), sub: textKey(c, sub, 'Keterangan'), amount: textKey(c, amt, 'Nominal') });
    col.appendChild(c);
    c.description = 'TransactionItem: avatar kategori, catatan, "Kategori • Metode", nominal bertanda.';
  }
  // Balance Card
  {
    const c = figma.createComponent();
    c.name = 'Balance Card';
    c.layoutMode = 'VERTICAL'; c.itemSpacing = 4;
    c.paddingTop = 20; c.paddingBottom = 20; c.paddingLeft = 20; c.paddingRight = 20;
    c.primaryAxisSizingMode = 'AUTO'; c.counterAxisSizingMode = 'FIXED'; c.resize(350, 200);
    c.cornerRadius = 28; c.clipsContent = true;
    c.fills = [{
      type: 'GRADIENT_LINEAR',
      gradientTransform: [[0.8, 0.6, 0], [-0.6, 0.8, 0.3]],
      gradientStops: [
        { position: 0, color: rgba('#123C32', 1) },
        { position: 1, color: rgba(T === 'light' ? '#1E5A4A' : '#0B2A22', 1) },
      ],
    }];
    c.effects = [{ type: 'DROP_SHADOW', color: rgba('#123C32', 0.18), offset: { x: 0, y: 12 }, radius: 24, spread: 0, visible: true, blendMode: 'NORMAL' }];
    const deco = figma.createEllipse(); deco.resize(140, 140); deco.fills = [solid('#B9D7B0', 0.08)];
    c.appendChild(deco); deco.layoutPositioning = 'ABSOLUTE'; deco.x = 246; deco.y = -48; deco.name = 'Ornamen';
    const top = frame('HORIZONTAL', { name: 'Header', align: 'CENTER' });
    put(c, top, { fillW: true });
    const lbl = await text('Total Saldo', 'Body Medium', T, null, { color: '#FFFFFF', opacity: 0.8 });
    put(top, lbl, { grow: true });
    top.appendChild(icon('eye', solid('#FFFFFF', 0.85), 20));
    const bal = await text('Rp2.828.000', 'Display', T, null, { color: '#FFFFFF' });
    c.appendChild(bal);
    const cap = await text('Per Jumat, 13 November 2026', 'Caption', T, null, { color: '#FFFFFF', opacity: 0.7 });
    c.appendChild(cap);
    const gapF = frame(null, { name: 'Spacer', w: 10, h: 14 }); c.appendChild(gapF);
    const row = frame('HORIZONTAL', { name: 'Mini stats', gap: 12 });
    put(c, row, { fillW: true });
    const keys = {};
    for (const [ic, label, val, k] of [['trendUp', 'Selisih bulan ini', '+Rp912.000', 'net'], ['wallet', 'Rasio tabungan', '54%', 'rate']]) {
      const m = frame('HORIZONTAL', { name: 'Mini stat', gap: 8, pad: 12, radius: 14, align: 'CENTER' });
      m.fills = [solid('#FFFFFF', 0.08)];
      m.strokes = [solid('#FFFFFF', 0.1)]; m.strokeWeight = 1; m.strokeAlign = 'INSIDE';
      put(row, m, { grow: true });
      const dot = frame('HORIZONTAL', { name: 'Dot', w: 28, h: 28, radius: 14, align: 'CENTER', justify: 'CENTER' });
      dot.fills = [solid('#B9D7B0', 0.9)];
      dot.appendChild(icon(ic, solid('#123C32'), 16));
      m.appendChild(dot);
      const tc = frame('VERTICAL', { name: 'Teks', gap: 2 });
      put(m, tc, { grow: true });
      const l = await textFill(tc, label, 'Label Small', T, null, { color: '#FFFFFF', opacity: 0.7 });
      const v = await textFill(tc, val, 'Title Small', T, null, { color: '#FFFFFF' });
      keys[k] = textKey(c, v, k === 'net' ? 'Selisih' : 'Rasio');
      void l;
    }
    reg('balance', c, { balance: textKey(c, bal, 'Saldo'), caption: textKey(c, cap, 'Caption'), net: keys.net, rate: keys.rate });
    col.appendChild(c);
    c.description = 'BalanceCard: gradasi Forest Green, Total Saldo, selisih & rasio tabungan bulan ini.';
  }
  // Summary cards
  for (const [key, label, ic, tok, soft, val] of [
    ['incomeCard', 'Pemasukan', 'arrowDown', 'status/success', 'status/success-soft', 'Rp1.700.000'],
    ['expenseCard', 'Pengeluaran', 'arrowUp', 'status/danger', 'status/danger-soft', 'Rp788.000'],
  ]) {
    const c = figma.createComponent();
    c.name = key === 'incomeCard' ? 'Income Card' : 'Expense Card';
    c.layoutMode = 'VERTICAL'; c.itemSpacing = 12; c.paddingTop = 16; c.paddingBottom = 16; c.paddingLeft = 16; c.paddingRight = 16;
    c.primaryAxisSizingMode = 'AUTO'; c.counterAxisSizingMode = 'FIXED'; c.resize(169, 100);
    c.cornerRadius = 20; fill(c, T, 'bg/surface'); stroke(c, T, 'border/subtle');
    const r = frame('HORIZONTAL', { name: 'Header', gap: 8, align: 'CENTER' });
    put(c, r, { fillW: true });
    const b = frame('HORIZONTAL', { name: 'Ikon', w: 36, h: 36, radius: 10, align: 'CENTER', justify: 'CENTER' });
    fill(b, T, soft); b.appendChild(icon(ic, paint(T, tok), 20)); r.appendChild(b);
    const l = await text(label, 'Caption', T, 'text/muted'); put(r, l, { grow: true });
    const v = await text(val, 'Heading 2', T); v.fontName = { family: FONT, style: 'Bold' }; c.appendChild(v);
    const cap = await text('November 2026', 'Label Small', T, 'text/muted'); c.appendChild(cap);
    reg(key, c, { amount: textKey(c, v, 'Nominal'), caption: textKey(c, cap, 'Caption') });
    col.appendChild(c);
    c.description = key === 'incomeCard' ? 'IncomeCard (SummaryCard).' : 'ExpenseCard (SummaryCard).';
  }
  // Budget Progress Card — set varian status
  {
    const variants = [];
    const tn = { Kategori: [], Rincian: [], Persen: [], Sisa: [] };
    for (const [status, tok, soft, label, ratio] of [
      ['Aman', 'brand/primary', 'bg/brand-soft', 'Masih aman', 0.5],
      ['Hampir habis', 'status/warning', 'status/warning-soft', 'Anggaran hampir habis', 0.86],
      ['Terlampaui', 'status/danger', 'status/danger-soft', 'Anggaran terlampaui', 1],
    ]) {
      const c = figma.createComponent();
      c.name = 'Status=' + status;
      c.layoutMode = 'VERTICAL'; c.itemSpacing = 12; c.paddingTop = 16; c.paddingBottom = 16; c.paddingLeft = 16; c.paddingRight = 16;
      c.primaryAxisSizingMode = 'AUTO'; c.counterAxisSizingMode = 'FIXED'; c.resize(350, 130);
      c.cornerRadius = 20; fill(c, T, 'bg/surface'); stroke(c, T, 'border/subtle');
      const r = frame('HORIZONTAL', { name: 'Header', gap: 12, align: 'CENTER' });
      put(c, r, { fillW: true });
      r.appendChild(categoryAvatar(T, 'makanan', 40));
      const tc = frame('VERTICAL', { name: 'Teks', gap: 2 }); put(r, tc, { grow: true });
      const n = await textFill(tc, 'Makanan & Minuman', 'Title Small', T);
      const d = await textFill(tc, 'Rp99.000 dari Rp400.000', 'Caption', T, 'text/muted');
      const p = await text('25%', 'Title Small', T, tok); p.fontName = { family: FONT, style: 'Bold' }; r.appendChild(p);
      const track = frame('HORIZONTAL', { name: 'Progress', h: 8, radius: 999 });
      fill(track, T, soft); put(c, track, { fillW: true });
      const bar = figma.createRectangle(); bar.name = 'Bar'; bar.resize(Math.round(318 * ratio), 8); bar.cornerRadius = 999; fill(bar, T, tok);
      track.appendChild(bar);
      const foot = frame('HORIZONTAL', { name: 'Footer', align: 'CENTER' }); put(c, foot, { fillW: true });
      const badge = frame('HORIZONTAL', { name: 'Lencana', gap: 4, pad: [4, 8], radius: 999, align: 'CENTER' });
      fill(badge, T, soft);
      badge.appendChild(icon(status === 'Aman' ? 'check' : 'warning', paint(T, tok), 14));
      badge.appendChild(await text(label, 'Label Small', T, tok));
      put(foot, badge);
      const spacer = frame(null, { name: 'Spacer', w: 1, h: 1 }); put(foot, spacer, { grow: true });
      const rem = await text('Sisa Rp301.000', 'Label Medium', T, status === 'Terlampaui' ? 'status/danger' : 'text/muted'); foot.appendChild(rem);
      tn.Kategori.push(n); tn.Rincian.push(d); tn.Persen.push(p); tn.Sisa.push(rem);
      variants.push(c);
      col.appendChild(c);
    }
    const set = figma.combineAsVariants(variants, col);
    set.name = 'Budget Progress Card';
    set.layoutMode = 'VERTICAL'; set.itemSpacing = 16; set.paddingTop = 16; set.paddingLeft = 16; set.paddingRight = 16; set.paddingBottom = 16;
    set.primaryAxisSizingMode = 'AUTO'; set.counterAxisSizingMode = 'AUTO';
    set.description = 'BudgetProgressCard dengan status Aman / Hampir habis / Terlampaui.';
    const k = addSetTextProps(set, tn);
    C[T].budget = { set: set, props: { name: k.Kategori, detail: k.Rincian, percent: k.Persen, remaining: k.Sisa } };
  }
  // Bottom Navigation — set varian tab aktif
  {
    const tabs = [['Beranda', 'home'], ['Transaksi', 'receipt'], ['Anggaran', 'pie'], ['Profil', 'person']];
    const variants = [];
    for (const [active] of tabs) {
      const c = figma.createComponent();
      c.name = 'Aktif=' + active;
      c.layoutMode = 'HORIZONTAL'; c.primaryAxisSizingMode = 'FIXED'; c.counterAxisSizingMode = 'FIXED';
      c.resize(W, 80); c.paddingTop = 10; c.paddingBottom = 18; c.counterAxisAlignItems = 'CENTER';
      fill(c, T, 'bg/surface');
      c.strokes = [paint(T, 'border/subtle')]; c.strokeTopWeight = 1; c.strokeBottomWeight = 0; c.strokeLeftWeight = 0; c.strokeRightWeight = 0;
      for (const [label, ic] of tabs) {
        const on = label === active;
        const item = frame('VERTICAL', { name: label, gap: 4, align: 'CENTER' });
        put(c, item, { grow: true });
        const pill = frame('HORIZONTAL', { name: 'Indikator', w: 64, h: 32, radius: 16, align: 'CENTER', justify: 'CENTER' });
        if (on) fill(pill, T, 'bg/brand-soft');
        pill.appendChild(icon(ic, paint(T, on ? 'brand/primary' : 'text/muted'), 24));
        item.appendChild(pill);
        const t = await text(label, 'Label Small', T, on ? 'brand/primary' : 'text/muted');
        t.fontSize = 12; t.fontName = { family: FONT, style: on ? 'Semi Bold' : 'Medium' };
        item.appendChild(t);
      }
      variants.push(c);
      col.appendChild(c);
    }
    const set = figma.combineAsVariants(variants, col);
    set.name = 'Bottom Navigation';
    set.layoutMode = 'VERTICAL'; set.itemSpacing = 12; set.paddingTop = 12; set.paddingBottom = 12; set.paddingLeft = 12; set.paddingRight = 12;
    set.primaryAxisSizingMode = 'AUTO'; set.counterAxisSizingMode = 'AUTO';
    set.description = 'FinoraBottomNav: Beranda, Transaksi, Anggaran, Profil.';
    C[T].nav = { set: set };
  }
  // Chip (pilihan)
  {
    const variants = [];
    const labels = [];
    for (const sel of ['Ya', 'Tidak']) {
      const c = figma.createComponent();
      c.name = 'Terpilih=' + sel;
      c.layoutMode = 'HORIZONTAL'; c.primaryAxisSizingMode = 'AUTO'; c.counterAxisSizingMode = 'AUTO';
      c.paddingTop = 8; c.paddingBottom = 8; c.paddingLeft = 14; c.paddingRight = 14; c.cornerRadius = 999; c.itemSpacing = 6; c.counterAxisAlignItems = 'CENTER';
      fill(c, T, sel === 'Ya' ? 'bg/brand-soft' : 'bg/surface');
      stroke(c, T, sel === 'Ya' ? 'brand/primary' : 'border/subtle');
      const t = await text('Tunai', 'Label Medium', T, sel === 'Ya' ? 'brand/primary' : 'text/primary');
      c.appendChild(t);
      labels.push(t);
      variants.push(c); col.appendChild(c);
    }
    const set = figma.combineAsVariants(variants, col);
    set.name = 'Chip';
    set.layoutMode = 'HORIZONTAL'; set.itemSpacing = 12; set.paddingTop = 12; set.paddingBottom = 12; set.paddingLeft = 12; set.paddingRight = 12;
    set.primaryAxisSizingMode = 'AUTO'; set.counterAxisSizingMode = 'AUTO';
    const key = addSetTextProps(set, { Label: labels }).Label;
    C[T].chip = { set: set, key: key };
  }
  // Settings Row
  {
    const c = figma.createComponent();
    c.name = 'Settings Row';
    c.layoutMode = 'HORIZONTAL'; c.itemSpacing = 12; c.counterAxisAlignItems = 'CENTER';
    c.paddingTop = 12; c.paddingBottom = 12; c.paddingLeft = 16; c.paddingRight = 16;
    c.primaryAxisSizingMode = 'FIXED'; c.counterAxisSizingMode = 'AUTO'; c.resize(350, 64); c.fills = [];
    const b = frame('HORIZONTAL', { name: 'Avatar · ikon', w: 36, h: 36, radius: 10, align: 'CENTER', justify: 'CENTER' });
    fill(b, T, 'bg/brand-soft'); b.appendChild(icon('settings', paint(T, 'brand/primary'), 20)); c.appendChild(b);
    const tc = frame('VERTICAL', { name: 'Teks', gap: 2 }); put(c, tc, { grow: true });
    const t = await textFill(tc, 'Pengaturan lainnya', 'Title Small', T);
    const s = await textFill(tc, 'Data, ambang peringatan, tentang aplikasi', 'Caption', T, 'text/muted');
    const tr = icon('chevronRight', paint(T, 'text/muted'), 22); tr.name = 'Trailing'; c.appendChild(tr);
    reg('settingsRow', c, { title: textKey(c, t, 'Judul'), sub: textKey(c, s, 'Subjudul') });
    col.appendChild(c);
  }
  // Empty state
  {
    const c = figma.createComponent();
    c.name = 'Empty State';
    c.layoutMode = 'VERTICAL'; c.itemSpacing = 12; c.counterAxisAlignItems = 'CENTER';
    c.paddingTop = 32; c.paddingBottom = 32; c.paddingLeft = 24; c.paddingRight = 24;
    c.primaryAxisSizingMode = 'AUTO'; c.counterAxisSizingMode = 'FIXED'; c.resize(350, 200); c.cornerRadius = 20;
    fill(c, T, 'bg/surface'); stroke(c, T, 'border/subtle');
    const circ = frame('HORIZONTAL', { name: 'Ilustrasi', w: 88, h: 88, radius: 44, align: 'CENTER', justify: 'CENTER' });
    fill(circ, T, 'bg/brand-soft'); circ.appendChild(icon('receipt', paint(T, 'brand/primary'), 38)); c.appendChild(circ);
    const t = await textFill(c, 'Belum ada transaksi', 'Title Medium', T, 'text/primary', { align: 'CENTER' });
    const m = await textFill(c, 'Catat pemasukan atau pengeluaran pertamamu, misalnya uang saku atau makan siang di warung.', 'Body Medium', T, 'text/muted', { align: 'CENTER' });
    reg('empty', c, { title: textKey(c, t, 'Judul'), message: textKey(c, m, 'Pesan') });
    col.appendChild(c);
  }
  // FAB
  {
    const c = figma.createComponent();
    c.name = 'FAB / Tambah';
    c.layoutMode = 'HORIZONTAL'; c.primaryAxisAlignItems = 'CENTER'; c.counterAxisAlignItems = 'CENTER';
    c.primaryAxisSizingMode = 'FIXED'; c.counterAxisSizingMode = 'FIXED'; c.resize(56, 56); c.cornerRadius = 28;
    fill(c, T, 'brand/forest');
    c.effects = [{ type: 'DROP_SHADOW', color: rgba('#000000', 0.18), offset: { x: 0, y: 4 }, radius: 12, spread: 0, visible: true, blendMode: 'NORMAL' }];
    c.appendChild(icon('add', solid('#FFFFFF'), 28));
    reg('fab', c, {});
    col.appendChild(c);
  }
  // Status bar
  {
    const c = figma.createComponent();
    c.name = 'Status Bar';
    c.layoutMode = 'HORIZONTAL'; c.primaryAxisSizingMode = 'FIXED'; c.counterAxisSizingMode = 'FIXED';
    c.resize(W, 44); c.paddingLeft = 28; c.paddingRight = 24; c.counterAxisAlignItems = 'CENTER'; c.fills = [];
    const t = await text('09.41', 'Title Small', T); put(c, t, { grow: true });
    c.appendChild(icon('wifi', paint(T, 'text/primary'), 16));
    const batt = frame('HORIZONTAL', { name: 'Baterai', w: 26, h: 12, radius: 3 }); stroke(batt, T, 'text/primary', 1.2);
    const lvl = figma.createRectangle(); lvl.resize(18, 8); lvl.cornerRadius = 2; fill(lvl, T, 'text/primary');
    batt.paddingLeft = 2; batt.paddingTop = 2; batt.appendChild(lvl);
    c.itemSpacing = 6; c.appendChild(batt);
    reg('statusBar', c, {});
    col.appendChild(c);
  }
  return col;
}

function inst(theme, key) { return C[theme][key].comp.createInstance(); }
function budgetInst(theme, status) {
  const set = C[theme].budget.set;
  const v = set.children.find((c) => c.name === 'Status=' + status) || set.defaultVariant;
  return v.createInstance();
}
function navInst(theme, active) {
  const set = C[theme].nav.set;
  return (set.children.find((c) => c.name === 'Aktif=' + active) || set.defaultVariant).createInstance();
}
function chipInst(theme, label, selected) {
  const set = C[theme].chip.set;
  const v = set.children.find((c) => c.name === 'Terpilih=' + (selected ? 'Ya' : 'Tidak'));
  const i = v.createInstance();
  i.setProperties({ [C[theme].chip.key]: label });
  return i;
}

// --------------------------------------------------------------- layar
function screen(theme, name, x, y, page, bg) {
  const s = figma.createFrame();
  s.name = name;
  s.resize(W, H);
  s.x = x; s.y = y;
  s.clipsContent = true;
  if (bg) s.fills = [solid(bg)]; else fill(s, theme, 'bg/page');
  page.appendChild(s);
  return s;
}
function body(s, theme, o) {
  o = o || {};
  const b = frame('VERTICAL', { name: 'Konten', gap: o.gap === undefined ? 16 : o.gap, pad: o.pad || [8, 20, 120, 20], w: W });
  s.appendChild(b);
  b.x = 0; b.y = 44;
  b.primaryAxisSizingMode = 'AUTO';
  const sb = inst(theme, 'statusBar'); s.appendChild(sb); sb.x = 0; sb.y = 0;
  return b;
}
function bottomBar(s, theme, active, fab) {
  const n = navInst(theme, active); n.name = 'Bottom Navigation'; s.appendChild(n); n.x = 0; n.y = H - 80;
  if (fab) { const f = inst(theme, 'fab'); f.name = 'FAB'; s.appendChild(f); f.x = W - 20 - 56; f.y = H - 80 - 72; }
}
async function appBar(parent, theme, title, o) {
  o = o || {};
  const r = frame('HORIZONTAL', { name: 'App Bar', gap: 8, align: 'CENTER', h: 52 });
  put(parent, r, { fillW: true });
  if (o.back) r.appendChild(icon(o.back, paint(theme, 'text/primary'), 24));
  const t = await text(title, 'Heading 2', theme); put(r, t, { grow: true });
  for (const a of o.actions || []) r.appendChild(icon(a, paint(theme, 'text/primary'), 24));
  return r;
}
function card(theme, o) {
  o = o || {};
  const c = frame('VERTICAL', { name: o.name || 'Card', gap: o.gap === undefined ? 12 : o.gap, pad: o.pad === undefined ? 16 : o.pad, radius: 20 });
  fill(c, theme, 'bg/surface'); stroke(c, theme, 'border/subtle');
  return c;
}
async function sectionHeader(parent, theme, title, action, subtitle) {
  const r = frame('HORIZONTAL', { name: 'Section Header', align: 'CENTER' });
  put(parent, r, { fillW: true });
  const col = frame('VERTICAL', { name: 'Judul', gap: 2 }); put(r, col, { grow: true });
  col.appendChild(await text(title, 'Title Medium', theme));
  if (subtitle) col.appendChild(await text(subtitle, 'Caption', theme, 'text/muted'));
  if (action) r.appendChild(await text(action, 'Label Medium', theme, 'brand/primary'));
  return r;
}
function txItem(theme, cat, title, sub, amount, income) {
  const i = inst(theme, 'txItem');
  setText(i, C[theme].txItem, { title: title, sub: sub, amount: amount });
  swapAvatar(i, theme, cat);
  if (income) {
    const amt = i.findAll((n) => n.type === 'TEXT').pop();
    amt.fills = [paint(theme, 'status/success-text')];
  }
  return i;
}
async function barChart(parent, theme, buckets, maxVal, height, selected) {
  const wrap = frame('VERTICAL', { name: 'Grafik Arus Kas', gap: 8 });
  put(parent, wrap, { fillW: true });
  const legend = frame('HORIZONTAL', { name: 'Legenda', gap: 16, align: 'CENTER' });
  put(wrap, legend, { fillW: true });
  for (const [lbl, tok] of [['Pemasukan', 'chart/income'], ['Pengeluaran', 'chart/expense']]) {
    const it = frame('HORIZONTAL', { name: lbl, gap: 6, align: 'CENTER' });
    const sw = figma.createRectangle(); sw.resize(10, 10); sw.cornerRadius = 3; fill(sw, theme, tok); it.appendChild(sw);
    it.appendChild(await text(lbl, 'Label Medium', theme));
    legend.appendChild(it);
  }
  const row = frame('HORIZONTAL', { name: 'Batang', gap: 4, h: height + 22 });
  row.counterAxisAlignItems = 'MAX';
  put(wrap, row, { fillW: true });
  for (let i = 0; i < buckets.length; i++) {
    const b = buckets[i];
    const colm = frame('VERTICAL', { name: b[0], gap: 6, align: 'CENTER' });
    colm.primaryAxisAlignItems = 'MAX';
    put(row, colm, { grow: true, fillH: true });
    if (i === selected) { fill(colm, theme, 'bg/brand-soft'); colm.cornerRadius = 10; }
    const bars = frame('HORIZONTAL', { name: 'Pasangan', gap: 4 });
    bars.counterAxisAlignItems = 'MAX';
    colm.appendChild(bars);
    for (const [val, tok] of [[b[1], 'chart/income'], [b[2], 'chart/expense']]) {
      const r = figma.createRectangle();
      r.name = tok === 'chart/income' ? 'Pemasukan' : 'Pengeluaran';
      r.resize(12, Math.max(2, Math.round(height * val / maxVal)));
      r.topLeftRadius = 6; r.topRightRadius = 6;
      fill(r, theme, tok);
      if (val === 0) r.opacity = 0.25;
      bars.appendChild(r);
    }
    colm.appendChild(await text(b[0], 'Label Small', theme, 'text/muted'));
  }
  return wrap;
}
function donut(theme, slices, size) {
  const holder = figma.createFrame();
  holder.name = 'Grafik Donat';
  holder.resize(size, size);
  holder.fills = [];
  const total = slices.reduce((s, x) => s + x[0], 0);
  const track = figma.createEllipse(); track.resize(size, size);
  track.arcData = { startingAngle: 0, endingAngle: Math.PI * 2, innerRadius: 0.76 };
  fill(track, theme, 'bg/surface-high'); holder.appendChild(track);
  let start = -Math.PI / 2;
  for (const [val, color] of slices) {
    const sweep = Math.PI * 2 * val / total;
    const e = figma.createEllipse(); e.resize(size, size);
    e.arcData = { startingAngle: start, endingAngle: start + sweep - 0.035, innerRadius: 0.76 };
    e.fills = [solid(color)];
    holder.appendChild(e);
    start += sweep;
  }
  return holder;
}

// ---- 1. Splash
async function splash(theme, page, x, y) {
  const s = screen(theme, '01 · Splash', x, y, page, '#123C32');
  const c1 = figma.createEllipse(); c1.resize(260, 260); c1.x = 210; c1.y = -80; c1.fills = [solid('#B9D7B0', 0.08)]; s.appendChild(c1);
  const c2 = figma.createEllipse(); c2.resize(300, 300); c2.x = -80; c2.y = 620; c2.fills = [solid('#B9D7B0', 0.08)]; s.appendChild(c2);
  const center = frame('VERTICAL', { name: 'Logo', gap: 20, align: 'CENTER', w: W });
  s.appendChild(center); center.y = 300; center.x = 0;
  const mark = logoMark(96, true); center.appendChild(mark);
  const name = await text('FINORA', 'Heading 1', theme, null, { color: '#FFFFFF' });
  name.fontSize = 26; name.letterSpacing = { unit: 'PIXELS', value: 6 }; center.appendChild(name);
  center.appendChild(await text('Take Control of Your Money.', 'Body Medium', theme, null, { color: '#B9D7B0' }));
  const foot = await text('Catat keuangan harian dengan mudah', 'Caption', theme, null, { color: '#FFFFFF', opacity: 0.7, align: 'CENTER' });
  s.appendChild(foot); foot.x = (W - foot.width) / 2; foot.y = H - 60;
  return s;
}
function logoMark(size, inverted) {
  const bg = inverted ? '#B9D7B0' : '#123C32';
  const fg = inverted ? '#123C32' : '#B9D7B0';
  const f = figma.createFrame(); f.name = 'Logo FINORA'; f.resize(size, size); f.cornerRadius = size * 0.3; f.fills = [solid(bg)];
  const rr = (x, y, w, h, r) => { const n = figma.createRectangle(); n.x = x * size; n.y = y * size; n.resize(w * size, h * size); n.cornerRadius = r * size; n.fills = [solid(fg)]; f.appendChild(n); };
  rr(0.30, 0.24, 0.13, 0.52, 0.06); rr(0.30, 0.24, 0.40, 0.12, 0.06); rr(0.30, 0.44, 0.28, 0.11, 0.055);
  const leaf = figma.createVector();
  leaf.vectorPaths = [{ windingRule: 'NONZERO', data: 'M ' + 0.62 * size + ' ' + 0.76 * size + ' Q ' + 0.62 * size + ' ' + 0.56 * size + ' ' + 0.78 * size + ' ' + 0.52 * size + ' Q ' + 0.80 * size + ' ' + 0.72 * size + ' ' + 0.62 * size + ' ' + 0.76 * size + ' Z' }];
  leaf.fills = [solid(fg)];
  f.appendChild(leaf);
  return f;
}

// ---- 2. Onboarding
async function onboarding(theme, page, x, y) {
  const s = screen(theme, '02 · Onboarding', x, y, page);
  const b = body(s, theme, { pad: [12, 20, 24, 20], gap: 0 });
  const top = frame('HORIZONTAL', { name: 'Header', align: 'CENTER', h: 48 }); put(b, top, { fillW: true });
  const lg = frame('HORIZONTAL', { name: 'Logo', gap: 10, align: 'CENTER' }); lg.appendChild(logoMark(32, false));
  const word = await text('FINORA', 'Title Medium', theme); word.fontName = { family: FONT, style: 'Bold' }; word.letterSpacing = { unit: 'PIXELS', value: 1.5 }; lg.appendChild(word);
  put(top, lg, { grow: true });
  top.appendChild(await text('Lewati', 'Label Medium', theme, 'brand/primary'));
  const ill = frame(null, { name: 'Ilustrasi', w: 280, h: 280 });
  const outer = figma.createEllipse(); outer.resize(280, 280); fill(outer, theme, 'bg/brand-soft'); ill.appendChild(outer);
  const inner = figma.createEllipse(); inner.resize(174, 174); inner.x = 53; inner.y = 53; inner.fills = [solid('#B9D7B0', 0.55)]; ill.appendChild(inner);
  const core = frame('HORIZONTAL', { name: 'Ikon', w: 100, h: 100, radius: 28, align: 'CENTER', justify: 'CENTER' });
  core.fills = [solid('#123C32')]; core.x = 90; core.y = 90; core.appendChild(icon('wallet', solid('#B9D7B0'), 48)); ill.appendChild(core);
  const bub = async (title, val, ic, bx, by, pos) => {
    const c = card(theme, { name: 'Gelembung', gap: 8, pad: [10, 12] }); c.layoutMode = 'HORIZONTAL'; c.counterAxisAlignItems = 'CENTER'; c.cornerRadius = 14;
    c.effects = [{ type: 'DROP_SHADOW', color: rgba('#123C32', 0.08), offset: { x: 0, y: 6 }, radius: 16, spread: 0, visible: true, blendMode: 'NORMAL' }];
    const ib = frame('HORIZONTAL', { name: 'Ikon', w: 28, h: 28, radius: 8, align: 'CENTER', justify: 'CENTER' }); fill(ib, theme, 'bg/brand-soft');
    ib.appendChild(icon(ic, paint(theme, 'brand/primary'), 16)); c.appendChild(ib);
    const tc = frame('VERTICAL', { name: 'Teks' }); c.appendChild(tc);
    tc.appendChild(await text(title, 'Label Small', theme, 'text/muted'));
    const v = await text(val, 'Label Medium', theme, pos ? 'status/success-text' : 'text/primary'); v.fontName = { family: FONT, style: 'Bold' }; tc.appendChild(v);
    ill.appendChild(c); c.x = bx; c.y = by;
  };
  await bub('Uang saku', '+Rp1.500.000', 'wallet', -10, 20, true);
  await bub('Makan di warung', '-Rp15.000', 'restaurant', 140, 220, false);
  const q = frame('HORIZONTAL', { name: 'Chip QRIS', pad: [6, 12], radius: 999 }); q.fills = [solid('#123C32')];
  q.appendChild(await text('QRIS', 'Label Medium', theme, null, { color: '#FFFFFF' })); ill.appendChild(q); q.x = 222; q.y = 120;
  const sp1 = frame(null, { name: 'Spacer', w: 10, h: 56 }); b.appendChild(sp1);
  const illWrap = frame('VERTICAL', { name: 'Ilustrasi wrap', align: 'CENTER' }); put(b, illWrap, { fillW: true }); illWrap.appendChild(ill);
  const sp2 = frame(null, { name: 'Spacer', w: 10, h: 40 }); b.appendChild(sp2);
  await textFill(b, 'Catat Pemasukan & Pengeluaran', 'Heading 1', theme, 'text/primary', { align: 'CENTER' });
  const sp3 = frame(null, { name: 'Spacer', w: 10, h: 12 }); b.appendChild(sp3);
  await textFill(b, 'Dari uang saku, gaji, hasil usaha, sampai jajan di warung — semua tercatat rapi dalam Rupiah.', 'Body Large', theme, 'text/muted', { align: 'CENTER' });
  const sp4 = frame(null, { name: 'Spacer', w: 10, h: 72 }); b.appendChild(sp4);
  const dots = frame('HORIZONTAL', { name: 'Indikator', gap: 8, justify: 'CENTER' }); put(b, dots, { fillW: true });
  for (let i = 0; i < 3; i++) { const d = figma.createRectangle(); d.resize(i === 0 ? 24 : 8, 8); d.cornerRadius = 4; fill(d, theme, i === 0 ? 'brand/primary' : 'border/subtle'); dots.appendChild(d); }
  const sp5 = frame(null, { name: 'Spacer', w: 10, h: 20 }); b.appendChild(sp5);
  const btn = inst(theme, 'btnPrimary'); setText(btn, C[theme].btnPrimary, { label: 'Lanjut' }); put(b, btn, { fillW: true });
  return s;
}

// ---- 3. Login
async function login(theme, page, x, y) {
  const s = screen(theme, '03 · Masuk', x, y, page);
  const b = body(s, theme, { pad: [24, 20, 24, 20], gap: 16 });
  const lg = frame('HORIZONTAL', { name: 'Logo', gap: 10, align: 'CENTER' }); lg.appendChild(logoMark(36, false));
  const word = await text('FINORA', 'Heading 2', theme); word.letterSpacing = { unit: 'PIXELS', value: 1.5 }; word.fontName = { family: FONT, style: 'Bold' }; lg.appendChild(word);
  b.appendChild(lg);
  b.appendChild(frame(null, { name: 'Spacer', w: 10, h: 16 }));
  await textFill(b, 'Selamat datang kembali', 'Heading 1', theme);
  await textFill(b, 'Masuk untuk melanjutkan catatan keuanganmu.', 'Body Medium', theme, 'text/muted');
  const e = inst(theme, 'input'); setText(e, C[theme].input, { label: 'Email', value: 'nadia@finora.id' }); put(b, e, { fillW: true });
  const p = inst(theme, 'input'); setText(p, C[theme].input, { label: 'Kata sandi', value: '••••••••' }); put(b, p, { fillW: true });
  const pi = p.findOne((n) => n.type === 'INSTANCE' && n.name === 'Icon'); if (pi) { pi.swapComponent(ICON.lock); recolor(pi, paint(theme, 'text/muted')); }
  b.appendChild(frame(null, { name: 'Spacer', w: 10, h: 8 }));
  const btn = inst(theme, 'btnPrimary'); setText(btn, C[theme].btnPrimary, { label: 'Masuk' }); put(b, btn, { fillW: true });
  const demo = inst(theme, 'btnOutlined'); setText(demo, C[theme].btnOutlined, { label: 'Coba dengan Akun Demo' }); put(b, demo, { fillW: true });
  await textFill(b, 'Akun demo: nadia@finora.id • finora123\nData demo hanya contoh untuk mencoba aplikasi, bukan data keuangan sungguhan.', 'Caption', theme, 'text/muted', { align: 'CENTER' });
  b.appendChild(frame(null, { name: 'Spacer', w: 10, h: 24 }));
  const r = frame('HORIZONTAL', { name: 'Daftar', gap: 6, justify: 'CENTER' }); put(b, r, { fillW: true });
  r.appendChild(await text('Belum punya akun?', 'Body Medium', theme));
  r.appendChild(await text('Daftar', 'Title Small', theme, 'brand/primary'));
  return s;
}

// ---- 4. Register
async function register(theme, page, x, y) {
  const s = screen(theme, '04 · Daftar', x, y, page);
  const b = body(s, theme, { pad: [16, 20, 24, 20], gap: 14 });
  await textFill(b, 'Buat akun baru', 'Heading 1', theme);
  await textFill(b, 'Data tersimpan aman di perangkatmu, tanpa perlu internet.', 'Body Medium', theme, 'text/muted');
  const n = inst(theme, 'input'); setText(n, C[theme].input, { label: 'Nama lengkap', value: 'Rizky Pratama' }); put(b, n, { fillW: true });
  const ni = n.findOne((x2) => x2.type === 'INSTANCE' && x2.name === 'Icon'); if (ni) { ni.swapComponent(ICON.person); recolor(ni, paint(theme, 'text/muted')); }
  const e = inst(theme, 'input'); setText(e, C[theme].input, { label: 'Email', value: 'rizky@email.com' }); put(b, e, { fillW: true });
  b.appendChild(await text('Status', 'Label Medium', theme));
  const chips = frame('HORIZONTAL', { name: 'Status', gap: 8 }); chips.layoutWrap = 'WRAP'; chips.counterAxisSpacing = 8; put(b, chips, { fillW: true });
  [['Mahasiswa / Pelajar', false], ['Pekerja / Karyawan', true], ['Pelaku Usaha', false], ['Lainnya', false]].forEach(([l, sel]) => chips.appendChild(chipInst(theme, l, sel)));
  for (const lbl of ['Kata sandi', 'Ulangi kata sandi']) {
    const p = inst(theme, 'input'); setText(p, C[theme].input, { label: lbl, value: '••••••••' }); put(b, p, { fillW: true });
    const pi = p.findOne((x2) => x2.type === 'INSTANCE' && x2.name === 'Icon'); if (pi) { pi.swapComponent(ICON.lock); recolor(pi, paint(theme, 'text/muted')); }
  }
  const btn = inst(theme, 'btnPrimary'); setText(btn, C[theme].btnPrimary, { label: 'Daftar' }); put(b, btn, { fillW: true });
  const r = frame('HORIZONTAL', { name: 'Masuk', gap: 6, justify: 'CENTER' }); put(b, r, { fillW: true });
  r.appendChild(await text('Sudah punya akun?', 'Body Medium', theme));
  r.appendChild(await text('Masuk', 'Title Small', theme, 'brand/primary'));
  return s;
}

// ---- 5. Beranda
async function dashboard(theme, page, x, y) {
  const s = screen(theme, '05 · Beranda', x, y, page);
  const b = body(s, theme, { gap: 16 });
  const head = frame('HORIZONTAL', { name: 'Sapaan', gap: 12, align: 'CENTER' }); put(b, head, { fillW: true });
  const av = frame('HORIZONTAL', { name: 'Avatar', w: 46, h: 46, radius: 23, align: 'CENTER', justify: 'CENTER' });
  av.fills = [solid('#123C32')]; av.strokes = [solid('#B9D7B0', 0.8)]; av.strokeWeight = 2;
  av.appendChild(await text('NP', 'Title Small', theme, null, { color: '#FFFFFF' })); head.appendChild(av);
  const g = frame('VERTICAL', { name: 'Teks' }); put(head, g, { grow: true });
  g.appendChild(await text('Selamat siang,', 'Caption', theme, 'text/muted'));
  g.appendChild(await text('Nadia', 'Heading 2', theme));
  const st = frame('HORIZONTAL', { name: 'Statistik', w: 44, h: 44, radius: 22, align: 'CENTER', justify: 'CENTER' }); fill(st, theme, 'bg/brand-soft');
  st.appendChild(icon('chart', paint(theme, 'brand/primary'), 22)); head.appendChild(st);
  const bal = inst(theme, 'balance'); put(b, bal, { fillW: true });
  // banner peringatan
  const ban = frame('HORIZONTAL', { name: 'Banner anggaran', gap: 12, pad: 12, radius: 14, align: 'CENTER' }); fill(ban, theme, 'status/warning-soft');
  put(b, ban, { fillW: true });
  ban.appendChild(icon('warning', paint(theme, 'status/warning'), 22));
  const bt = frame('VERTICAL', { name: 'Teks', gap: 2 }); put(ban, bt, { grow: true });
  await textFill(bt, 'Anggaran hampir habis', 'Title Small', theme, 'status/warning');
  await textFill(bt, 'Cek kategori Kebutuhan Rumah, Pulsa & Internet.', 'Caption', theme);
  ban.appendChild(icon('chevronRight', paint(theme, 'status/warning'), 20));
  // kartu ringkasan
  const row = frame('HORIZONTAL', { name: 'Ringkasan bulan ini', gap: 12 }); put(b, row, { fillW: true });
  const ic = inst(theme, 'incomeCard'); put(row, ic, { grow: true });
  const ec = inst(theme, 'expenseCard'); put(row, ec, { grow: true });
  // aksi cepat
  const qa = frame('HORIZONTAL', { name: 'Aksi cepat' }); put(b, qa, { fillW: true });
  for (const [ico, lbl] of [['payments', 'Pemasukan'], ['bag', 'Pengeluaran'], ['chart', 'Statistik'], ['pie', 'Anggaran']]) {
    const it = frame('VERTICAL', { name: lbl, gap: 8, align: 'CENTER' }); put(qa, it, { grow: true });
    const bx = frame('HORIZONTAL', { name: 'Tombol', w: 54, h: 54, radius: 20, align: 'CENTER', justify: 'CENTER' });
    fill(bx, theme, 'bg/surface'); stroke(bx, theme, 'border/subtle'); bx.appendChild(icon(ico, paint(theme, 'brand/primary'), 24)); it.appendChild(bx);
    it.appendChild(await text(lbl, 'Label Medium', theme));
  }
  // grafik
  const gc = card(theme, { name: 'Arus Kas 6 Bulan' }); put(b, gc, { fillW: true });
  await sectionHeader(gc, theme, 'Arus Kas 6 Bulan', 'Statistik', 'Ketuk batang untuk detail');
  await barChart(gc, theme, [['Jun', 0, 0], ['Jul', 0, 0], ['Agu', 0, 0], ['Sep', 3250000, 2453000], ['Okt', 2250000, 1131000], ['Nov', 1700000, 788000]], 3250000, 120, 5);
  // tips
  const tip = frame('HORIZONTAL', { name: 'Tips hari ini', gap: 12, pad: 16, radius: 20 }); fill(tip, theme, 'bg/brand-soft'); put(b, tip, { fillW: true });
  tip.appendChild(icon('bulb', paint(theme, 'brand/primary'), 24));
  const tt = frame('VERTICAL', { name: 'Teks', gap: 2 }); put(tip, tt, { grow: true });
  await textFill(tt, 'Tips hari ini', 'Title Small', theme);
  await textFill(tt, 'Catat jajan kecil seperti kopi & parkir — totalnya sering mengejutkan.', 'Body Medium', theme);
  // transaksi terbaru
  await sectionHeader(b, theme, 'Transaksi Terbaru', 'Lihat semua');
  const list = card(theme, { name: 'Daftar transaksi', gap: 0, pad: 4 }); put(b, list, { fillW: true });
  for (const t of [
    ['transportasi', 'Bensin motor', 'Transportasi • Tunai • 13 Nov', '-Rp25.000'],
    ['transportasi', 'Parkir', 'Transportasi • Tunai • 13 Nov', '-Rp2.000'],
    ['belanja', 'Sandal & kaos kaki', 'Belanja • QRIS • 12 Nov', '-Rp85.000'],
    ['makanan', 'Makan di warung', 'Makanan & Minuman • Tunai • 12 Nov', '-Rp15.000'],
    ['hadiah', 'Hadiah lomba desain', 'Hadiah • DANA • 10 Nov', '+Rp200.000', true],
  ]) { const i = txItem(theme, t[0], t[1], t[2], t[3], t[4]); put(list, i, { fillW: true }); }
  bottomBar(s, theme, 'Beranda', true);
  return s;
}

// ---- 6. Transaksi
async function transactions(theme, page, x, y) {
  const s = screen(theme, '06 · Transaksi', x, y, page);
  const b = body(s, theme, { gap: 12 });
  await appBar(b, theme, 'Transaksi', { actions: ['tune'] });
  const sr = frame('HORIZONTAL', { name: 'Pencarian', gap: 10, pad: [0, 16], h: 52, radius: 14, align: 'CENTER' });
  fill(sr, theme, 'bg/surface'); stroke(sr, theme, 'border/subtle'); put(b, sr, { fillW: true });
  sr.appendChild(icon('search', paint(theme, 'text/muted'), 22));
  const ph = await text('Cari catatan, kategori, atau nominal', 'Body Medium', theme, 'text/muted'); put(sr, ph, { grow: true });
  const seg = frame('HORIZONTAL', { name: 'Segmen jenis', radius: 14 }); stroke(seg, theme, 'border/subtle'); fill(seg, theme, 'bg/surface'); seg.clipsContent = true; put(b, seg, { fillW: true });
  for (const [lbl, on] of [['Semua', true], ['Pemasukan', false], ['Pengeluaran', false]]) {
    const it = frame('HORIZONTAL', { name: lbl, h: 42, align: 'CENTER', justify: 'CENTER' }); put(seg, it, { grow: true });
    if (on) fill(it, theme, 'brand/primary');
    it.appendChild(await text(lbl, 'Label Medium', theme, on ? 'text/on-primary' : 'text/primary'));
  }
  const sum = frame('HORIZONTAL', { name: 'Ringkasan hasil', pad: [10, 16], radius: 14, align: 'CENTER' }); fill(sum, theme, 'bg/brand-soft'); put(b, sum, { fillW: true });
  const sl = await text('88 transaksi', 'Label Medium', theme); put(sum, sl, { grow: true });
  const sv = await text('+Rp7.200.000  -Rp4.372.000', 'Label Medium', theme); sv.fontName = { family: FONT, style: 'Semi Bold' }; sum.appendChild(sv);
  const groups = [
    ['Hari ini', '-Rp27.000', false, [['transportasi', 'Bensin motor', 'Transportasi • Tunai', '-Rp25.000'], ['transportasi', 'Parkir', 'Transportasi • Tunai', '-Rp2.000']]],
    ['Kemarin', '-Rp100.000', false, [['belanja', 'Sandal & kaos kaki', 'Belanja • QRIS', '-Rp85.000'], ['makanan', 'Makan di warung', 'Makanan & Minuman • Tunai', '-Rp15.000']]],
    ['Rabu, 11 November 2026', '-Rp50.000', false, [['hiburan', 'Nonton bioskop', 'Hiburan • ShopeePay', '-Rp50.000']]],
    ['Selasa, 10 November 2026', '+Rp185.000', true, [['hadiah', 'Hadiah lomba desain', 'Hadiah • DANA', '+Rp200.000', true], ['makanan', 'Makan di warung', 'Makanan & Minuman • Tunai', '-Rp15.000']]],
  ];
  for (const [label, net, pos, items] of groups) {
    const gh = frame('HORIZONTAL', { name: 'Grup · ' + label, align: 'CENTER' }); put(b, gh, { fillW: true });
    const gl = await text(label, 'Label Medium', theme, 'text/muted'); put(gh, gl, { grow: true });
    gh.appendChild(await text(net, 'Label Medium', theme, pos ? 'status/success-text' : 'status/danger'));
    const list = card(theme, { name: 'Daftar · ' + label, gap: 0, pad: 4 }); put(b, list, { fillW: true });
    for (const t of items) { const i = txItem(theme, t[0], t[1], t[2], t[3], t[4]); put(list, i, { fillW: true }); }
  }
  bottomBar(s, theme, 'Transaksi', true);
  return s;
}

// ---- 7. Tambah Transaksi
async function addTransaction(theme, page, x, y) {
  const s = screen(theme, '07 · Tambah Transaksi', x, y, page);
  const b = body(s, theme, { gap: 12, pad: [0, 20, 120, 20] });
  await appBar(b, theme, 'Tambah Transaksi', { back: 'close' });
  const seg = frame('HORIZONTAL', { name: 'Jenis', radius: 14 }); stroke(seg, theme, 'border/subtle'); fill(seg, theme, 'bg/surface'); seg.clipsContent = true; put(b, seg, { fillW: true });
  for (const [lbl, ic, on] of [['Pengeluaran', 'arrowUp', true], ['Pemasukan', 'arrowDown', false]]) {
    const it = frame('HORIZONTAL', { name: lbl, h: 44, gap: 6, align: 'CENTER', justify: 'CENTER' }); put(seg, it, { grow: true });
    if (on) fill(it, theme, 'brand/primary');
    it.appendChild(icon(ic, paint(theme, on ? 'text/on-primary' : 'text/primary'), 18));
    it.appendChild(await text(lbl, 'Label Medium', theme, on ? 'text/on-primary' : 'text/primary'));
  }
  b.appendChild(await text('Nominal', 'Label Medium', theme));
  const amt = frame('HORIZONTAL', { name: 'Nominal', gap: 8, pad: [0, 16], h: 64, radius: 14, align: 'CENTER' });
  fill(amt, theme, 'bg/surface'); stroke(amt, theme, 'brand/primary', 1.5); put(b, amt, { fillW: true });
  amt.appendChild(await text('Rp', 'Heading 1', theme, 'text/muted'));
  amt.appendChild(await text('15.000', 'Heading 1', theme));
  const qa = frame('HORIZONTAL', { name: 'Nominal cepat', gap: 8 }); qa.layoutWrap = 'WRAP'; qa.counterAxisSpacing = 8; put(b, qa, { fillW: true });
  for (const l of ['Rp10 rb', 'Rp20 rb', 'Rp50 rb', 'Rp100 rb', 'Rp500 rb']) qa.appendChild(chipInst(theme, l, false));
  const ch = frame('HORIZONTAL', { name: 'Judul kategori', align: 'CENTER' }); put(b, ch, { fillW: true });
  const cl = await text('Kategori', 'Label Medium', theme); put(ch, cl, { grow: true });
  ch.appendChild(await text('+ Kategori baru', 'Label Medium', theme, 'brand/primary'));
  const grid = frame('HORIZONTAL', { name: 'Grid kategori', gap: 8 }); grid.layoutWrap = 'WRAP'; grid.counterAxisSpacing = 8; put(b, grid, { fillW: true });
  for (const k of ['makanan', 'transportasi', 'belanja', 'pendidikan', 'pulsa', 'listrik', 'rumah', 'sedekah']) {
    const on = k === 'makanan';
    const tile = frame('VERTICAL', { name: CAT[k][0], gap: 6, pad: [12, 4], w: 81, radius: 14, align: 'CENTER' });
    fill(tile, theme, on ? 'bg/brand-soft' : 'bg/surface'); stroke(tile, theme, on ? 'brand/primary' : 'border/subtle', on ? 1.5 : 1);
    tile.appendChild(categoryAvatar(theme, k, 36));
    const tl = await textFill(tile, CAT[k][0], 'Label Small', theme, 'text/primary', { align: 'CENTER' });
    if (on) tl.fontName = { family: FONT, style: 'Bold' };
    grid.appendChild(tile);
  }
  b.appendChild(await text('Tanggal', 'Label Medium', theme));
  const df = frame('HORIZONTAL', { name: 'Tanggal', gap: 12, pad: 16, radius: 14, align: 'CENTER' }); fill(df, theme, 'bg/surface'); stroke(df, theme, 'border/subtle'); put(b, df, { fillW: true });
  df.appendChild(icon('calendar', paint(theme, 'text/muted'), 20));
  const dt = await text('Jumat, 13 November 2026', 'Body Large', theme); put(df, dt, { grow: true });
  const dq = frame('HORIZONTAL', { name: 'Tanggal cepat', gap: 8 }); put(b, dq, { fillW: true });
  dq.appendChild(chipInst(theme, 'Hari ini', true)); dq.appendChild(chipInst(theme, 'Kemarin', false));
  b.appendChild(await text('Metode Pembayaran', 'Label Medium', theme));
  const pm = frame('HORIZONTAL', { name: 'Metode', gap: 8 }); pm.layoutWrap = 'WRAP'; pm.counterAxisSpacing = 8; put(b, pm, { fillW: true });
  for (const l of ['Tunai', 'Transfer Bank', 'QRIS', 'GoPay', 'OVO', 'DANA', 'ShopeePay', 'Kartu Debit', 'Kartu Kredit']) pm.appendChild(chipInst(theme, l, l === 'Tunai'));
  await textFill(b, 'Metode pembayaran hanya untuk pencatatan. FINORA tidak memproses pembayaran sungguhan.', 'Caption', theme, 'text/muted');
  const note = inst(theme, 'input'); setText(note, C[theme].input, { label: 'Catatan', value: 'Makan di warung' }); put(b, note, { fillW: true });
  const ni = note.findOne((n) => n.type === 'INSTANCE' && n.name === 'Icon'); if (ni) { ni.swapComponent(ICON.edit); recolor(ni, paint(theme, 'text/muted')); }
  const footer = frame('VERTICAL', { name: 'Tombol simpan', pad: [12, 20, 28, 20], w: W }); fill(footer, theme, 'bg/page');
  s.appendChild(footer); footer.y = H - 94;
  const btn = inst(theme, 'btnPrimary'); setText(btn, C[theme].btnPrimary, { label: 'Simpan Transaksi' }); put(footer, btn, { fillW: true });
  return s;
}

// ---- 8. Detail
async function detail(theme, page, x, y) {
  const s = screen(theme, '08 · Detail Transaksi', x, y, page);
  const b = body(s, theme, { gap: 16 });
  await appBar(b, theme, 'Detail Transaksi', { back: 'chevronLeft', actions: ['edit'] });
  const hero = card(theme, { name: 'Ringkasan', pad: 24 }); hero.counterAxisAlignItems = 'CENTER'; put(b, hero, { fillW: true });
  hero.appendChild(categoryAvatar(theme, 'transportasi', 64));
  const badge = frame('HORIZONTAL', { name: 'Jenis', pad: [4, 12], radius: 999 }); fill(badge, theme, 'status/danger-soft');
  badge.appendChild(await text('Pengeluaran', 'Label Medium', theme, 'status/danger')); hero.appendChild(badge);
  hero.appendChild(await text('-Rp25.000', 'Display', theme));
  hero.appendChild(await text('Bensin motor', 'Body Large', theme, 'text/muted'));
  const info = card(theme, { name: 'Rincian', gap: 0, pad: [4, 16] }); put(b, info, { fillW: true });
  const rows = [['restaurant', 'Kategori', 'Transportasi'], ['calendar', 'Tanggal', 'Jumat, 13 November 2026'], ['payments', 'Metode Pembayaran', 'Tunai'], ['edit', 'Catatan', 'Bensin motor'], ['bell', 'Dicatat', '13 Nov 2026, 07.42 WIB']];
  for (let i = 0; i < rows.length; i++) {
    const [ic, l, v] = rows[i];
    const r = frame('HORIZONTAL', { name: l, gap: 12, pad: [12, 0], align: 'CENTER' }); put(info, r, { fillW: true });
    if (i < rows.length - 1) { r.strokes = [paint(theme, 'border/subtle')]; r.strokeTopWeight = 0; r.strokeLeftWeight = 0; r.strokeRightWeight = 0; r.strokeBottomWeight = 1; }
    r.appendChild(icon(ic === 'restaurant' ? 'motorcycle' : ic, paint(theme, 'text/muted'), 20));
    const lt = await text(l, 'Body Medium', theme, 'text/muted'); put(r, lt, { grow: true });
    const vt = await text(v, 'Body Medium', theme); vt.fontName = { family: FONT, style: 'Semi Bold' }; r.appendChild(vt);
  }
  const e = inst(theme, 'btnPrimary'); setText(e, C[theme].btnPrimary, { label: 'Ubah Transaksi' }); put(b, e, { fillW: true });
  const d = inst(theme, 'btnOutlined'); setText(d, C[theme].btnOutlined, { label: 'Hapus Transaksi' }); put(b, d, { fillW: true });
  // dialog konfirmasi (state)
  const scrim = figma.createRectangle(); scrim.name = 'Scrim (state: konfirmasi hapus)'; scrim.resize(W, H); scrim.fills = [solid('#000000', 0.4)]; scrim.visible = false; s.appendChild(scrim);
  return s;
}

// ---- 9. Anggaran
async function budget(theme, page, x, y) {
  const s = screen(theme, '09 · Anggaran', x, y, page);
  const b = body(s, theme, { gap: 14 });
  await appBar(b, theme, 'Anggaran');
  const ps = frame('HORIZONTAL', { name: 'Pilih bulan', pad: [4, 8], radius: 999, align: 'CENTER', h: 48 }); fill(ps, theme, 'bg/surface'); stroke(ps, theme, 'border/subtle'); put(b, ps, { fillW: true });
  ps.appendChild(icon('chevronLeft', paint(theme, 'text/primary'), 24));
  const pl = await text('November 2026', 'Title Small', theme, 'text/primary', { align: 'CENTER' }); put(ps, pl, { grow: true });
  ps.appendChild(icon('chevronRight', paint(theme, 'text/primary'), 24));
  const tc = card(theme, { name: 'Anggaran Bulanan', pad: 20, gap: 8 }); put(b, tc, { fillW: true });
  const hr = frame('HORIZONTAL', { name: 'Header', align: 'CENTER' }); put(tc, hr, { fillW: true });
  const hl = await text('Sisa Anggaran', 'Body Medium', theme, 'text/muted'); put(hr, hl, { grow: true });
  hr.appendChild(icon('edit', paint(theme, 'text/primary'), 20));
  tc.appendChild(await text('Rp1.212.000', 'Display', theme));
  tc.appendChild(await text('Terpakai Rp788.000 dari Rp2.000.000', 'Caption', theme, 'text/muted'));
  const track = frame('HORIZONTAL', { name: 'Progress', h: 10, radius: 999 }); fill(track, theme, 'bg/brand-soft'); put(tc, track, { fillW: true });
  const bar = figma.createRectangle(); bar.resize(Math.round(310 * 0.39), 10); bar.cornerRadius = 999; fill(bar, theme, 'brand/primary'); track.appendChild(bar);
  const ft = frame('HORIZONTAL', { name: 'Status', align: 'CENTER' }); put(tc, ft, { fillW: true });
  const bd = frame('HORIZONTAL', { name: 'Lencana', gap: 4, pad: [4, 8], radius: 999, align: 'CENTER' }); fill(bd, theme, 'bg/brand-soft');
  bd.appendChild(icon('check', paint(theme, 'brand/primary'), 14)); bd.appendChild(await text('Masih aman', 'Label Small', theme, 'brand/primary')); ft.appendChild(bd);
  const fs = frame(null, { name: 'Spacer', w: 1, h: 1 }); put(ft, fs, { grow: true });
  ft.appendChild(await text('39% terpakai', 'Label Medium', theme, 'brand/primary'));
  const safe = frame('HORIZONTAL', { name: 'Batas aman', pad: 12, radius: 14 }); fill(safe, theme, 'bg/brand-soft'); put(tc, safe, { fillW: true });
  await textFill(safe, 'Batas aman: Rp67.333/hari untuk 18 hari tersisa.', 'Body Medium', theme);
  await sectionHeader(b, theme, 'Anggaran per Kategori', 'Tambah', 'Batasi pengeluaran per kategori');
  for (const [k, status, detail, pct, rem, ratio] of [
    ['rumah', 'Hampir habis', 'Rp350.000 dari Rp400.000', '88%', 'Sisa Rp50.000', 0.88],
    ['pulsa', 'Hampir habis', 'Rp50.000 dari Rp60.000', '83%', 'Sisa Rp10.000', 0.83],
    ['belanja', 'Aman', 'Rp85.000 dari Rp150.000', '57%', 'Sisa Rp65.000', 0.57],
    ['hiburan', 'Aman', 'Rp50.000 dari Rp100.000', '50%', 'Sisa Rp50.000', 0.5],
    ['transportasi', 'Aman', 'Rp54.000 dari Rp200.000', '27%', 'Sisa Rp146.000', 0.27],
  ]) {
    const i = budgetInst(theme, status);
    const p = C[theme].budget.props;
    i.setProperties({ [p.name]: CAT[k][0], [p.detail]: detail, [p.percent]: pct, [p.remaining]: rem });
    swapAvatar(i, theme, k);
    put(b, i, { fillW: true });
    const barNode = i.findOne((n) => n.name === 'Bar');
    try { if (barNode) barNode.resize(Math.max(8, Math.round(318 * ratio)), 8); } catch (e) { /* ukuran bar di instance terkunci */ }
  }
  bottomBar(s, theme, 'Anggaran', true);
  return s;
}

// ---- 10. Statistik
async function statistics(theme, page, x, y) {
  const s = screen(theme, '10 · Statistik', x, y, page);
  const b = body(s, theme, { gap: 14, pad: [0, 20, 32, 20] });
  await appBar(b, theme, 'Statistik', { back: 'chevronLeft' });
  const seg = frame('HORIZONTAL', { name: 'Periode', radius: 14 }); stroke(seg, theme, 'border/subtle'); fill(seg, theme, 'bg/surface'); seg.clipsContent = true; put(b, seg, { fillW: true });
  for (const [lbl, on] of [['Mingguan', false], ['Bulanan', true], ['Tahunan', false]]) {
    const it = frame('HORIZONTAL', { name: lbl, h: 42, align: 'CENTER', justify: 'CENTER' }); put(seg, it, { grow: true });
    if (on) fill(it, theme, 'brand/primary');
    it.appendChild(await text(lbl, 'Label Medium', theme, on ? 'text/on-primary' : 'text/primary'));
  }
  const ps = frame('HORIZONTAL', { name: 'Navigasi periode', pad: [4, 8], radius: 999, align: 'CENTER', h: 48 }); fill(ps, theme, 'bg/surface'); stroke(ps, theme, 'border/subtle'); put(b, ps, { fillW: true });
  ps.appendChild(icon('chevronLeft', paint(theme, 'text/primary'), 24));
  const pl = await text('November 2026', 'Title Small', theme, 'text/primary', { align: 'CENTER' }); put(ps, pl, { grow: true });
  ps.appendChild(icon('chevronRight', paint(theme, 'text/muted'), 24));
  const row = frame('HORIZONTAL', { name: 'Total', gap: 12 }); put(b, row, { fillW: true });
  const ic = inst(theme, 'incomeCard'); put(row, ic, { grow: true });
  const ec = inst(theme, 'expenseCard'); put(row, ec, { grow: true });
  const net = card(theme, { name: 'Saldo bersih', gap: 12 }); net.layoutMode = 'HORIZONTAL'; net.counterAxisAlignItems = 'CENTER'; put(b, net, { fillW: true });
  const nb = frame('HORIZONTAL', { name: 'Ikon', w: 44, h: 44, radius: 14, align: 'CENTER', justify: 'CENTER' }); fill(nb, theme, 'status/success-soft');
  nb.appendChild(icon('trendUp', paint(theme, 'status/success'), 22)); net.appendChild(nb);
  const nt = frame('VERTICAL', { name: 'Teks', gap: 2 }); put(net, nt, { grow: true });
  nt.appendChild(await text('Saldo bersih periode ini', 'Caption', theme, 'text/muted'));
  const nv = await text('+Rp912.000', 'Heading 2', theme, 'status/success-text'); nv.fontName = { family: FONT, style: 'Bold' }; nt.appendChild(nv);
  const sv = frame('VERTICAL', { name: 'Ditabung', align: 'MAX' }); net.appendChild(sv);
  sv.appendChild(await text('Ditabung', 'Caption', theme, 'text/muted')); sv.appendChild(await text('54%', 'Title Medium', theme));
  const gc = card(theme, { name: 'Pemasukan vs Pengeluaran' }); put(b, gc, { fillW: true });
  await sectionHeader(gc, theme, 'Pemasukan vs Pengeluaran', null, 'Ketuk batang untuk melihat detail');
  await barChart(gc, theme, [['1–7', 1500000, 569000], ['8–14', 200000, 219000], ['15–21', 0, 0], ['22–28', 0, 0], ['29–30', 0, 0]], 1500000, 130, -1);
  const ins = card(theme, { name: 'Ringkasan' }); put(b, ins, { fillW: true });
  ins.appendChild(await text('Ringkasan', 'Title Medium', theme));
  for (const [ico, l, v, d] of [['bolt', 'Pengeluaran terbesar', 'Kebutuhan Rumah · 44%', 'Rp350.000'], ['calendar', 'Rata-rata pengeluaran harian', 'Rp60.615', ''], ['receipt', 'Jumlah transaksi', '18 transaksi', '']]) {
    const r = frame('HORIZONTAL', { name: l, gap: 12, align: 'CENTER' }); put(ins, r, { fillW: true });
    const ib = frame('HORIZONTAL', { name: 'Ikon', w: 36, h: 36, radius: 10, align: 'CENTER', justify: 'CENTER' }); fill(ib, theme, 'bg/brand-soft');
    ib.appendChild(icon(ico, paint(theme, 'brand/primary'), 18)); r.appendChild(ib);
    const t = frame('VERTICAL', { name: 'Teks' }); put(r, t, { grow: true });
    t.appendChild(await text(l, 'Caption', theme, 'text/muted')); t.appendChild(await text(v, 'Title Small', theme));
    if (d) r.appendChild(await text(d, 'Label Medium', theme));
  }
  const dc = card(theme, { name: 'Pengeluaran per Kategori', gap: 16 }); put(b, dc, { fillW: true });
  await sectionHeader(dc, theme, 'Pengeluaran per Kategori', null, 'Ketuk kategori untuk melihat transaksinya');
  const cats = [['rumah', 350000, '44,4%', 1], ['listrik', 100000, '12,7%', 1], ['makanan', 99000, '12,6%', 7], ['belanja', 85000, '10,8%', 1], ['transportasi', 54000, '6,9%', 4], ['pulsa', 50000, '6,3%', 1], ['hiburan', 50000, '6,3%', 1]];
  const dw = frame('VERTICAL', { name: 'Donat', align: 'CENTER' }); put(dc, dw, { fillW: true });
  const dn = donut(theme, cats.slice(0, 5).map((c) => [c[1], CAT[c[0]][2]]).concat([[100000, theme === 'dark' ? '#9DAAA4' : '#66736D']]), 190);
  dw.appendChild(dn);
  const center = frame('VERTICAL', { name: 'Total', align: 'CENTER', w: 120 }); dn.appendChild(center); center.x = 35; center.y = 70;
  center.appendChild(await text('Total', 'Caption', theme, 'text/muted'));
  const tv = await text('Rp788 rb', 'Heading 2', theme); tv.fontName = { family: FONT, style: 'Bold' }; center.appendChild(tv);
  for (const [k, amt, share, n] of cats) {
    const r = frame('HORIZONTAL', { name: CAT[k][0], gap: 12, align: 'CENTER' }); put(dc, r, { fillW: true });
    r.appendChild(categoryAvatar(theme, k, 36));
    const t = frame('VERTICAL', { name: 'Teks' }); put(r, t, { grow: true });
    t.appendChild(await text(CAT[k][0], 'Title Small', theme)); t.appendChild(await text(n + ' transaksi · ' + share, 'Caption', theme, 'text/muted'));
    r.appendChild(await text(rupiah(amt), 'Title Small', theme));
    r.appendChild(icon('chevronRight', paint(theme, 'text/muted'), 20));
  }
  return s;
}

// ---- 11. Profil
async function profile(theme, page, x, y) {
  const s = screen(theme, '11 · Profil', x, y, page);
  const b = body(s, theme, { gap: 12 });
  await appBar(b, theme, 'Profil', { actions: ['settings'] });
  const pc = card(theme, { name: 'Kartu profil', pad: 24, gap: 8 }); pc.counterAxisAlignItems = 'CENTER'; put(b, pc, { fillW: true });
  const av = frame('HORIZONTAL', { name: 'Avatar', w: 84, h: 84, radius: 42, align: 'CENTER', justify: 'CENTER' });
  av.fills = [solid('#123C32')]; av.strokes = [solid('#B9D7B0', 0.8)]; av.strokeWeight = 3;
  const ini = await text('NP', 'Heading 1', theme, null, { color: '#FFFFFF' }); av.appendChild(ini); pc.appendChild(av);
  pc.appendChild(await text('Nadia Putri', 'Heading 2', theme));
  pc.appendChild(await text('nadia@finora.id', 'Body Medium', theme, 'text/muted'));
  const chip = chipInst(theme, 'Mahasiswa / Pelajar', true); pc.appendChild(chip);
  const st = frame('HORIZONTAL', { name: 'Statistik', pad: [8, 0] }); put(pc, st, { fillW: true });
  for (const [v, l] of [['88', 'Transaksi'], ['13 Nov 2026', 'Bergabung']]) {
    const c = frame('VERTICAL', { name: l, align: 'CENTER' }); put(st, c, { grow: true });
    c.appendChild(await text(v, 'Title Medium', theme)); c.appendChild(await text(l, 'Caption', theme, 'text/muted'));
  }
  const eb = inst(theme, 'btnOutlined'); setText(eb, C[theme].btnOutlined, { label: 'Ubah Profil' }); put(pc, eb, { fillW: true });
  const groups = [
    ['AKUN', [['person', 'Ubah Profil', 'Nama, status, dan warna avatar'], ['lock', 'Ubah kata sandi', 'Perbarui kata sandi akun lokal']]],
    ['PREFERENSI', [['moon', 'Mode gelap', 'Tersimpan otomatis', 'toggle'], ['bell', 'Notifikasi', 'Peringatan anggaran di dalam aplikasi', 'toggleOn'], ['more', 'Kelola Kategori', 'Tambah atau ubah kategori']]],
    ['', [['logout', 'Keluar', '', 'danger']]],
  ];
  for (const [title, rows] of groups) {
    if (title) b.appendChild(await text(title, 'Label Small', theme, 'text/muted'));
    const g = card(theme, { name: 'Grup ' + (title || 'Keluar'), gap: 0, pad: 0 }); g.clipsContent = true; put(b, g, { fillW: true });
    for (const [ic, t, sub, mode] of rows) {
      const r = inst(theme, 'settingsRow');
      setText(r, C[theme].settingsRow, { title: t, sub: sub || ' ' });
      put(g, r, { fillW: true });
      const ib = r.findOne((n) => n.type === 'INSTANCE' && n.name === 'Icon');
      if (ib) { ib.swapComponent(ICON[ic]); recolor(ib, paint(theme, mode === 'danger' ? 'status/danger' : 'brand/primary')); }
      if (mode === 'danger') {
        const box = r.findOne((n) => n.name === 'Avatar · ikon'); if (box) box.fills = [paint(theme, 'status/danger-soft')];
        const tt = r.findAll((n) => n.type === 'TEXT')[0]; tt.fills = [paint(theme, 'status/danger')];
        const sub2 = r.findAll((n) => n.type === 'TEXT')[1]; sub2.visible = false;
        const tr = r.findOne((n) => n.name === 'Trailing'); if (tr) tr.visible = false;
      }
      if (mode === 'toggle' || mode === 'toggleOn') {
        const tr = r.findOne((n) => n.name === 'Trailing'); if (tr) tr.visible = false;
        const on = mode === 'toggleOn' ? true : theme === 'dark';
        const sw = frame('HORIZONTAL', { name: 'Switch', w: 52, h: 32, radius: 16, pad: 4, align: 'CENTER', justify: on ? 'MAX' : 'MIN' });
        if (on) sw.fills = [solid('#1E5A4A')]; else { fill(sw, theme, 'bg/surface-high'); stroke(sw, theme, 'border/subtle', 2); }
        const kn = figma.createEllipse(); kn.resize(24, 24); kn.fills = [solid(on ? '#FFFFFF' : '#9DAAA4')]; sw.appendChild(kn);
        g.appendChild(sw); sw.layoutPositioning = 'ABSOLUTE'; sw.x = g.width - 52 - 16; sw.y = r.y + (r.height - 32) / 2;
      }
    }
  }
  bottomBar(s, theme, 'Profil', false);
  return s;
}

// ---- 12. Pengaturan
async function settingsScreen(theme, page, x, y) {
  const s = screen(theme, '12 · Pengaturan', x, y, page);
  const b = body(s, theme, { gap: 12, pad: [0, 20, 32, 20] });
  await appBar(b, theme, 'Pengaturan', { back: 'chevronLeft' });
  b.appendChild(await text('TAMPILAN', 'Label Small', theme, 'text/muted'));
  const g1 = card(theme, { name: 'Tampilan', gap: 0, pad: 0 }); put(b, g1, { fillW: true });
  for (const [ic, t, sub] of [['moon', 'Mode gelap', theme === 'dark' ? 'Aktif — nyaman di malam hari' : 'Nonaktif — tampilan terang'], ['eye', 'Sembunyikan saldo', 'Samarkan nominal di Beranda']]) {
    const r = inst(theme, 'settingsRow'); setText(r, C[theme].settingsRow, { title: t, sub: sub }); put(g1, r, { fillW: true });
    const ib = r.findOne((n) => n.type === 'INSTANCE' && n.name === 'Icon'); if (ib) { ib.swapComponent(ICON[ic]); recolor(ib, paint(theme, 'brand/primary')); }
  }
  b.appendChild(await text('NOTIFIKASI', 'Label Small', theme, 'text/muted'));
  const g2 = card(theme, { name: 'Notifikasi', gap: 12 }); put(b, g2, { fillW: true });
  g2.appendChild(await text('Ambang "hampir habis"', 'Title Small', theme));
  await textFill(g2, 'Status anggaran berubah menjadi kuning setelah pemakaian mencapai persentase ini.', 'Caption', theme, 'text/muted');
  const seg = frame('HORIZONTAL', { name: 'Ambang', radius: 14 }); stroke(seg, theme, 'border/subtle'); seg.clipsContent = true; put(g2, seg, { fillW: true });
  for (const [l, on] of [['70%', false], ['80%', true], ['90%', false]]) {
    const it = frame('HORIZONTAL', { name: l, h: 40, align: 'CENTER', justify: 'CENTER' }); put(seg, it, { grow: true });
    if (on) fill(it, theme, 'brand/primary');
    it.appendChild(await text(l, 'Label Medium', theme, on ? 'text/on-primary' : 'text/primary'));
  }
  b.appendChild(await text('DATA', 'Label Small', theme, 'text/muted'));
  const g3 = card(theme, { name: 'Data', gap: 0, pad: 0 }); put(b, g3, { fillW: true });
  for (const [ic, t, sub] of [['more', 'Kelola Kategori', 'Tambah, ubah nama, ikon, dan warna'], ['gift', 'Isi data demo', 'Contoh transaksi untuk mencoba fitur'], ['trash', 'Hapus semua transaksi & anggaran', 'Tindakan permanen']]) {
    const r = inst(theme, 'settingsRow'); setText(r, C[theme].settingsRow, { title: t, sub: sub }); put(g3, r, { fillW: true });
    const ib = r.findOne((n) => n.type === 'INSTANCE' && n.name === 'Icon'); if (ib) { ib.swapComponent(ICON[ic]); recolor(ib, paint(theme, ic === 'trash' ? 'status/danger' : 'brand/primary')); }
  }
  b.appendChild(await text('WILAYAH', 'Label Small', theme, 'text/muted'));
  const g4 = card(theme, { name: 'Wilayah', gap: 0, pad: 0 }); put(b, g4, { fillW: true });
  for (const [ic, t, sub] of [['person', 'Bahasa', 'Bahasa Indonesia'], ['payments', 'Mata uang', 'Rupiah (IDR) — contoh Rp5.250.000'], ['calendar', 'Zona waktu', 'Asia/Jakarta (WIB, UTC+7) · Awal minggu Senin']]) {
    const r = inst(theme, 'settingsRow'); setText(r, C[theme].settingsRow, { title: t, sub: sub }); put(g4, r, { fillW: true });
    const ib = r.findOne((n) => n.type === 'INSTANCE' && n.name === 'Icon'); if (ib) { ib.swapComponent(ICON[ic]); recolor(ib, paint(theme, 'brand/primary')); }
    const tr = r.findOne((n) => n.name === 'Trailing'); if (tr) tr.visible = false;
  }
  return s;
}

// Layar dibuat setinggi kontennya (seperti halaman yang di-scroll); elemen
// yang menempel di bawah (bottom nav, FAB, tombol simpan) ikut digeser.
function finalizeScreen(s) {
  const content = s.children.find((n) => n.name === 'Konten');
  if (!content) return;
  const needed = Math.ceil(content.y + content.height);
  if (needed <= H) return;
  const delta = needed - H;
  s.resize(W, needed);
  for (const n of s.children) {
    if (n.name === 'Bottom Navigation' || n.name === 'FAB' || n.name === 'Tombol simpan') n.y += delta;
  }
}

// --------------------------------------------------------- design system
async function designSystemPage(page) {
  const title = frame('VERTICAL', { name: 'Judul', gap: 8, pad: 32, radius: 24 });
  title.fills = [solid('#123C32')]; title.x = 0; title.y = -320; page.appendChild(title);
  title.appendChild(logoMark(64, true));
  const t1 = await text('FINORA Design System', 'Display', 'light', null, { color: '#FFFFFF' }); t1.fontSize = 36; title.appendChild(t1);
  title.appendChild(await text('Premium Minimalist Fintech · dirancang untuk kebutuhan keuangan masyarakat Indonesia.', 'Body Large', 'light', null, { color: '#B9D7B0' }));

  const sw = frame('VERTICAL', { name: 'Warna', gap: 16, pad: 32, radius: 24 }); sw.fills = [solid('#FFFFFF')]; sw.x = 0; sw.y = 0; page.appendChild(sw);
  sw.appendChild(await text('Warna (variabel FINORA Light / FINORA Dark)', 'Heading 1', 'light'));
  for (const theme of ['light', 'dark']) {
    sw.appendChild(await text(theme === 'light' ? 'Mode Terang' : 'Mode Gelap', 'Title Medium', 'light'));
    const row = frame('HORIZONTAL', { name: 'Swatch ' + theme, gap: 12 }); row.layoutWrap = 'WRAP'; row.counterAxisSpacing = 12; row.resize(1040, 100); row.primaryAxisSizingMode = 'FIXED';
    sw.appendChild(row);
    for (const [name, def] of Object.entries(TOKENS)) {
      const it = frame('VERTICAL', { name: name, gap: 6, w: 120 });
      const r = figma.createRectangle(); r.resize(120, 64); r.cornerRadius = 12; fill(r, theme, name);
      r.strokes = [solid('#E3E7DE')]; r.strokeWeight = 1;
      it.appendChild(r);
      it.appendChild(await text(name, 'Label Small', 'light'));
      it.appendChild(await text(def[theme === 'light' ? 0 : 1], 'Caption', 'light', 'text/muted'));
      row.appendChild(it);
    }
  }
  const ty = frame('VERTICAL', { name: 'Tipografi', gap: 12, pad: 32, radius: 24 }); ty.fills = [solid('#FFFFFF')]; ty.x = 1200; ty.y = 0; page.appendChild(ty);
  ty.appendChild(await text('Tipografi — Inter', 'Heading 1', 'light'));
  for (const [name, size, style] of TEXT_STYLES) {
    const short = name.replace('FINORA/', '');
    const r = frame('HORIZONTAL', { name: short, gap: 24, align: 'CENTER' }); ty.appendChild(r);
    const meta = await text(short + ' · ' + size + ' · ' + style, 'Caption', 'light', 'text/muted'); meta.resize(220, meta.height); meta.textAutoResize = 'HEIGHT'; r.appendChild(meta);
    r.appendChild(await text(short.indexOf('Display') === 0 ? 'Rp5.250.000' : 'Jumat, 13 November 2026 · Rp1.500.000', short, 'light'));
  }
  return { title: title, sw: sw, ty: ty };
}

// ----------------------------------------------------------------- main
async function main() {
  for (const st of ['Regular', 'Medium', 'Semi Bold', 'Bold']) await figma.loadFontAsync({ family: FONT, style: st });
  figma.notify('FINORA: menyiapkan design system…', { timeout: 2000 });
  await cleanUp();
  const dsPage = await getPage('🎨 Design System', true);
  const lightPage = await getPage('📱 Layar — Terang', false);
  const darkPage = await getPage('🌙 Layar — Gelap', false);
  await figma.setCurrentPageAsync(dsPage);
  for (const legacy of ['Design System', 'Screens — Light', 'Screens — Dark']) {
    const lp = figma.root.children.find((x) => x.name === legacy);
    if (lp && lp !== dsPage) {
      await lp.loadAsync();
      if (lp.children.length === 0) lp.remove();
    }
  }
  await createTokens();
  const ds = await designSystemPage(dsPage);
  const icons = createIcons(dsPage);
  icons.x = 0; icons.y = ds.sw.height + 80;
  const cy = icons.y + icons.height + 80;
  const compLight = await buildComponents('light', dsPage, 0, cy);
  await buildComponents('dark', dsPage, compLight.width + 120, cy);

  const builders = [splash, onboarding, login, register, dashboard, transactions, addTransaction, detail, budget, statistics, profile, settingsScreen];
  for (const [theme, page] of [['light', lightPage], ['dark', darkPage]]) {
    await figma.setCurrentPageAsync(page);
    let x = 0;
    let y = 0;
    let rowH = 0;
    let i = 0;
    for (const build of builders) {
      const s = await build(theme, page, 0, 0);
      finalizeScreen(s);
      if (i > 0 && i % 6 === 0) { x = 0; y += rowH + 160; rowH = 0; }
      s.x = x; s.y = y;
      x += W + 80;
      rowH = Math.max(rowH, s.height);
      i++;
    }
    const label = await text(theme === 'light' ? 'FINORA · Mode Terang (12 layar)' : 'FINORA · Mode Gelap (12 layar)', 'Heading 1', 'light', null, { color: theme === 'light' ? '#123C32' : '#8FC7A7' });
    page.appendChild(label); label.x = 0; label.y = -80;
  }
  await figma.setCurrentPageAsync(lightPage);
  figma.viewport.scrollAndZoomIntoView(lightPage.children);
  figma.closePlugin('FINORA selesai dibuat: design system + 24 layar (terang & gelap).');
}

main().catch((err) => {
  figma.closePlugin('Gagal membuat desain FINORA: ' + (err && err.message ? err.message : err));
});
