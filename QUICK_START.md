# 🚀 Quick Start Guide

## Momentálne beží server! ✅

**Server PID:** 30798  
**URL:** http://127.0.0.1:8000

## Otvorte v prehliadači:

### Safari / Chrome / Firefox
```
http://127.0.0.1:8000/healthz
```

### Postman
- **Method:** GET
- **URL:** `http://127.0.0.1:8000/healthz`
- **Headers:** (žiadne potrebné)

### cURL
```bash
curl http://127.0.0.1:8000/healthz
```

## Dostupné endpointy:

| Endpoint | Popis |
|----------|-------|
| `/healthz` | Všeobecný health check |
| `/livez` | Liveness probe |
| `/readyz` | Readiness probe |

## Spravovanie servera:

### Spustenie servera (ak nie je spustený)

**Pomocou scriptu:**
```bash
./start-server.sh
```

**Manuálne:**
```bash
php -S 127.0.0.1:8000 -t public/
```

### Zastavenie servera

**Pomocou scriptu:**
```bash
./stop-server.sh
```

**Manuálne (Ctrl+C):**
Stlačte `Ctrl+C` v terminály kde server beží

**Pomocou PID:**
```bash
# Nájdite PID
lsof -i :8000

# Zastavte proces
kill -9 <PID>
```

### Reštart servera

```bash
./stop-server.sh && ./start-server.sh
```

## Zmena portu

Ak chcete použiť iný port (napr. 8080):

```bash
./start-server.sh 8080
```

Alebo manuálne:
```bash
php -S 127.0.0.1:8080 -t public/
```

## Troubleshooting

### Problém: "Connection refused" v Safari/Postman

**Skontrolujte, či server beží:**
```bash
lsof -i :8000
```

Ak nebeží, spustite ho:
```bash
./start-server.sh
```

### Problém: "Address already in use"

Port 8000 už používa iný proces.

**Riešenie 1:** Zastavte existujúci proces
```bash
./stop-server.sh
./start-server.sh
```

**Riešenie 2:** Použite iný port
```bash
./start-server.sh 8001
```

### Problém: "Permission denied"

**Riešenie:**
```bash
chmod +x start-server.sh stop-server.sh
```

### Problém: Safari/Chrome cache

Skúste:
1. Hard refresh: `Cmd+Shift+R` (macOS) alebo `Ctrl+Shift+R` (Windows)
2. Otvorte v inkognito/private móde
3. Vyčistite cache prehliadača

### Problém: Postman "Could not get response"

**Skontrolujte URL:**
- ✅ `http://127.0.0.1:8000/healthz`
- ✅ `http://localhost:8000/healthz`
- ❌ `https://...` (nie HTTPS!)
- ❌ Chýbajúce `http://`

**Vypnite Postman Interceptor:**
- Settings → General → Interceptor → OFF

## Overenie že server funguje

```bash
# Test 1: Health check
curl http://127.0.0.1:8000/healthz

# Test 2: Liveness
curl http://127.0.0.1:8000/livez

# Test 3: Readiness
curl http://127.0.0.1:8000/readyz

# Test 4: Formatted output
curl http://127.0.0.1:8000/healthz | python3 -m json.tool
```

**Očakávaný výstup:**
```json
{
    "status": "healthy",
    "timestamp": "2025-11-27T23:10:53+00:00",
    "service": "setup-test",
    "version": "1.0.0",
    "checks": {
        "application": "ok",
        "php": {
            "version": "8.5.0",
            "status": "ok"
        }
    }
}
```

## Aktuálny status servera

```bash
# Skontrolujte či server beží
lsof -i :8000

# Zobrazte server logy (ak beží cez script)
tail -f /tmp/symfony-server.log

# Skontrolujte PHP verziu
php -v
```

## Potrebujete Docker namiesto lokálneho servera?

```bash
docker-compose up -d
```

Viac info v [README.md](README.md)
