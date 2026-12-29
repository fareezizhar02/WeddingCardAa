// 3D pieces: fabric, petals, wax and metal, rendered to transparent canvases.
// Every piece is authored in design pixels: x right, y down, z to the viewer.
import * as THREE from 'three';
import { RoomEnvironment } from 'three/addons/environments/RoomEnvironment.js';

const SCALE = 3;
const { sin, cos, PI, abs, pow, sqrt, max, min, exp } = Math;
const mix = (a, b, t) => a + (b - a) * t;
const smooth = (t) => ((t = min(1, max(0, t))), t * t * (3 - 2 * t));

let seed = 7;
export const rand = (a = 1, b) => {
  seed = (seed * 16807) % 2147483647;
  const r = seed / 2147483647;
  return b === undefined ? r * a : a + r * (b - a);
};
export const reseed = (n) => (seed = n);

const renderer = new THREE.WebGLRenderer({ antialias: true, alpha: true });
renderer.shadowMap.enabled = true;
renderer.shadowMap.type = THREE.PCFSoftShadowMap;
renderer.toneMapping = THREE.ACESFilmicToneMapping;
const env = new THREE.PMREMGenerator(renderer).fromScene(new RoomEnvironment(), 0.03).texture;

/** Renders the objects returned by `build` into a w x h canvas. */
export function render(w, h, build, { exposure = 1, envLight = 0.5, light = 2.6 } = {}) {
  const scene = new THREE.Scene();
  scene.environment = env;
  scene.environmentIntensity = envLight;
  const sun = new THREE.DirectionalLight(0xfff4e8, light);
  sun.position.set(w / 2 - 260, -h / 2 + 330, 420);
  sun.target.position.set(w / 2, -h / 2, 0);
  sun.castShadow = true;
  sun.shadow.mapSize.set(2048, 2048);
  const r = max(w, h) * 0.75;
  Object.assign(sun.shadow.camera, { left: -r, right: r, top: r, bottom: -r, near: 1, far: 1600 });
  sun.shadow.bias = -0.002;
  sun.shadow.normalBias = 0.8;
  sun.shadow.radius = 5;
  scene.add(sun, sun.target);
  for (const o of [build()].flat(9)) scene.add(o);
  const camera = new THREE.OrthographicCamera(0, w, 0, -h, -1000, 1000);
  camera.position.z = 500;
  renderer.toneMappingExposure = exposure;
  renderer.setSize(w * SCALE, h * SCALE, false);
  renderer.render(scene, camera);
  const out = document.createElement('canvas');
  out.width = w * SCALE;
  out.height = h * SCALE;
  out.style.width = `${w}px`;
  out.style.height = `${h}px`;
  out.getContext('2d').drawImage(renderer.domElement, 0, 0);
  return out;
}

const col = (hex) => new THREE.Color(hex);
export const fabric = (color, o = {}) =>
  new THREE.MeshPhysicalMaterial({
    color: col(color), roughness: 0.55, sheen: 1, sheenRoughness: 0.4,
    sheenColor: col(o.sheenHex ?? '#a03048'), side: THREE.DoubleSide, ...o.set,
  });
export const satin = (color, rough = 0.32, metal = 0.15) =>
  new THREE.MeshPhysicalMaterial({ color: col(color), roughness: rough, metalness: metal, side: THREE.DoubleSide });
export const gold = () => new THREE.MeshStandardMaterial({ color: col('#c79a45'), metalness: 1, roughness: 0.27 });
const petalMaterial = (rough = 0.62) =>
  new THREE.MeshPhysicalMaterial({
    vertexColors: true, roughness: rough, side: THREE.DoubleSide,
    sheen: 0.4, sheenRoughness: 0.5, sheenColor: col('#ffd9cf').multiplyScalar(0.12),
  });

