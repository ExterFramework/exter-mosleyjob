# exter-mosleyjob (Refactored)

Script pekerjaan **Mosley Vehicle Upgrade** untuk FiveM dengan arsitektur modular, dukungan multi-framework, multi-inventory, dan kompatibilitas multi fuel system.

## Fitur Utama

- Dukungan framework:
  - QBCore
  - Qbox
  - ESX
  - Standalone (fallback terbatas)
- Dukungan inventory:
  - `qb-inventory`
  - `ox_inventory`
  - `qs-inventory` (mode framework/fallback)
  - `esx_inventory` / `esx_inventoryhud` (mode framework/fallback)
- Dukungan fuel system:
  - `LegacyFuel`
  - `cdn-fuel`
  - `ox_fuel`
  - `qb-fuel`
  - fallback native GTA fuel
- Auto-detection framework/inventory/fuel (bisa override via config).
- Sistem job group-based (melalui `exter-groupsystem`).
- Upgrade item-based dengan validasi jarak, status job, dan progress sinkron.
- Cleanup entity, blip, dan zone saat resource stop.

## Struktur File

- `fxmanifest.lua` – registrasi resource.
- `config.lua` – semua konfigurasi utama.
- `shared/bridge.lua` – auto detection framework/inventory/fuel.
- `client/core.lua` – adapter client (notify, progressbar, spawn vehicle, key, fuel).
- `client/main.lua` – flow gameplay job.
- `server/core.lua` – adapter server (player, item, money, usable item).
- `server/main.lua` – logika job server.

## Instalasi

1. Letakkan folder resource ini ke dalam `resources/[jobs]/exter-mosleyjob`.
2. Pastikan dependency minimum aktif:
   - `PolyZone`
   - `interact`
   - `exter-groupsystem`
   - `exter-status`
3. Aktifkan framework pilihan Anda (`qb-core`, `qbx_core`, atau `es_extended`).
4. Aktifkan inventory/fuel resource yang ingin digunakan.
5. Tambahkan ke `server.cfg`:
   ```cfg
   ensure exter-mosleyjob
   ```
6. Restart server.

## Konfigurasi (`config.lua`)

### Framework

```lua
Framework = 'auto' -- auto | qbcore | qbox | esx | standalone
```

Jika `auto`, script mendeteksi urutan: `qbx_core` → `qb-core` → `es_extended` → standalone.

### Inventory

```lua
Inventory = 'auto' -- auto | qb-inventory | ox_inventory | qs-inventory | esx_inventory | framework
```

Jika `auto`, script mendeteksi inventory populer yang aktif, lalu fallback ke inventory bawaan framework.

### Fuel

```lua
FuelSystem = 'auto' -- auto | legacyfuel | cdn-fuel | ox_fuel | qb-fuel | none
SpawnFuel = 100.0
```

### Pembayaran & Cooldown

```lua
Payment = { min = 400, max = 650 }
Cooldown = 120000
GainRep = 1
```

## Cara Kerja Singkat

1. Player memulai job dari NPC dialog.
2. Customer muncul dan menawarkan kendaraan.
3. Player membawa kendaraan ke Mosley.
4. Server memberikan item upgrade acak.
5. Player memasang upgrade menggunakan item.
6. Setelah semua upgrade selesai, kendaraan dikembalikan.
7. Reward cash + reputation diberikan.

## Menambahkan Item (Semua Framework/Inventory)

Gunakan item berikut:

- `headlights`
- `livery`
- `neon`
- `color`
- `platecolor`
- `horns`

### QBCore / qb-inventory

Tambahkan ke `qb-core/shared/items.lua`:

```lua
['headlights'] = { name = 'headlights', label = 'Headlights Upgrade', weight = 1000, type = 'item', image = 'part.png', unique = true, useable = true, shouldClose = true, description = 'Upgrade headlights.' },
['livery'] = { name = 'livery', label = 'Livery Upgrade', weight = 1000, type = 'item', image = 'part.png', unique = true, useable = true, shouldClose = true, description = 'Change livery.' },
['neon'] = { name = 'neon', label = 'Neon Upgrade', weight = 1000, type = 'item', image = 'part.png', unique = true, useable = true, shouldClose = true, description = 'Install neon.' },
['color'] = { name = 'color', label = 'Color Upgrade', weight = 1000, type = 'item', image = 'part.png', unique = true, useable = true, shouldClose = true, description = 'Paint vehicle.' },
['platecolor'] = { name = 'platecolor', label = 'Plate Upgrade', weight = 1000, type = 'item', image = 'part.png', unique = true, useable = true, shouldClose = true, description = 'Plate style.' },
['horns'] = { name = 'horns', label = 'Horn Upgrade', weight = 1000, type = 'item', image = 'part.png', unique = true, useable = true, shouldClose = true, description = 'Change horn.' },
```

### Qbox

Tambahkan item pada resource item yang digunakan Qbox (umumnya kompatibel struktur QBCore). Pastikan nama item **sama persis** dengan daftar di atas.

### ESX

Tambahkan item ke tabel item ESX Anda (misal `items` di database atau file item tergantung distribusi ESX). Field minimum:

- `name`
- `label`
- `weight`
- `usable = 1`

Contoh SQL ringkas:

```sql
INSERT INTO items (name, label, weight) VALUES
('headlights', 'Headlights Upgrade', 1),
('livery', 'Livery Upgrade', 1),
('neon', 'Neon Upgrade', 1),
('color', 'Color Upgrade', 1),
('platecolor', 'Plate Upgrade', 1),
('horns', 'Horn Upgrade', 1);
```

### ox_inventory

Tambahkan ke `ox_inventory/data/items.lua` (atau file item kustom Anda):

```lua
['headlights'] = { label = 'Headlights Upgrade', weight = 1000, stack = true, close = true },
['livery'] = { label = 'Livery Upgrade', weight = 1000, stack = true, close = true },
['neon'] = { label = 'Neon Upgrade', weight = 1000, stack = true, close = true },
['color'] = { label = 'Color Upgrade', weight = 1000, stack = true, close = true },
['platecolor'] = { label = 'Plate Upgrade', weight = 1000, stack = true, close = true },
['horns'] = { label = 'Horn Upgrade', weight = 1000, stack = true, close = true },
```

### qs-inventory / lainnya

Tambahkan item sesuai format inventory masing-masing, dengan **nama item wajib sama**. Script akan menggunakan adapter inventory yang aktif / fallback framework.

## Troubleshooting

- **Job tidak mulai**: pastikan player sudah punya group (`GroupID != 0`) dan tidak cooldown.
- **Item tidak terpakai**: pastikan item name benar & sudah terdaftar di inventory.
- **Fuel tidak terset**: ubah `FuelSystem` manual jika auto-detection tidak sesuai.
- **Tidak dapat spawn kendaraan**: cek area spawn tidak terhalang kendaraan lain.

## Catatan Kompatibilitas

Mode `standalone` tersedia sebagai fallback dasar (notify/progress/spawn native), tetapi pengalaman terbaik tetap dengan framework penuh + inventory + fuel resource.
