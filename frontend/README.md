# Frontend — Saúde Cidadã

SPA em React 19 + Vite + TypeScript + Tailwind CSS v4 + Leaflet, consumindo
`/api` do backend e roteando por perfil (cidadão, curadoria, UBS).

```sh
npm install
npm run dev      # http://localhost:5173 (proxy /api -> http://localhost:8000)
npm run build    # gera dist/ (usado no build multi-stage do Docker)
```

Em produção a aplicação é servida pelo nginx não-provisionado na porta 8080,
com fallback de SPA e proxy de `/api` para o serviço `api`.