/** Mesh from f(u, v) => [x, y, z, colour?], u and v in 0..1. */
export function surface(f, nu, nv, material) {
  const pos = [], colors = [], index = [];
  let coloured = false;
  for (let i = 0; i <= nu; i++)
    for (let j = 0; j <= nv; j++) {
      const p = f(i / nu, j / nv);
      pos.push(p[0], -p[1], p[2]);
      if (p[3]) { coloured = true; colors.push(p[3].r, p[3].g, p[3].b); }
      if (i < nu && j < nv) {
        const a = i * (nv + 1) + j, b = a + nv + 1;
        index.push(a, b, a + 1, b, b + 1, a + 1);
      }
    }
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
  if (coloured) g.setAttribute('color', new THREE.Float32BufferAttribute(colors, 3));
  g.setIndex(index);
  g.computeVertexNormals();
  const m = new THREE.Mesh(g, material);
  m.castShadow = m.receiveShadow = true;
  return m;
}

export const curve = (pts) =>
  new THREE.CatmullRomCurve3(pts.map(([x, y, z = 0]) => new THREE.Vector3(x, -y, z)));
export function tube(pts, r, material, n = 60) {
  const m = new THREE.Mesh(new THREE.TubeGeometry(curve(pts), n, r, 10), material);
  m.castShadow = m.receiveShadow = true;
  return m;
}
export function ball(x, y, z, r, material, sy = 1) {
  const m = new THREE.Mesh(new THREE.SphereGeometry(r, 28, 20), material);
  m.position.set(x, -y, z);
  m.scale.y = sy;
  m.castShadow = m.receiveShadow = true;
  return m;
}
export const pearl = (x, y, r, z = 20) =>
  ball(x, y, z, r, new THREE.MeshPhysicalMaterial({ color: col('#f3ece4'), roughness: 0.18, clearcoat: 1 }));

// --- Flowers -------------------------------------------------------------

/** One petal pointing along `angle`, lifted by `lift` radians. */
export function petal(o) {
  const inner = col(o.inner), outer = col(o.outer), vein = col(o.vein ?? o.inner);
  const ph = rand(6.28), ph2 = rand(6.28), bend = rand(-0.12, 0.12);
  const ca = cos(o.angle), sa = sin(o.angle);
  return surface((u, vv) => {
    const v = vv * 2 - 1;
    const width = o.pointed
      ? o.w * pow(sin(PI * pow(u, 0.72)), 0.85)
      : o.w * pow(u, 0.62) * sqrt(max(0, 1 - pow(u, o.round ?? 5)));
    const edge = v * v;
    let along = o.len * u * (1 + (o.pointed ? 0 : 0.05 * sin(v * 5 + ph)));
    const across = v * width + bend * o.len * u * u;
    const ruffle = (o.ruffle ?? 0) * u * edge *
      (sin(u * 11 + v * 3 + ph) + 0.6 * sin(u * 21 - v * 5 + ph2));
    const tipRuffle = (o.ruffle ?? 0) * 0.7 * pow(u, 4) * sin(v * 9 + ph2);
    const cup = o.cup * o.len * (u - 1.25 * u * u);
    const groove = -o.w * 0.18 * exp(-edge * 26) * sin(PI * u);
    const z0 = cup + ruffle + tipRuffle + groove + edge * o.w * (o.curl ?? 0.2) * u;
    const cl = cos(o.lift), sl = sin(o.lift);
    const r = along * cl - z0 * sl * 0.5;
    const z = along * sl + z0 * cl + o.z;
    const shade = inner.clone().lerp(outer, smooth(u * 1.15));
    shade.lerp(vein, 0.35 * exp(-edge * 60) + 0.12 * pow(abs(sin(v * 24 + u * 3)), 6));
    shade.offsetHSL(0, 0, 0.018 * sin(v * 40 + ph) * u);
    return [o.x + r * ca - across * sa, o.y + r * sa + across * ca, z, shade];
  }, 46, 30, petalMaterial(o.rough));
}

function layers(x, y, size, spec, base) {
  const parts = [];
  spec.forEach(([count, len, w, lift, z, turn], i) => {
    for (let k = 0; k < count; k++)
      parts.push(petal({
        x, y, z: z * size, angle: (k / count) * 2 * PI + turn + rand(-0.12, 0.12),
        len: len * size * rand(0.92, 1.06), w: w * size * rand(0.92, 1.08), lift,
        ...base, ruffle: (base.ruffle ?? 0) * size,
      }));
  });
  return parts;
}

