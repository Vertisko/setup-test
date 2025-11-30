# Xdebug Setup pre Lokálne PHP (bez Dockeru)

Tento návod je pre **lokálne spustenie** projektu (PHP server na vašom Mac). Pre Docker setup použite [PHPSTORM_XDEBUG_SETUP.md](PHPSTORM_XDEBUG_SETUP.md).

## ⚡ Quick Setup (3 kroky)

### 1. Aktivujte Xdebug

```bash
./setup-xdebug-local.sh
```

Tento script:
- Vytvorí Xdebug konfiguráciu v `/opt/homebrew/etc/php/8.5/conf.d/ext-xdebug.ini`
- Aktivuje Xdebug pre váš lokálny PHP
- Overí inštaláciu

### 2. Reštartujte PHP server

```bash
./stop-server.sh
./start-server.sh
```

### 3. Nastavte PHPStorm (pozri nižšie)

---

## 🔧 Manuálny Setup (ak nechcete použiť script)

### Krok 1: Vytvorte Xdebug konfiguráciu

```bash
sudo nano /opt/homebrew/etc/php/8.5/conf.d/ext-xdebug.ini
```

Vložte tento obsah:

```ini
[xdebug]
zend_extension="/opt/homebrew/lib/php/pecl/20230831/xdebug.so"

xdebug.mode=debug,coverage,develop
xdebug.start_with_request=trigger
xdebug.client_host=127.0.0.1
xdebug.client_port=9003
xdebug.idekey=PHPSTORM
xdebug.log=/tmp/xdebug.log
xdebug.log_level=7
```

Uložte: `Ctrl+O`, Enter, `Ctrl+X`

### Krok 2: Overte Xdebug

```bash
php -v
```

Mali by ste vidieť:
```
PHP 8.5.0 (cli) ...
    with Xdebug v3.x.x, ...
```

Ak nie, reštartujte terminál alebo skontrolujte cestu k xdebug.so.

---

## 🎯 PHPStorm Konfigurácia (JEDNODUCHŠIE ako Docker!)

### Výhoda lokálneho setupu:
✅ **Žiadne path mappings!**  
✅ PHPStorm vidí súbory priamo  
✅ Rýchlejší debugging

### Krok 1: PHP Interpreter

1. Otvorte **Settings** (`Cmd+,`)
2. **PHP** → **CLI Interpreter**
3. Mali by ste vidieť váš lokálny PHP 8.5.0
4. Overte že **Xdebug** je zobrazený (napr. `Xdebug 3.4.0`)

Ak nie je:
- Kliknite na `...` vedľa CLI Interpreter
- Kliknite Refresh (ikona reload)
- Xdebug by sa mal objaviť

### Krok 2: Debug Settings

1. **Settings** → **PHP** → **Debug**
2. **Xdebug sekcia:**
   - **Debug port**: `9003`
3. **Odznačte:**
   - ❌ Force break at first line when no path mapping specified
   - ❌ Force break at first line when a script is outside the project
4. **Nechajte označené:**
   - ✅ Can accept external connections
5. Kliknite **Apply** a **OK**

### Krok 3: Server Configuration (NIE je potrebné Path Mapping! 🎉)

1. **Settings** → **PHP** → **Servers**
2. Kliknite `+` pre nový server:
   - **Name**: `localhost`
   - **Host**: `localhost`
   - **Port**: `8000`
   - **Debugger**: Xdebug
   - **⚠️ NEPOTREBUJETE** označovať "Use path mappings"!
3. Kliknite **OK**

---

## 🚀 Ako debugovať

### Príprava:

1. **Zapnite listening** v PHPStorm
   - Kliknite na ikonu telefónu/slúchadla v toolbar
   - Ikona by mala zožiaknuť (zelená)

2. **Nastavte breakpoint**
   - Otvorte `src/Controller/HealthController.php`
   - Kliknite na ľavý okraj (gutter) na riadku 24
   - Červená bodka = breakpoint

### Možnosť 1: Browser Extension (odporúčané)

