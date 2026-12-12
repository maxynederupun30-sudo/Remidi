# Aplikasi Full-Stack Manajemen Menu & Stok Kafe

Proyek Remedial Praktikum Pengembangan Aplikasi Web (PAW) — 2026  
**Stack:** Express 5 + TypeORM + PostgreSQL 16 (Backend) & SvelteKit + Svelte 5 Runes + Adapter Static (Frontend)

## Struktur Folder
- `remedial-api-kafe/` — Backend REST API dengan autentikasi JWT
- `remedial-web-kafe/` — Frontend SPA SvelteKit

## Cara Menjalankan

### 1. Database PostgreSQL
Buat database kosong bernama `kafe_db`:
```sql
CREATE DATABASE kafe_db;
```

### 2. Jalankan Backend (`remedial-api-kafe`)
```bash
cd remedial-api-kafe
cp .env.example .env
npm install
npm run dev
```
Server berjalan di `http://localhost:4000`.

### 3. Jalankan Frontend (`remedial-web-kafe`)
```bash
cd remedial-web-kafe
cp .env.example .env
npm install
npm run dev
```
Aplikasi web berjalan di `http://localhost:5173`.
