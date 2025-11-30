# Setup Test - Symfony 7.4 Application

PHP aplikácia založená na Symfony 7.4 LTS s Docker vývojovým prostredím.

> **💡 Lokálne spustenie bez Dockeru**: Ak chcete spustiť projekt lokálne bez Dockeru, pozrite si [LOCAL_SETUP.md](LOCAL_SETUP.md)

## Požiadavky (Docker setup)

- Docker
- Docker Compose

## Inštalácia a spustenie (Docker)

1. Naklonujte repozitár alebo prejdite do adresára projektu:
```bash
cd setup-test
```

2. Spustite Docker kontajnery:
```bash
docker-compose up -d
```

3. Aplikácia bude dostupná na: http://localhost:8080

## Služby

- **PHP 8.3-FPM** - PHP runtime s Xdebug
- **Nginx** - Webový server (port 8080)
- **PostgreSQL 16** - Databáza (port 5432)

## Príkazy

### Spustenie kontajnerov
```bash
docker-compose up -d
```

### Zastavenie kontajnerov
```bash
docker-compose down
```

### Zobrazenie logov
```bash
docker-compose logs -f
```

### Vstup do PHP kontajnera
```bash
docker-compose exec php bash
```

### Spustenie Symfony príkazov
```bash
docker-compose exec php bin/console [príkaz]
```

### Inštalácia závislostí
```bash
docker-compose exec php composer install
```

## Databáza

- Host: localhost (alebo `database` z PHP kontajnera)
- Port: 5432
- Databáza: app
- Užívateľ: app
- Heslo: !ChangeMe!

## Štruktúra projektu

```
setup-test/
├── config/              # Symfony konfigurácia
├── docker/              # Docker konfiguračné súbory
│   └── nginx/
│       └── nginx.conf
├── public/              # Verejný adresár (document root)
│   └── index.php
├── src/                 # Zdrojové kódy aplikácie
│   └── Kernel.php
├── var/                 # Cache a logy
├── .env                 # Konfiguračné premenné
├── docker-compose.yml   # Docker Compose konfigurácia
├── Dockerfile           # PHP Docker image
└── composer.json        # PHP závislosti
```

## Vývoj

Po prvom spustení je potrebné nainštalovať Symfony závislosti:

```bash
docker-compose exec php composer install
```

Symfony aplikácia beží v `dev` režime s debuggingom.

## Health Check Endpoints

Aplikácia poskytuje tri health check endpointy pre monitorovanie a orchestráciu (napr. Kubernetes):

### `/healthz` - General Health Check
Všeobecný health check endpoint, ktorý vracia stav aplikácie.

```bash
curl http://localhost:8080/healthz
```

Odpoveď:
```json
{
    "status": "healthy",
    "timestamp": "2024-11-27T10:30:00+00:00",
    "service": "setup-test",
    "version": "1.0.0",
    "checks": {
        "application": "ok",
        "php": {
            "version": "8.3.x",
            "status": "ok"
        }
    }
}
```

### `/livez` - Liveness Probe
Jednoduchý liveness check - overuje, či aplikácia beží.

```bash
curl http://localhost:8080/livez
```

Odpoveď:
```json
{
    "status": "alive",
    "timestamp": "2024-11-27T10:30:00+00:00"
}
```

### `/readyz` - Readiness Probe
Readiness check - overuje, či je aplikácia pripravená prijímať požiadavky.

```bash
curl http://localhost:8080/readyz
```

Odpoveď:
```json
{
    "status": "ready",
    "timestamp": "2024-11-27T10:30:00+00:00"
}
```

**Použitie v Kubernetes:**
```yaml
livenessProbe:
  httpGet:
    path: /livez
    port: 80
  initialDelaySeconds: 3
  periodSeconds: 3

readinessProbe:
  httpGet:
    path: /readyz
    port: 80
  initialDelaySeconds: 5
  periodSeconds: 5
```

## Xdebug - Debugovanie

Projekt má nainštalovaný a nakonfigurovaný Xdebug 3 pre remote debugging.

> **📖 Detailný návod pre PHPStorm**: Pozrite si [PHPSTORM_XDEBUG_SETUP.md](PHPSTORM_XDEBUG_SETUP.md) pre kompletný krok-za-krokom návod na nastavenie Xdebug v PHPStorm.

### Konfigurácia

Xdebug je automaticky nakonfigurovaný s týmito nastaveniami:
- **Port**: 9003 (Xdebug 3 default)
- **IDE Key**: PHPSTORM
- **Client Host**: host.docker.internal
- **Modes**: debug, coverage

### Nastavenie PHPStorm

1. Otvorte **Settings/Preferences → PHP → Servers**
2. Pridajte nový server:
   - **Name**: `setup-test` (musí sa zhodovať s `PHP_IDE_CONFIG`)
   - **Host**: `localhost`
   - **Port**: `8080`
   - **Debugger**: Xdebug
   - Označte **Use path mappings**
   - Mapujte project root na `/var/www/html`

3. **Settings/Preferences → PHP → Debug**:
   - Nastavte **Debug port**: `9003`
   - Odznačte **Force break at first line when no path mapping specified**
   - Odznačte **Force break at first line when a script is outside the project**

4. Zapnite **Start Listening for PHP Debug Connections** (ikonka telefónu v toolbar)

5. Nastavte breakpoint a spustite aplikáciu v prehliadači

### Nastavenie VS Code

1. Nainštalujte rozšírenie **PHP Debug** (xdebug.php-debug)

2. Vytvorte `.vscode/launch.json`:
```json
{
    "version": "0.2.0",
    "configurations": [
        {
            "name": "Listen for Xdebug",
            "type": "php",
            "request": "launch",
            "port": 9003,
            "pathMappings": {
                "/var/www/html": "${workspaceFolder}"
            }
        }
    ]
}
```

3. Spustite debugging (F5) a nastavte breakpoint

### Overenie Xdebug

Skontrolujte, či je Xdebug nainštalovaný:

```bash
docker-compose exec php php -v
```

Alebo zobrazte PHP info:

```bash
docker-compose exec php php -i | grep xdebug
```

### Troubleshooting

Ak debugging nefunguje:

1. Skontrolujte logy:
```bash
docker-compose exec php cat /var/log/xdebug.log
```

2. Overte, že port 9003 nie je blokovaný firewall-om

3. Pre macOS/Windows Docker Desktop, `host.docker.internal` by malo fungovať automaticky

4. Reštartujte kontajnery:
```bash
docker-compose down && docker-compose up -d --build
```
