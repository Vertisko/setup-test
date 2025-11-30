# PHPStorm Xdebug Setup - Krok za krokom

Tento návod vás prevedie kompletným nastavením Xdebug v PHPStorm pre tento Docker projekt.

## Predpoklady

- PHPStorm nainštalovaný
- Docker Desktop spustený
- Projekt setup-test otvorený v PHPStorm

## Krok 1: Spustenie Docker kontajnerov

Otvorte terminál v root adresári projektu a spustite:

```bash
docker-compose up -d --build
```

Overte, že kontajnery bežia:
```bash
docker-compose ps
```

Mali by ste vidieť tri kontajnery: `setup-test-php`, `setup-test-nginx`, `setup-test-db`

## Krok 2: Overenie Xdebug inštalácie

Skontrolujte, či je Xdebug nainštalovaný a zapnutý:

```bash
docker-compose exec php php -v
```

Výstup by mal obsahovať:
```
PHP 8.3.x (cli) ...
    with Xdebug v3.x.x, ...
```

Alebo detailnejšie:
```bash
docker-compose exec php php -m | grep xdebug
```

Mali by ste vidieť: `xdebug`

## Krok 3: Nastavenie PHP Interpretera v PHPStorm

### 3.1 Otvorte Settings
- **macOS**: `PHPStorm → Preferences` alebo `Cmd + ,`
- **Windows/Linux**: `File → Settings` alebo `Ctrl + Alt + S`

### 3.2 Pridajte Remote PHP Interpreter
1. Prejdite na: **PHP**
2. Kliknite na `...` vedľa **CLI Interpreter**
3. Kliknite na `+` → **From Docker, Vagrant, VM, WSL, Remote...**
4. Vyberte **Docker Compose**
5. Nastavte:
   - **Configuration files**: `./docker-compose.yml`
   - **Service**: `php`
   - **Lifecycle**: `Connect to existing container ('docker-compose exec')`
6. Kliknite **OK**

### 3.3 Overte PHP interpreter
PHPStorm by mal automaticky detekovať:
- **PHP version**: 8.3.x
- **Xdebug**: 3.x.x
- **Configuration file**: `/usr/local/etc/php/php.ini`

Kliknite **OK** pre potvrdenie.

## Krok 4: Konfigurácia Path Mappings

### 4.1 Otvorte PHP Servers
1. V Settings prejdite na: **PHP → Servers**
2. Kliknite na `+` pre pridanie nového servera
3. Nastavte:
   - **Name**: `setup-test` (⚠️ **DÔLEŽITÉ** - musí sa zhodovať s `PHP_IDE_CONFIG` v docker-compose.yml)
   - **Host**: `localhost`
   - **Port**: `8080`
   - **Debugger**: `Xdebug`

### 4.2 Nastavte Path Mappings
4. Označte **Use path mappings**
5. V tabuľke File/Directory namapujte:

| File/Directory | Absolute path on the server |
|----------------|----------------------------|
| `<Project root>` | `/var/www/html` |

Konkrétne by to malo vyzerať takto:
```
/Users/davidkakis/Dev/setup-test  →  /var/www/html
```

6. Kliknite **OK**

## Krok 5: Konfigurácia Debug Settings

### 5.1 Otvorte Debug Settings
V Settings prejdite na: **PHP → Debug**

### 5.2 Nastavte Debug Port
V sekcii **Xdebug**:
- **Debug port**: `9003` (⚠️ **DÔLEŽITÉ** - Xdebug 3 používa port 9003, nie 9000)

### 5.3 Upravte ďalšie nastavenia
Odznačte nasledujúce (pre plynulejší debugging):
- ❌ **Force break at first line when no path mapping specified**
- ❌ **Force break at first line when a script is outside the project**

Nechajte označené:
- ✅ **Can accept external connections**

### 5.4 Zvýšte max. počet simultánnych spojení (voliteľné)
- **Max. simultaneous connections**: `5` (default je 2)

Kliknite **Apply** a **OK**.

## Krok 6: Konfigurácia DBGp Proxy (voliteľné, ale odporúčané)

1. V Settings prejdite na: **PHP → Debug → DBGp Proxy**
2. Nastavte:
   - **IDE key**: `PHPSTORM`
   - **Host**: `localhost`
   - **Port**: `9003`

Kliknite **OK**.

## Krok 7: Spustenie Debug Session

### 7.1 Zapnite listening pre Debug Connections
V PHPStorm toolbar:
- Kliknite na ikonu **Start Listening for PHP Debug Connections** (ikona telefónu/slúchadla)
- Ikona by mala zožiaknuť (zelená)

Alebo použijte menu: **Run → Start Listening for PHP Debug Connections**

### 7.2 Nastavte Breakpoint
1. Otvorte súbor: `src/Controller/HealthController.php`
2. Kliknite na ľavý okraj (gutter) na riadku 24 (vo vnútri `healthCheck` metódy)
3. Mala by sa objaviť červená bodka

### 7.3 Spustite požiadavku
V prehliadači alebo pomocou curl:
```bash
curl http://localhost:8080/healthz
```

### 7.4 Čo by sa malo stať
1. PHPStorm by mal automaticky prejsť do popredia
2. Otvorí sa Debug panel (zvyčajne dole)
3. Vykonávanie sa zastaví na breakpointe
4. Môžete vidieť:
   - **Variables** - aktuálne premenné a ich hodnoty
   - **Call Stack** - zásobník volaní
   - **Console** - debug console

