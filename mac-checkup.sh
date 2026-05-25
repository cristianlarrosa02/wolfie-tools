#!/bin/bash
# Carolina Mac Health Check — Bear / Wolfie Gang
# Lee-only. No instala nada, no toca nada. Solo reporta.

OUT="$HOME/Desktop/mac-checkup-$(date +%Y%m%d-%H%M).txt"

{
echo "════════════════════════════════════════════════════════════════"
echo "  MAC CHECKUP — $(date)"
echo "  Usuario: $USER"
echo "  Hostname: $(hostname)"
echo "  macOS: $(sw_vers -productVersion)"
echo "════════════════════════════════════════════════════════════════"

echo ""
echo "▓▓▓ 1. DNS ACTUAL (¿quién resuelve tu internet?) ▓▓▓"
scutil --dns | grep "nameserver\[" | sort -u
echo ""
echo "▓▓▓ 2. PROXY (¿hay algo interceptando tráfico?) ▓▓▓"
for iface in "Wi-Fi" "Ethernet"; do
  echo "--- $iface ---"
  networksetup -getwebproxy "$iface" 2>/dev/null
  networksetup -getsecurewebproxy "$iface" 2>/dev/null
  networksetup -getsocksfirewallproxy "$iface" 2>/dev/null
  networksetup -getautoproxyurl "$iface" 2>/dev/null
done

echo ""
echo "▓▓▓ 3. ARCHIVO /etc/hosts (¿alguien redirigió dominios?) ▓▓▓"
grep -v "^#" /etc/hosts | grep -v "^$"

echo ""
echo "▓▓▓ 4. PROFILES (perfiles de configuración instalados) ▓▓▓"
profiles list 2>/dev/null || echo "(sin perfiles o sin permisos)"

echo ""
echo "▓▓▓ 5. LAUNCH AGENTS DE USUARIO (lo que arranca con tu sesión) ▓▓▓"
ls -la ~/Library/LaunchAgents/ 2>/dev/null
echo ""
echo "▓▓▓ 6. LAUNCH AGENTS GLOBALES ▓▓▓"
ls -la /Library/LaunchAgents/ 2>/dev/null
echo ""
echo "▓▓▓ 7. LAUNCH DAEMONS GLOBALES (¡los más peligrosos!) ▓▓▓"
ls -la /Library/LaunchDaemons/ 2>/dev/null

echo ""
echo "▓▓▓ 8. APPS INSTALADAS RECIENTEMENTE (últimas 30 días) ▓▓▓"
find /Applications -maxdepth 2 -name "*.app" -mtime -30 2>/dev/null | head -30

echo ""
echo "▓▓▓ 9. EXTENSIONES DE SAFARI ▓▓▓"
ls -la ~/Library/Safari/Extensions/ 2>/dev/null
ls -la ~/Library/Containers/com.apple.Safari/Data/Library/Safari/Extensions/ 2>/dev/null

echo ""
echo "▓▓▓ 10. EXTENSIONES DE CHROME ▓▓▓"
if [ -d "$HOME/Library/Application Support/Google/Chrome/Default/Extensions" ]; then
  ls "$HOME/Library/Application Support/Google/Chrome/Default/Extensions" 2>/dev/null
fi

echo ""
echo "▓▓▓ 11. ¿ESTÁ OPERA INSTALADO? ▓▓▓"
ls -la "/Applications/Opera.app" 2>/dev/null || echo "Opera no está en /Applications"
ls -la "/Applications/Opera GX.app" 2>/dev/null || echo "Opera GX no está"

echo ""
echo "▓▓▓ 12. PROCESOS SOSPECHOSOS (top CPU / RAM) ▓▓▓"
ps aux | sort -rk 3,3 | head -10

echo ""
echo "▓▓▓ 13. CONEXIONES DE RED ACTIVAS (LISTEN + ESTABLISHED) ▓▓▓"
lsof -i -P 2>/dev/null | grep -E "LISTEN|ESTABLISHED" | head -30

echo ""
echo "▓▓▓ 14. CARPETAS COMUNES DE ADWARE MAC ▓▓▓"
for path in \
  "/Library/Application Support/MPlayerX" \
  "/Library/Application Support/SoftwareUpdater" \
  "/Library/Application Support/NicePlayer" \
  "/Library/Application Support/Helper" \
  "/Library/Application Support/com.common.*" \
  "/Library/PrivilegedHelperTools/com.adobe.fpsaud" \
  "/usr/local/bin/com.searchpage.*" \
  "/Library/LaunchAgents/com.searchpage.*" \
  "/Library/LaunchAgents/com.spigot.*" \
  "/Library/LaunchAgents/com.macsoftware.*" \
  "$HOME/Library/Application Support/com.operator.*" \
  "$HOME/Library/Application Support/AdvancedMacCleaner" \
  "$HOME/Library/Application Support/Mac Adware Cleaner" \
  "$HOME/Library/Application Support/MyShopcoupon"
do
  if ls -d $path 2>/dev/null; then
    echo "  ⚠️  ENCONTRADO: $path"
  fi
done
echo "(si no apareció nada arriba, todo limpio en esta sección)"

echo ""
echo "▓▓▓ 15. TEST DE VELOCIDAD A SERVIDORES CONOCIDOS ▓▓▓"
echo "--- Cloudflare (1.1.1.1) ---"
ping -c 3 -W 2000 1.1.1.1 2>/dev/null | tail -3
echo "--- Google DNS (8.8.8.8) ---"
ping -c 3 -W 2000 8.8.8.8 2>/dev/null | tail -3

echo ""
echo "════════════════════════════════════════════════════════════════"
echo "  FIN — Archivo: $OUT"
echo "════════════════════════════════════════════════════════════════"

} 2>&1 | tee "$OUT"

echo ""
echo "✅ Listo. Mandale este archivo a Cristian:"
echo "   $OUT"
echo ""
open -R "$OUT" 2>/dev/null
