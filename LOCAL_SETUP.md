# Lokálne spustenie projektu bez Dockeru

Tento návod vám ukáže, ako spustiť Symfony aplikáciu lokálne na vašom počítači bez použitia Dockeru.

## 🚀 Quick Start (už máte PHP a Composer)

```bash
# 1. Prejdite do projektu
cd /Users/davidkakis/Dev/setup-test

# 2. Spustite server pomocou scriptu
./start-server.sh

# Alebo manuálne:
php -S 127.0.0.1:8000 -t public/
```

**Server beží na:** http://127.0.0.1:8000

**Otvorte v prehliadači:**
- http://127.0.0.1:8000/healthz
- http://127.0.0.1:8000/livez
- http://127.0.0.1:8000/readyz

**Zastavenie servera:**
```bash
./stop-server.sh
# Alebo stlačte Ctrl+C v terminály kde server beží
```

---

## Požiadavky

### 1. PHP 8.3 alebo vyššie

**Overenie:**
```bash
php -v
```

Mali by ste vidieť `PHP 8.3.x` alebo vyššiu verziu.

**Inštalácia PHP (ak nemáte):**

**macOS (Homebrew):**
```bash
brew install php@8.3
brew link php@8.3
```

**Ubuntu/Debian:**
```bash
sudo add-apt-repository ppa:ondrej/php
sudo apt update
sudo apt install php8.3 php8.3-cli php8.3-common php8.3-curl php8.3-mbstring php8.3-xml php8.3-pgsql php8.3-intl php8.3-zip
```