function stamens(x, y, size, n, colour, tip) {
  const stem = new THREE.MeshStandardMaterial({ color: col(colour), roughness: 0.6 });
  const dot = new THREE.MeshStandardMaterial({ color: col(tip), roughness: 0.8 });
  const parts = [];
  for (let i = 0; i < n; i++) {
    const a = (i / n) * 2 * PI + rand(0.5), r = size * rand(0.12, 0.3);
    const ex = x + cos(a) * r, ey = y + sin(a) * r, ez = size * rand(0.5, 0.62);
    parts.push(tube([[x, y, size * 0.1], [x + cos(a) * r * 0.4, y + sin(a) * r * 0.4, ez * 0.7], [ex, ey, ez]], size * 0.012, stem, 12));
    parts.push(ball(ex, ey, ez, size * 0.035, dot));
  }
  return parts;
}

export const maroonFlower = (x, y, s) => [
  layers(x, y, s, [[6, 1, 0.42, 0.1, 0, 0], [6, 0.82, 0.38, 0.4, 0.06, 0.5], [5, 0.6, 0.3, 0.75, 0.12, 0.2], [4, 0.38, 0.2, 1.1, 0.16, 0.7]],
    { inner: '#120205', outer: '#5a0716', vein: '#1c0308', cup: 0.25, ruffle: 0.1, round: 6, rough: 0.5 }),
  stamens(x, y, s * 0.8, 7, '#3a0a12', '#7a2030'),
];
export const creamFlower = (x, y, s) => [
  layers(x, y, s, [[5, 1, 0.5, 0.12, 0, 0.3], [5, 0.72, 0.4, 0.5, 0.08, 0.9]],
    { inner: '#c79f4c', outer: '#ffe9c6', vein: '#e9cd98', cup: 0.28, ruffle: 0.075, round: 6, rough: 0.7 }),
  stamens(x, y, s * 0.85, 12, '#d9cb8a', '#b58d3a'),
];
export const lily = (x, y, s, turn = 0) => [
  layers(x, y, s, [[3, 1, 0.2, 0.25, 0, turn], [3, 0.95, 0.27, 0.38, 0.04, turn + PI / 3]],
    { inner: '#1f0307', outer: '#6a0a1a', vein: '#270409', cup: 0.42, ruffle: 0.03, pointed: true, curl: -0.25, rough: 0.42 }),
  stamens(x, y, s, 6, '#a8505a', '#3a1208'),
];

// --- Fabric --------------------------------------------------------------

/** Silk running along a path. widths: [at, width] stops. */
export function silk(pts, widths, material, folds = 3.4) {
  const c = curve(pts);
  const width = (u) => {
    let i = 0;
    while (i < widths.length - 2 && u > widths[i + 1][0]) i++;
    const [a, wa] = widths[i], [b, wb] = widths[i + 1];
    return mix(wa, wb, smooth((u - a) / (b - a)));
  };
  const p1 = rand(6), p2 = rand(6), p3 = rand(6);
  return surface((u, v) => {
    const p = c.getPointAt(u), t = c.getTangentAt(u), w = width(u);
    const s = v - 0.5 + 0.035 * sin(u * 17 + p1) * (v < 0.5 ? 1 : -1);
    const q = v * folds * 2 * PI;
    // Folds drift, merge and fade along the cloth, unlike a pleated curtain.
    const drift = 3.2 * sin(u * 4.1 + p2) + 1.5 * sin(u * 9.7 + p3);
    const z = 13 * sin(q * 0.55 + drift) * (0.55 + 0.45 * sin(u * 8 + p1))
      + 7 * sin(q * 1.05 - 1.7 * drift + p3) * (0.5 + 0.5 * sin(u * 13 + v * 4 + p2))
      + 5 * sin(u * 27 + v * 9 + p1) * sin(PI * v) + 16 * sin(PI * v);
    return [p.x - t.y * s * w, -(p.y + t.x * s * w), p.z + z * min(1, w / 60)];
  }, 260, 110, material);
}

/** Curling ribbon: a slanted pen stroke swept along a path. */
export function ribbon(pts, w, material, slant = [0.35, 0.94]) {
  const c = curve(pts);
  return surface((u, v) => {
    const p = c.getPointAt(u), s = (v - 0.5) * w;
    return [p.x + slant[0] * s, -p.y + slant[1] * s, p.z + 2.5 * cos((v - 0.5) * PI)];
  }, 320, 10, material);
}

