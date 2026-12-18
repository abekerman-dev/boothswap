# boothswap

[🇺🇸 English](README.md) | 🇦🇷 Español

> TV en vivo o video en streaming, con el relato de la radio en sincronía.

Te quedás con la imagen y cambiás la cabina: reproducí una radio de internet desde la terminal y alineala con una imagen de TV o streaming en vivo. Es una herramienta en zsh puro sobre [mpv](https://mpv.io), sin captura de audio ni hardware extra.

## Para qué sirve

La radio por internet suele llegar **adelantada** respecto de la imagen de la TV o del streaming, y la jugada se canta antes de verla. boothswap retrasa la radio hasta que coinciden y te deja ajustarla mientras mirás. Sirve con cualquier fuente de imagen: solo necesita la URL de un stream de radio.

## Cómo funciona

mpv sigue bajando un stream en vivo mientras está en pausa, así que pausar N segundos equivale a retrasar la reproducción N segundos. `radiosync` arranca en pausa durante un delay inicial que elegís y después reproduce; desde ahí, las teclas de salto suman o quitan retraso dentro del buffer.

## Requisitos

- zsh
- [mpv](https://mpv.io) (una versión razonablemente reciente)
- Una terminal UTF-8 con emojis (la ayuda en pantalla usa algunos)

## Instalación

zsh a secas:

```zsh
git clone https://github.com/abekerman-dev/boothswap ~/.boothswap
echo 'source ~/.boothswap/boothswap.plugin.zsh' >> ~/.zshrc   # después de compinit, para el autocompletado
```

oh-my-zsh:

```zsh
git clone https://github.com/abekerman-dev/boothswap $ZSH_CUSTOM/plugins/boothswap
# y agregá `boothswap` a plugins=(...) en ~/.zshrc
```

Después creá tu archivo de estaciones:

```zsh
mkdir -p ~/.config/boothswap
cp ~/.boothswap/stations.example.csv ~/.config/boothswap/stations.csv
```

## Archivo de estaciones

Un CSV con fila de encabezado. Columnas obligatorias: `short_name` (lo que tipeás), `name` (o `new_name`; la etiqueta, que también ordena) y `url`. Las columnas extra y las líneas con `#` se ignoran; sin comas dentro de los campos.

```csv
short_name,name,url
paradise,Radio Paradise,https://stream.radioparadise.com/aac-320
```

Para fútbol argentino hay además un `stations.example.es_AR.csv` (La Red, Mitre, Cadena 3).

## Uso

```
radio                       # lista las estaciones
radio paradise              # en vivo, sin delay
radiosync paradise          # pregunta el delay inicial: 1, 2 o 3 (5 / 10 / 15 s)
radiosync paradise 25       # arranca directo con 25 s de delay
radiodelay 'URL' [seg]      # cualquier URL de stream
```

`radio` y `radiosync` imprimen la ayuda de teclas, después una línea que indica el modo y por último la estación.

### Teclas (terminal enfocada)

| Tecla | Función |
|---|---|
| `Espacio` | pausa (pausar suma retraso) |
| `Ctrl + ⏪ / ⏩` (`Ctrl+←/→`) | atrasa / adelanta 0,5 s |
| `Shift + ⏪ / ⏩` (`Shift+←/→`) | atrasa / adelanta 1 s |
| `⏪ / ⏩` (`←/→`) | atrasa / adelanta 5 s |
| `⏫ / ⏬` (`↑/↓`) | sube / baja el volumen |
| `m` | silenciar / reactivar |
| `q` | salir |

### Sincronizar

1. Silenciá la TV, corré `radiosync <estación>` y elegí un delay inicial.
2. Ajuste grueso: cuando el relator cante algo bien visible (un córner, un lateral), `Espacio`; cuando la imagen lo muestre, `Espacio` de nuevo.
3. Ajuste fino: `Shift` y `Ctrl` con las flechas.

Ante la duda, dejá la radio un poco **atrasada**: un relato que llega una fracción tarde molesta mucho menos que uno que canta la jugada antes de verla.

## Configuración

| Variable | Valor por defecto | Qué hace |
|---|---|---|
| `BOOTHSWAP_STATIONS` | `~/.config/boothswap/stations.csv` | archivo de estaciones |
| `BOOTHSWAP_LANG` | según `LC_ALL` / `LC_MESSAGES` / `LANG` | idioma de la interfaz (`en`, `es`; si no hay, `en`) |
| `BOOTHSWAP_PIVOTS` | `5 10 15` | los tres delays iniciales que ofrece `radiosync`, en segundos |

## Idiomas

La interfaz sigue el idioma del sistema. Los mensajes viven en `lang/<código>.zsh`; para sumar un idioma, copiá `lang/en.zsh`, traducí los valores y mantené las claves. Las claves que falten caen a inglés. Se aceptan contribuciones.

## Límites

- Si la radio va **atrasada** respecto de la imagen, mpv no lo puede arreglar: habría que retrasar la imagen.
- Si el stream se corta y mpv se reconecta, se pierde el delay: repetí el ajuste grueso.
- El valor `Cache: Ns` de la línea de estado de mpv es lo que mpv tiene guardado por delante de lo que suena; en algunos streams en vivo también refleja el buffer que mandan al conectar, así que leelo como delay acumulado solo después de haber fijado uno.
- Algunas terminales dibujan en una columna los emojis con selector de variación; la tabla de teclas usa emojis que siempre ocupan dos columnas para mantenerse alineada.

## Proyectos relacionados

Otras herramientas atacan lo mismo de otra forma (según sus descripciones): [`daansystems/radiodelay`](https://github.com/daansystems/radiodelay) retrasa una entrada de audio y [`LivingRooomLabs/radio-tv-sync`](https://github.com/LivingRooomLabs/radio-tv-sync) sincroniza un relato de radio con un canal IPTV o el navegador. boothswap es la opción chica, solo terminal, para streams de radio por internet.

## Licencia

[MIT](LICENSE) — © 2026 Andrés Bekerman. Conservá el aviso de copyright y el texto de la licencia en cualquier copia o parte sustancial.
