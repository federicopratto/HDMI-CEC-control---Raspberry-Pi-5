#!/bin/sh

# ALERTA: Para que este script funciona debemos tener activado el 
# servicio de HDMI-CEC (Anynet+ en TVs Samsung) para que nuestra
# TV nos permita enviarle comandos via HDMI.

# Detectamos a que salida HDMI del RB esta conectada la TV
detect_active_cec() {
for DEV in /dev/cec0 /dev/cec1; do
    PHYS_ADDR=$(cec-ctl -d "$DEV" --playback --logical-address 2>/dev/null \
      | grep "Physical Address" | awk -F: '{print $2}' | xargs)

    if [ "$PHYS_ADDR" != "f.f.f.f" ] && [ -n "$PHYS_ADDR" ]; then
      echo "$DEV"
      return 0
    fi
  done
  return 1
}

CEC_DEV=$(detect_active_cec)

if [ -z "$CEC_DEV" ]; then
  echo "No se detectó ningún HDMI-CEC activo"
  exit 1
fi

echo "Puerto HDMI-CEC activo detectado: $CEC_DEV"

# Apagamos la TV
echo "Enviando STANDBY a la TV..."
cec-ctl -d "$CEC_DEV" --standby --to 0 >/dev/null

sleep 5

# Encendemos la TV
echo "⏻ Enviando ENCENDIDO a la TV..."
cec-ctl -d "$CEC_DEV" --playback --to 0 --image-view-on >/dev/null