**Windows:**
- Stiahnite PHP z [windows.php.net](https://windows.php.net/download/)
- Alebo použite [XAMPP](https://www.apachefriends.org/) / [Laragon](https://laragon.org/)

### 2. PHP Extensions

Potrebné rozšírenia (zvyčajne už nainštalované):
```bash
php -m | grep -E 'ctype|iconv|mbstring|pdo|pdo_pgsql|pgsql|tokenizer|xml'
```

Ak niečo chýba:

**macOS:**
```bash
# Väčšina rozšírení je už v PHP
pecl install pdo_pgsql pgsql
```

**Ubuntu/Debian:**
```bash
sudo apt install php8.3-pgsql php8.3-mbstring php8.3-xml php8.3-intl
```

### 3. Composer

**Overenie:**
```bash
composer --version
```

**Inštalácia (ak nemáte):**
```bash
# macOS/Linux
curl -sS https://getcomposer.org/installer | php
sudo mv composer.phar /usr/local/bin/composer

# Windows - stiahnite inštalátor:
# https://getcomposer.org/download/
```

### 4. PostgreSQL (voliteľné, pre databázu)

Ak potrebujete databázu lokálne:

**macOS:**
```bash
brew install postgresql@16
brew services start postgresql@16
```

**Ubuntu/Debian:**
```bash
sudo apt install postgresql-16
sudo systemctl start postgresql
```

**Windows:**
- Stiahnite z [postgresql.org](https://www.postgresql.org/download/windows/)

## Inštalácia projektu

### Krok 1: Prejdite do adresára projektu

```bash
cd /Users/davidkakis/Dev/setup-test
```

### Krok 2: Nainštalujte závislosti

```bash
composer install
```

Tento príkaz:
- Načíta všetky Symfony balíčky
- Vytvorí `vendor/` adresár
- Nastaví autoloading

**Poznámka:** Ak dostanete chybu o chýbajúcich rozšíreniach, nainštalujte ich (pozri vyššie).

### Krok 3: Skopírujte a upravte .env súbor

```bash
# Skopírujte .env na .env.local
cp .env .env.local
```

Otvorte `.env.local` a upravte nastavenia:

```bash
# Pre lokálny vývoj
APP_ENV=dev
APP_SECRET=vygenerujte-vlastny-secret-string

# Databáza - upravte podľa vášho lokálneho PostgreSQL
# Formát: postgresql://username:password@host:port/database
DATABASE_URL="postgresql://postgres:postgres@127.0.0.1:5432/setup_test?serverVersion=16&charset=utf8"

# Alebo ak nepoužívate databázu, môžete použiť SQLite:
# DATABASE_URL="sqlite:///%kernel.project_dir%/var/data.db"
```

**Generovanie APP_SECRET:**
```bash
php -r "echo bin2hex(random_bytes(16)) . PHP_EOL;"
```

### Krok 4: Vytvorte potrebné adresáre

```bash
mkdir -p var/cache var/log var/profiler
chmod -R 777 var/
```

### Krok 5: Vyčistite cache (voliteľné)

```bash
php bin/console cache:clear
```

## Spustenie aplikácie

### Možnosť 1: Symfony CLI (odporúčané)

**Inštalácia Symfony CLI:**

**macOS/Linux:**
```bash
curl -sS https://get.symfony.com/cli/installer | bash
```

Pridajte do PATH (ak potrebujete):
```bash
# Pridajte do ~/.zshrc alebo ~/.bashrc
export PATH="$HOME/.symfony5/bin:$PATH"
```

**Windows:**
```bash
# PowerShell
scoop install symfony-cli
```

**Spustenie servera:**
```bash
symfony server:start
```

Alebo na pozadí:
```bash
symfony server:start -d
```

Aplikácia bude dostupná na: **http://localhost:8000** (alebo iný port, ak 8000 je obsadený)

**Zastavenie:**
```bash
symfony server:stop
```

### Možnosť 2: PHP Built-in Server

```bash
php -S localhost:8000 -t public/
```

Aplikácia bude dostupná na: **http://localhost:8000**

**Poznámka:** Tento server je určený len pre vývoj, nie pre produkciu!

### Možnosť 3: Local Apache/Nginx

Ak máte lokálny Apache alebo Nginx, nakonfigurujte Virtual Host.

**Apache Virtual Host (`/etc/apache2/sites-available/setup-test.conf`):**
```apache
<VirtualHost *:80>
    ServerName setup-test.local
    DocumentRoot /Users/davidkakis/Dev/setup-test/public

    <Directory /Users/davidkakis/Dev/setup-test/public>
        AllowOverride All
        Require all granted
        FallbackResource /index.php
    </Directory>

    ErrorLog /var/log/apache2/setup-test_error.log
    CustomLog /var/log/apache2/setup-test_access.log combined
</VirtualHost>
```

Aktivujte a reštartujte:
```bash
sudo a2ensite setup-test.conf
sudo systemctl restart apache2
```

Pridajte do `/etc/hosts`:
```
127.0.0.1   setup-test.local
```

**Nginx Virtual Host (`/etc/nginx/sites-available/setup-test`):**
```nginx
server {
    listen 80;
    server_name setup-test.local;
    root /Users/davidkakis/Dev/setup-test/public;

    location / {
        try_files $uri /index.php$is_args$args;
    }

    location ~ ^/index\.php(/|$) {
        fastcgi_pass 127.0.0.1:9000;  # alebo unix socket
        fastcgi_split_path_info ^(.+\.php)(/.*)$;
        include fastcgi_params;
        fastcgi_param SCRIPT_FILENAME $realpath_root$fastcgi_script_name;
        fastcgi_param DOCUMENT_ROOT $realpath_root;
        internal;
    }

    location ~ \.php$ {
        return 404;
    }
}
```

Aktivujte a reštartujte:
```bash
sudo ln -s /etc/nginx/sites-available/setup-test /etc/nginx/sites-enabled/
sudo systemctl restart nginx
sudo systemctl restart php8.3-fpm  # Ubuntu/Debian
```

## Overenie inštalácie

### Test 1: Základná stránka
```bash
curl http://localhost:8000/
```

### Test 2: Health check endpoint
```bash
curl http://localhost:8000/healthz
```

Mali by ste dostať JSON odpoveď:
```json
{
    "status": "healthy",
    "timestamp": "2024-11-27T...",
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

### Test 3: Symfony info
```bash
php bin/console about
```

Mali by ste vidieť informácie o aplikácii, verzii Symfony, prostredí, atď.

## Nastavenie databázy (ak ju používate)

### Krok 1: Vytvorte databázu

```bash
# Pripojte sa k PostgreSQL
psql -U postgres

# V PostgreSQL konzole
CREATE DATABASE setup_test;
CREATE USER setup_user WITH PASSWORD 'secure_password';
GRANT ALL PRIVILEGES ON DATABASE setup_test TO setup_user;
\q
```

### Krok 2: Aktualizujte .env.local

```bash
DATABASE_URL="postgresql://setup_user:secure_password@127.0.0.1:5432/setup_test?serverVersion=16&charset=utf8"
```

### Krok 3: Spustite migrácie (ak existujú)

```bash
php bin/console doctrine:migrations:migrate
```

## Xdebug pre lokálny vývoj

### Inštalácia Xdebug

**macOS (Homebrew):**
```bash
pecl install xdebug
```

**Ubuntu/Debian:**
```bash
sudo apt install php8.3-xdebug
```

**Windows:**
- Stiahnite DLL z [xdebug.org](https://xdebug.org/download)
- Umiestnite do `ext/` adresára PHP
- Pridajte do `php.ini`: `zend_extension=php_xdebug.dll`

### Konfigurácia Xdebug

Vytvorte súbor `/etc/php/8.3/cli/conf.d/99-xdebug.ini` (cesta sa môže líšiť):

```ini
[xdebug]
zend_extension=xdebug.so

xdebug.mode=debug,coverage
xdebug.start_with_request=yes
xdebug.client_host=127.0.0.1
xdebug.client_port=9003
xdebug.idekey=PHPSTORM
```

**macOS - zistite php.ini cestu:**
```bash
php --ini
```

**Overte Xdebug:**
```bash
php -v
# Mali by ste vidieť: with Xdebug v3.x.x
```

### PHPStorm nastavenie pre lokálny Xdebug

1. **PHP Interpreter:**
   - Settings → PHP
   - CLI Interpreter: vyberte lokálny PHP 8.3
   - Overte, že Xdebug je detekovaný

2. **Server:**
   - Settings → PHP → Servers
   - Name: `localhost`
   - Host: `localhost`
   - Port: `8000` (alebo váš port)
   - Debugger: Xdebug
   - **Nemusíte** nastavovať path mappings (už ste v lokálnom súborovom systéme)

3. **Debug Settings:**
   - Settings → PHP → Debug
   - Debug port: `9003`

4. **Spustite listening** a nastavte breakpoint
5. Obnovte stránku v prehliadači

## Užitočné príkazy

### Vývojové nástroje

```bash
# Vyčistenie cache
php bin/console cache:clear

# Zoznam všetkých routes
php bin/console debug:router

# Informácie o aplikácii
php bin/console about

# Spustenie testov (ak sú)
php bin/phpunit

# Kontrola kódu
vendor/bin/phpstan analyse src
```

### Symfony CLI nástroje

```bash
# Kontrola security vulnerabilities
symfony check:security

# Kontrola requirements
symfony check:requirements

# Otvorenie aplikácie v prehliadači
symfony open:local

# Logy v reálnom čase
symfony server:log
```

## Troubleshooting

### Problém: "Class not found" chyby

**Riešenie:**
```bash
composer dump-autoload
php bin/console cache:clear
```

### Problém: Permission denied na var/

**Riešenie:**
```bash
chmod -R 777 var/
# alebo bezpečnejšie:
sudo chown -R $USER:$USER var/
chmod -R 775 var/
```

### Problém: Port 8000 je už obsadený

**Riešenie 1 - Symfony CLI:**
```bash
symfony server:start --port=8001
```

**Riešenie 2 - PHP Server:**
```bash
php -S localhost:8001 -t public/
```

### Problém: PostgreSQL connection refused

**Riešenie:**
```bash
# Skontrolujte, či PostgreSQL beží
# macOS:
brew services list

# Linux:
sudo systemctl status postgresql

# Spustite PostgreSQL ak nebeží:
# macOS:
brew services start postgresql@16

# Linux:
sudo systemctl start postgresql
```

### Problém: Chýbajúce PHP extensions

**Riešenie:**
```bash
# Zistite, ktoré extensions chýbajú
composer install
# Chybová správa vám povie, čo inštalovať

# macOS:
pecl install <extension-name>

# Ubuntu/Debian:
sudo apt install php8.3-<extension-name>
```

## Porovnanie: Docker vs Lokálne

| Aspekt | Docker | Lokálne |
|--------|--------|---------|
| **Setup** | Jednoduchý (docker-compose up) | Komplexnejší (inštalácia PHP, extensions, atď.) |
| **Výkon** | Mierne pomalší (Mac/Windows) | Rýchlejší |
| **Izolácia** | Úplná (nezávislé od systému) | Žiadna (používa systémový PHP) |
| **Databáza** | Zahrnutá v kontejneri | Musí sa inštalovať samostatne |
| **Xdebug** | Path mappings potrebné | Priame (žiadne mappings) |
| **Konzistencia** | Rovnaké na všetkých PC | Závisí od lokálnej konfigurácie |
| **Odporúčanie** | Produkčný vývoj, tímy | Rýchle prototypy, učenie |

## Odporúčanie

Pre tento projekt odporúčame:
- **Docker** - ak pracujete v tíme alebo chcete konzistentné prostredie
- **Lokálne** - ak pracujete sami a chcete maximálny výkon

Môžete použiť oba prístupy podľa potreby!

---

**Potrebujete pomoc?**
- [Symfony Docs - Setup](https://symfony.com/doc/current/setup.html)
- [Symfony CLI Docs](https://symfony.com/download)
- [PHP Installation Guide](https://www.php.net/manual/en/install.php)
