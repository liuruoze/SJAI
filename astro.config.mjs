import { defineConfig } from 'astro/config';
import tailwind from '@astrojs/tailwind';

// SITE_BASE: 部署子路径。默认 '/'（内网根路径），GitHub Pages 设为 '/<repo>/'
// 通过环境变量注入，确保 CSS / JS / 路由 / 图片在同套代码下均可正确加载
const rawBase = process.env.SITE_BASE || '/';
const base = rawBase === '/' ? '/' : '/' + rawBase.replace(/^\/+|\/+$/g, '');

export default defineConfig({
  output: 'static',
  base,
  trailingSlash: 'always',
  site: process.env.SITE_URL || 'https://sjai.github.io',
  integrations: [tailwind({ applyBaseStyles: false })],
  build: { inlineStylesheets: 'auto' },
  vite: {
    build: { cssMinify: 'esbuild' },
  },
});