**Inštalujte Xdebug Helper:**
- **Chrome/Edge**: [Xdebug Helper](https://chrome.google.com/webstore/detail/xdebug-helper/eadndfjplgieldjbigjakmdgkmoaaaoc)
- **Firefox**: [Xdebug Helper](https://addons.mozilla.org/en-US/firefox/addon/xdebug-helper-for-firefox/)

**Použitie:**
1. Otvorte http://localhost:8000/healthz
2. Kliknite na Xdebug Helper extension
3. Vyberte **Debug** (ikona sa zafarbí)
4. Obnovte stránku (`Cmd+R`)
5. PHPStorm by sa mal zastaviť na breakpointe! 🎉

### Možnosť 2: URL Parameter

Pridajte `?XDEBUG_TRIGGER=1` k URL:
```
http://localhost:8000/healthz?XDEBUG_TRIGGER=1
```

### Možnosť 3: Auto-start (menej odporúčané - pomalšie)

Upravte `/opt/homebrew/etc/php/8.5/conf.d/ext-xdebug.ini`:
```ini
xdebug.start_with_request=yes  # namiesto 'trigger'
```

Reštartujte server. Teraz sa debugging spustí pri každej požiadavke (spomalí vývoj).

---

## 🔍 Overenie Setupu

### Test 1: Xdebug je načítaný

```bash
php -v
```

**Očakávaný výstup:**
```
PHP 8.5.0 (cli) ...
    with Xdebug v3.4.0, ...
```

### Test 2: Xdebug konfigurácia

```bash
php -i | grep xdebug.mode
```

**Očakávaný výstup:**
```
xdebug.mode => debug,coverage,develop => debug,coverage,develop
```

### Test 3: Xdebug port

```bash
php -i | grep xdebug.client_port
```

**Očakávaný výstup:**
```
xdebug.client_port => 9003 => 9003
```

### Test 4: Plný debugging test

1. Zapnite listening v PHPStorm (zelená ikona telefónu)
2. Nastavte breakpoint v `src/Controller/HealthController.php:24`
3. Nainštalujte Xdebug Helper extension
4. Otvorte http://localhost:8000/healthz
5. Aktivujte Debug v extension (ikona zažltne/zazeleňá)
6. Obnovte stránku

**Čo by sa malo stať:**
- PHPStorm prejde do popredia
- Vykonávanie sa zastaví na riadku 24
- Debug panel sa otvorí dole
- Vidíte premenné, call stack, atď.

---

## 🛠️ Troubleshooting

### Problém: php -v neukazuje Xdebug

**Riešenie 1:** Skontrolujte conf.d súbor
```bash
cat /opt/homebrew/etc/php/8.5/conf.d/ext-xdebug.ini
```

**Riešenie 2:** Skontrolujte cestu k xdebug.so
```bash
ls -la /opt/homebrew/lib/php/pecl/20230831/xdebug.so
```

Ak súbor neexistuje, nainštalujte Xdebug cez PIE:
```bash
pie install xdebug
```

**Riešenie 3:** Reštartujte terminál a server
```bash
./stop-server.sh
# Zatvorte a otvorte nový terminál
./start-server.sh
php -v
```

### Problém: Debugger sa nepripája

**Riešenie 1:** Skontrolujte Xdebug log
```bash
tail -f /tmp/xdebug.log
```

Spustite požiadavku a sledujte log. Ak je prázdny, Xdebug sa nespúšťa.

**Riešenie 2:** Skontrolujte PHPStorm listening
- Ikona telefónu v toolbar musí byť zelená
- Ak je šedá, kliknite na ňu

**Riešenie 3:** Skontrolujte port
```bash
php -i | grep xdebug.client_port
# Musí byť 9003
```

V PHPStorm Settings → PHP → Debug musí byť tiež 9003.

**Riešenie 4:** Firewall
```bash
# Skontrolujte či port 9003 nie je blokovaný
# macOS: System Preferences → Security & Privacy → Firewall
```

### Problém: Breakpoint má šedú bodku (nie červenú)

**Riešenie:**
- PHPStorm nevidí váš PHP interpreter správne
- Settings → PHP → CLI Interpreter
- Refresh interpretera
- Overte že Xdebug je zobrazený

### Problém: "Cannot find local file"

**Toto by sa NEMALO stať pri lokálnom setup!**

Ak sa stane:
1. Settings → PHP → Servers
2. Server `localhost` **NESMIE** mať označené "Use path mappings"
3. Zmažte server a vytvorte nový

### Problém: Debugging je pomalé

**Riešenie 1:** Použite trigger mode (už nastavené)
```ini
xdebug.start_with_request=trigger  # nie 'yes'
```

**Riešenie 2:** Vypnite coverage ak ho nepotrebujete
```ini
xdebug.mode=debug,develop  # odstránili sme 'coverage'
```

**Riešenie 3:** Znížte log level
```ini
xdebug.log_level=3  # namiesto 7
```

---

## 📊 Porovnanie: Lokálny Xdebug vs Docker Xdebug

| Aspekt | Lokálny (tento návod) | Docker |
|--------|----------------------|--------|
| **Path mappings** | ❌ Nie sú potrebné | ✅ Potrebné |
| **Setup zložitosť** | ⭐⭐ Jednoduchšie | ⭐⭐⭐⭐ Komplexnejšie |
| **Rýchlosť** | ⚡ Rýchlejšie | 🐢 Pomalšie |
| **Debugging** | ✅ Priame | ⚠️ Cez network |
| **Troubleshooting** | ✅ Jednoduchšie | ⚠️ Zložitejšie |

**Odporúčanie:** Pre lokálny vývoj je tento setup jednoduchší a rýchlejší!

---

## 🎮 Klávesové skratky v PHPStorm

Počas debuggovania:

| Akcia | macOS | Windows/Linux |
|-------|-------|---------------|
| Resume (pokračovať) | `Cmd+Alt+R` | `F9` |
| Step Over | `F8` | `F8` |
| Step Into | `F7` | `F7` |
| Step Out | `Shift+F8` | `Shift+F8` |
| Evaluate Expression | `Alt+F8` | `Alt+F8` |
| Toggle Breakpoint | `Cmd+F8` | `Ctrl+F8` |

---

## 📝 Quick Reference

**Spustenie servera s Xdebug:**
```bash
./start-server.sh
```

**Overenie Xdebug:**
```bash
php -v | grep Xdebug
```

**Xdebug log:**
```bash
tail -f /tmp/xdebug.log
```

**Reštart všetkého:**
```bash
./stop-server.sh
./start-server.sh
```

**Test URL s Xdebug:**
```
http://localhost:8000/healthz?XDEBUG_TRIGGER=1
```

---

**Potrebujete pomoc?**
- [PHPStorm Xdebug Docs](https://www.jetbrains.com/help/phpstorm/configuring-xdebug.html)
- [Xdebug 3 Documentation](https://xdebug.org/docs/)
- Xdebug log: `/tmp/xdebug.log`
