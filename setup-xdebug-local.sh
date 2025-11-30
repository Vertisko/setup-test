#!/bin/bash

# Setup Xdebug for Local PHP Development
# Run this script to configure Xdebug for local (non-Docker) development

set -e

echo "🔧 Setting up Xdebug for local PHP development..."
echo ""

# Check if Xdebug extension exists
XDEBUG_SO="/opt/homebrew/lib/php/pecl/20230831/xdebug.so"
if [ ! -f "$XDEBUG_SO" ]; then
    echo "❌ Xdebug not found at: $XDEBUG_SO"
    echo "Please install Xdebug first using PIE or PECL"
    exit 1
fi

echo "✅ Found Xdebug extension at: $XDEBUG_SO"

# Configuration directory
CONF_DIR="/opt/homebrew/etc/php/8.5/conf.d"
XDEBUG_INI="$CONF_DIR/ext-xdebug.ini"

echo "📝 Creating Xdebug configuration..."

# Create Xdebug configuration
sudo tee "$XDEBUG_INI" > /dev/null << EOF
[xdebug]
zend_extension="$XDEBUG_SO"

; Xdebug mode (debug = debugging, coverage = code coverage, develop = development helpers)
xdebug.mode=debug,coverage,develop

; Start debugging only when triggered (not on every request - better performance)
; Use browser extension or ?XDEBUG_TRIGGER=1 in URL
xdebug.start_with_request=trigger

; Client (IDE) connection settings
xdebug.client_host=127.0.0.1
xdebug.client_port=9003
xdebug.idekey=PHPSTORM

; Logging (helpful for troubleshooting)
xdebug.log=/tmp/xdebug.log
xdebug.log_level=7

; Discovery settings
xdebug.discover_client_host=false

; Additional development features
xdebug.var_display_max_depth=10
xdebug.var_display_max_children=256
xdebug.var_display_max_data=1024
EOF

echo "✅ Xdebug configuration created at: $XDEBUG_INI"
echo ""

# Verify Xdebug is loaded
echo "🔍 Verifying Xdebug installation..."
if php -v | grep -q "Xdebug"; then
    echo "✅ Xdebug is loaded successfully!"
    php -v | grep Xdebug
else
    echo "⚠️  Xdebug is installed but not loaded yet"
    echo "You may need to restart your PHP server"
fi

echo ""
echo "📋 Xdebug Configuration Summary:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Mode:           debug, coverage, develop"
echo "Client Host:    127.0.0.1"
echo "Client Port:    9003"
echo "IDE Key:        PHPSTORM"
echo "Start Trigger:  manual (use browser extension)"
echo "Log File:       /tmp/xdebug.log"
echo ""

echo "🎯 Next Steps:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "1. Restart your PHP server:"
echo "   ./stop-server.sh && ./start-server.sh"
echo ""
echo "2. Configure PHPStorm:"
echo "   - Settings → PHP → Debug → Port: 9003"
echo "   - Settings → PHP → Servers → Name: localhost, Port: 8000"
echo "   - Enable 'Start Listening for PHP Debug Connections'"
echo ""
echo "3. Install Xdebug browser extension:"
echo "   Chrome: https://chrome.google.com/webstore/detail/xdebug-helper/eadndfjplgieldjbigjakmdgkmoaaaoc"
echo ""
echo "4. Set breakpoint and click 'Debug' in browser extension"
echo ""
echo "📖 Full guide: LOCAL_XDEBUG_SETUP.md"
echo ""