export function bow(x, y, s, material, { tails = true, tail = 1 } = {}) {
  const parts = [];
  for (const side of [-1, 1]) {
    // Back of the loop, then its front.
    for (const [zb, k] of [[-6, 0.9], [6, 1]])
      parts.push(surface((u, vv) => {
        const v = vv * 2 - 1;
        const flare = 0.17 + 0.5 * pow(sin(PI * 0.5 * min(1, u * 1.12)), 1.3) - 0.1 * pow(u, 6);
        const reach = s * k * (0.98 * u - 0.06 * v * v * u);
        const crease = sin(v * 8 + side) * (1 - u) * (1 - u) * 0.09 + sin(v * 5 - 1) * 0.045 * sin(PI * u);
        return [x + side * reach, y + v * flare * s * k - 0.16 * s * u,
          zb + s * (0.42 * sin(PI * pow(u, 0.8)) * (1 - 0.35 * v * v) + crease)];
      }, 60, 50, material));
    if (tails)
      parts.push(surface((u, vv) => {
        const v = vv * 2 - 1, len = 1.42 * tail * s;
        const w = s * (0.1 + 0.27 * pow(u, 0.8));
        const a = side * 0.52, along = len * u + abs(v) * 0.2 * s * u * u;
        const wave = 0.07 * s * sin(u * 6 + side);
        return [x + along * sin(a) + v * w * cos(a), y + along * cos(a) - v * w * sin(a),
          -12 + wave + s * 0.075 * sin(v * 5 + side * 1.5 + u * 2) * (0.4 + u)];
      }, 60, 36, material));
  }
  parts.push(surface((u, v) => {
    const a = u * 2 * PI, b = v * PI;
    const r = 1 + 0.07 * sin(a * 7);
    return [x + s * 0.15 * r * sin(b) * cos(a), y - s * 0.18 * cos(b), 16 + s * 0.2 * r * sin(b) * sin(a) + s * 0.12];
  }, 60, 30, material));
  return parts;
}

/** Stage curtain: swag between two tied-back panels, in a w-wide box. */
export function curtain(material) {
  const L = 55, R = 415, cx = (L + R) / 2;
  const parts = [];
  parts.push(surface((u, v) => {
    const t = u * 2 - 1, sag = 1 - t * t;
    const top = 16 + 70 * sag, bottom = 46 + 124 * pow(sag, 0.8);
    const pinch = smooth(min(u, 1 - u) * 6);
    const f = v * 6.2 * PI;
    return [mix(L, R, u), mix(top, bottom, v),
      16 + pinch * (9 * sin(f + 0.8 * sin(t * 4)) + 4 * sin(f * 1.7 + t * 5)) + 10 * sin(PI * v)];
  }, 220, 130, material));
  for (const side of [-1, 1])
    parts.push(surface((u, v) => {
      // u runs down, v from the outer edge to the inner one.
      const y = 12 + u * 398 * (1 - 0.13 * smooth((v - 0.3) / 0.7) * u) + 5 * sin(v * 26) * u;
      const outer = -50 * pow(u, 0.75) - 5;
      const inner = 6 + 52 * smooth(u * 2) + 6 * sin(u * 9) - 34 * smooth((u - 0.66) * 4);
      const x = mix(outer, inner, v);
      const f = v * 5 * 2 * PI + 0.5 * sin(u * 4 + side);
      const depth = 3 + 8 * smooth(u * 1.6);
      return [side < 0 ? L + x : R - x, y,
        depth * sin(f) + depth * 0.45 * sin(f * 2.1 + u * 3) + 4 * sin(PI * v)];
    }, 160, 150, material));
  return parts;
}

// --- Trinkets ------------------------------------------------------------

export function tassel(x, y, len, w, material, turn = 0) {
  const g = new THREE.Group();
  const add = (...m) => g.add(...m.flat());
  add(ball(0, 0, 6, w * 0.36, material, 1.15), ball(0, w * 0.55, 6, w * 0.3, material, 0.6));
  for (let i = 0; i < 90; i++) {
    const a = rand(2 * PI), r = sqrt(rand());
    const ex = cos(a) * r * w * 0.62, ez = sin(a) * r * w * 0.5;
    add(tube([[ex * 0.35, w * 0.55, 5 + ez * 0.4], [ex * 0.8, len * 0.4, 5 + ez], [ex + rand(-2, 2), len * rand(0.94, 1.03), 5 + ez]], w * 0.035, material, 12));
  }
  g.position.set(x, -y, 0);
  g.rotation.z = -turn;
  return g;
}