### 7.5 Ovládanie Debuggera
- **F9** / **Resume Program** (zelená šípka) - pokračovať po ďalší breakpoint
- **F8** / **Step Over** - vykonať aktuálny riadok a prejsť na ďalší
- **F7** / **Step Into** - vojsť do funkcie/metódy
- **Shift + F8** / **Step Out** - vyjsť z aktuálnej funkcie

## Krok 8: Browser Debug Extension (voliteľné, ale užitočné)

Pre jednoduchšie zapínanie/vypínanie debuggovania z prehliadača:

### Chrome/Edge
1. Nainštalujte [Xdebug Helper](https://chrome.google.com/webstore/detail/xdebug-helper/eadndfjplgieldjbigjakmdgkmoaaaoc)
2. Kliknite na ikonu extension
3. Vyberte **Debug**
4. Obnovte stránku

### Firefox
1. Nainštalujte [Xdebug Helper](https://addons.mozilla.org/en-US/firefox/addon/xdebug-helper-for-firefox/)
2. Postupujte rovnako ako pri Chrome

## Troubleshooting

### Problém: Debugger sa nepripája

**Riešenie 1: Skontrolujte Docker kontajner**
```bash
docker-compose exec php php -i | grep xdebug
```

Mali by ste vidieť nastavenia ako:
```
xdebug.mode => debug,coverage
xdebug.client_host => host.docker.internal
xdebug.client_port => 9003
```

**Riešenie 2: Skontrolujte Xdebug logy**
```bash
docker-compose exec php cat /var/log/xdebug.log
```

Ak log neexistuje alebo je prázdny, Xdebug sa nepokúša pripojiť.

**Riešenie 3: Overte Port 9003**
Uistite sa, že port 9003 nie je blokovaný firewall-om:
- **macOS**: `System Preferences → Security & Privacy → Firewall → Firewall Options`
- **Windows**: `Windows Defender Firewall → Allow an app`

**Riešenie 4: Reštartujte Docker kontajnery**
```bash
docker-compose down
docker-compose up -d --build
```

### Problém: "Cannot find file mapping"

**Riešenie**: Skontrolujte Path Mappings v **PHP → Servers**
- Server name **musí** byť `setup-test`
- Mapping **musí** byť: `<Project root> → /var/www/html`

### Problém: Debugger sa zastaví v nesprávnych súboroch

**Riešenie**: V **PHP → Debug**
- Odznačte **Force break at first line when no path mapping specified**
- Pridajte do **Exclude**: `/var/www/html/vendor`

### Problém: "Connection refused" alebo "Connection timeout"

**Riešenie**: Overte `host.docker.internal`
```bash
docker-compose exec php ping -c 1 host.docker.internal
```

Ak nefunguje, upravte `docker/php/xdebug.ini`:
```ini
; Namiesto host.docker.internal použite:
xdebug.client_host=172.17.0.1  # Linux
# alebo
xdebug.client_host=192.168.65.2  # macOS/Windows
```

Zistite správnu IP:
```bash
# Linux
ip route | grep docker0 | awk '{print $9}'

# macOS
docker run --rm alpine ip route | grep default | awk '{print $3}'
```

### Problém: Performance - Xdebug spomaľuje aplikáciu

**Riešenie**: Vypnite Xdebug, keď ho nepotrebujete

1. Upravte `docker/php/xdebug.ini`:
```ini
xdebug.start_with_request=trigger  # namiesto 'yes'
```

2. Reštartujte kontajnery:
```bash
docker-compose restart php
```

3. Debugging bude fungovať len s browser extension alebo s `XDEBUG_SESSION=PHPSTORM` cookie

## Overenie kompletného setupu

### Test 1: Základný debugging
```bash
curl http://localhost:8080/healthz
```
Debugger by sa mal zastaviť na breakpointe.

### Test 2: Remote debugging
1. Nastavte breakpoint v `public/index.php` na riadku 8
2. Obnovte stránku v prehliadači
3. Debugger by sa mal zastaviť

### Test 3: CLI debugging
```bash
docker-compose exec php php -dxdebug.mode=debug -dxdebug.start_with_request=yes bin/console about
```
Ak máte breakpoint v console commandoch, debugger by sa mal zastaviť.

## Súhrn - Quick Checklist

- [ ] Docker kontajnery bežia (`docker-compose ps`)
- [ ] Xdebug je nainštalovaný (`docker-compose exec php php -v`)
- [ ] PHP Interpreter v PHPStorm nastavený (Docker Compose, service: php)
- [ ] Server `setup-test` s path mapping `/var/www/html`
- [ ] Debug port nastavený na `9003`
- [ ] "Start Listening for PHP Debug Connections" zapnuté (zelená ikona)
- [ ] Breakpoint nastavený
- [ ] Požiadavka na `http://localhost:8080/healthz` vykonaná

Ak všetko funguje správne, PHPStorm by mal:
1. Automaticky prejsť do popredia
2. Zastaviť sa na breakpointe
3. Zobraziť Debug panel s premennými

---

**Ďalšie zdroje:**
- [PHPStorm Xdebug Docs](https://www.jetbrains.com/help/phpstorm/configuring-xdebug.html)
- [Xdebug 3 Documentation](https://xdebug.org/docs/)
- [Docker + Xdebug Guide](https://www.jetbrains.com/help/phpstorm/docker.html)

**Potrebujete pomoc?**
Ak máte stále problémy, skontrolujte:
1. Xdebug log: `docker-compose exec php cat /var/log/xdebug.log`
2. PHPStorm Event Log: `Help → Show Log in Finder/Explorer`
3. Docker logs: `docker-compose logs php`