export function key(x, y, len) {
  const m = gold(), r = len * 0.12;
  const ring = (cx, cy, rad, t) => {
    const o = new THREE.Mesh(new THREE.TorusGeometry(rad, t, 14, 48), m);
    o.position.set(cx, -cy, 6);
    o.castShadow = true;
    return o;
  };
  const box = (cx, cy, w, h) => {
    const o = new THREE.Mesh(new THREE.BoxGeometry(w, h, 4), m);
    o.position.set(cx, -cy, 6);
    o.castShadow = true;
    return o;
  };
  const x0 = x + r * 2.6;
  return [
    ring(x, y, r, r * 0.24), ring(x + r * 1.15, y - r * 0.95, r * 0.75, r * 0.2), ring(x + r * 1.15, y + r * 0.95, r * 0.75, r * 0.2),
    ball(x0 - r * 0.4, y, 6, r * 0.36, m), ball(x0 + r * 0.3, y, 6, r * 0.26, m),
    tube([[x0 - r, y, 6], [x + len * 0.5, y, 6], [x + len * 0.88, y, 6]], r * 0.2, m),
    ball(x + len * 0.6, y, 6, r * 0.3, m), ball(x + len * 0.89, y, 6, r * 0.27, m),
    box(x + len * 0.72, y + r * 0.75, r * 0.4, r * 1.4), box(x + len * 0.82, y + r * 0.75, r * 0.4, r * 1.4),
    box(x + len * 0.77, y + r * 1.25, r * 1.1, r * 0.4),
  ];
}

/** Silver wax seal, raised from a drawn height map. */
export function seal(text = 'A&I') {
  const N = 256, c = document.createElement('canvas');
  c.width = c.height = N;
  const g = c.getContext('2d');
  g.fillStyle = '#000';
  g.fillRect(0, 0, N, N);
  g.filter = 'blur(2px)';
  g.fillStyle = '#777';
  g.beginPath();
  for (let i = 0; i <= 120; i++) {
    const a = (i / 120) * 2 * PI, r = 112 + 5 * sin(a * 5 + 1) + 4 * sin(a * 3) + 2.5 * sin(a * 9 + 2);
    g.lineTo(128 + cos(a) * r, 128 + sin(a) * r);
  }
  g.fill();
  g.strokeStyle = '#ddd'; g.lineWidth = 13;
  g.beginPath(); g.arc(128, 128, 90, 0, 7); g.stroke();
  g.fillStyle = '#4a4a4a';
  g.beginPath(); g.arc(128, 128, 80, 0, 7); g.fill();
  g.strokeStyle = '#888'; g.lineWidth = 3;
  g.beginPath(); g.arc(128, 128, 71, 0, 7); g.stroke();
  g.filter = 'blur(1.2px)';
  g.fillStyle = '#c4c4c4';
  g.font = '62px Viaoda';
  g.textAlign = 'center'; g.textBaseline = 'middle';
  g.fillText(text, 126, 134);
  const d = g.getImageData(0, 0, N, N).data;
  const h = (u, v) => d[4 * (min(N - 1, (v * N) | 0) * N + min(N - 1, (u * N) | 0))] / 255;
  const S = 240;
  return render(80, 80, () => {
    const m = surface((u, v) => {
      // Polar grid, so that the rim is round and has no background.
      const a = u * 2 * PI, k = v * (1 + (5 * sin(a * 5 + 1) + 4 * sin(a * 3) + 2.5 * sin(a * 9 + 2)) / 112);
      const x = 0.5 + cos(a) * k * 0.44, y = 0.5 + sin(a) * k * 0.44;
      return [x * 80, y * 80, 11 * h(x, y)];
    }, S * 1.5, S, new THREE.MeshPhysicalMaterial({ color: col('#b9b1ab'), roughness: 0.36, metalness: 0.35, clearcoat: 0.4, side: THREE.DoubleSide }));
    return m;
  }, { light: 3, envLight: 0.6 });
}
