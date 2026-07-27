# 🗂️ estándar de nomenclatura para archivos (`renamex`)

> **Idioma / Language:** Español

Marco de control interno para la estandarización de nomenclatura de archivos en entornos corporativos y administrativos, complementado con una herramienta de terminal (CLI) desarrollada en **Bash y Python** para la normalización masiva de nombres y control de versiones.

---

## 🎯 Contexto operativo & caso de uso

En la gestión documental administrativa, la presencia de espacios, caracteres especiales (acentos, tildes) y nombres inconsistentes dificulta la búsqueda de expedientes y genera fallos en scripts o sistemas de procesamiento automático.

Este proyecto establece un **estándar de nombrado ISO-friendly** y proporciona un motor automatizado para transformar carpetas desordenadas en repositorios limpios, trazables y compatibles entre diferentes sistemas operativos (Linux, Windows, macOS).

---

## 📋 Esquema de nombramiento (convención)

Esta es la convención de referencia que se recomienda seguir. **`renamex` no decide la categoría ni el orden de las palabras por ti** — normaliza formato (espacios, mayúsculas, acentos, separadores) y puede anexar fecha/versión al final. El prefijo de categoría (`parcial-1_`, `eaa_`, etc.) lo define quien nombra el archivo; la herramienta lo respeta y lo limpia, no lo genera.

* **`_` para categorías** → Actúa como separador jerárquico.
  *Ejemplo:* `parcial-1_tarea` se interpreta como *"Categoría parcial-1"* + *"Documento tarea"*.
* **`-` para espacios** → Sustituye los espacios comunes dentro de cada segmento, evitando errores en terminal y scripts sin perder legibilidad.
  *Ejemplo:* `clase-inversion.xlsx`.
* **Minúsculas** → Todos los nombres se escriben en minúsculas para mantener consistencia UTF-8.
* **Acentos / Diacríticos** → Se eliminan automáticamente para maximizar la portabilidad entre servidores y plataformas (á→a, ñ→n, ü→u).
* **Consistencia** → Aplica a cualquier formato (`.pdf`, `.xlsx`, `.docx`, etc.).

---

## ⚙️ Instalación

Requisitos:
- Bash 4+
- Python 3 (usado para minúsculas y de-acentuado seguros en UTF-8)
- Coreutils GNU (el flag `-D`/`--date` usa `stat -c %y`, disponible por defecto en Linux; en macOS/BSD requiere `coreutils` vía Homebrew — `brew install coreutils` — y ajustar el comando a `gstat`)

Cargar la función en tu shell:

```bash
# Clona el repositorio
git clone https://github.com/tu-usuario/renamex.git
cd renamex

# Opción 1: cargarla en la sesión actual
source renamex.sh

# Opción 2: cargarla siempre (agrega esta línea a tu ~/.bashrc o ~/.zshrc)
echo 'source /ruta/completa/a/renamex.sh' >> ~/.bashrc
```

---

## 🚀 Uso

`renamex` se ejecuta **dentro del directorio** que quieres normalizar y opera de forma **no recursiva** (solo el nivel actual, no subcarpetas).

```bash
cd mi-carpeta-de-documentos

# Vista previa antes de aplicar cualquier cambio (recomendado siempre)
renamex -n -l -H

# Aplicar minúsculas + guiones + separadores limpios
renamex -l -H -s

# Quitar acentos y limpiar separadores
renamex -d -s

# Minúsculas + guiones + fecha de modificación + versión
renamex -D -V v1 -l -H
```

### Aliases disponibles

| Alias | Equivale a | Uso |
|---|---|---|
| `tolower` | `renamex -l` | Solo minúsculas |
| `hyphenate` | `renamex -H -s` | Espacios → guiones, separadores limpios |
| `renombrafull` | `renamex -l -H -s` | Normalización completa (recomendado) |
| `sinacentos` | `renamex -d -s` | Quitar acentos |
| `sello` | `renamex -D` | Añadir fecha de modificación |
| `versiona` | `renamex -V v1` | Añadir sufijo de versión |

---

## 🔧 Opciones

| Flag | Descripción |
|---|---|
| `-l`, `--lower` | Convierte a minúsculas (UTF-8 seguro) |
| `-H`, `--hyphenate` | Espacios → guiones (colapsa y recorta) |
| `-d`, `--deaccent` | Elimina acentos/diacríticos (á→a, ñ→n, ü→u) |
| `-s`, `--fix-seps` | Normaliza separadores (`---` → `-`, `_-` → `-`, etc.) |
| `-D`, `--date` | Añade fecha de modificación `_YYYY-MM-DD` antes de la extensión |
| `-V`, `--version vN` | Añade `_vN` antes de la extensión (ej. `_v1`) |
| `-n`, `--dry-run` | Vista previa: muestra los cambios sin aplicarlos |
| `-h`, `--help` | Muestra la ayuda en terminal |

Si no se especifica ninguna opción, `renamex` aplica por defecto: `-l -H -s` (minúsculas + guiones + separadores limpios).

---

## 🔎 Ejemplo de aplicación

```text
ANTES (desorden documental):
├── Tarea Contabilidad Parcial 1.pdf
├── EAA_Propuesta Técnica V1.pdf
└── Clase Inversión.xlsx

Comando ejecutado: renamex -d -l -H -s

DESPUÉS:
├── tarea-contabilidad-parcial-1.pdf
├── eaa_propuesta-tecnica-v1.pdf
└── clase-inversion.xlsx
```

> Nota: el prefijo de categoría (por ejemplo `eaa_`) se conserva porque ya estaba en el nombre original — la herramienta no lo agrega ni reordena palabras. Si necesitas que la fecha o la versión queden como sufijo estandarizado, usa `-D` y/o `-V`:
>
> ```text
> renamex -d -l -H -s -D -V v1
> eaa_propuesta-tecnica-v1_2024-10-01_v1.pdf
> ```

---

## ⚠️ Advertencias y limitaciones

- **No ejecutar sin `--dry-run` primero.** Usa siempre `renamex -n [opciones]` para previsualizar antes de aplicar cambios reales. La herramienta no tiene deshacer.
- **Repositorios Git:** por diseño, el script recorre también archivos ocultos del directorio actual. Si ejecutas `renamex` dentro de la raíz de un repositorio Git **sin excluir `.git`, `.github`, `.gitignore`, etc.**, puede renombrar esas carpetas/archivos y romper el repositorio. Antes de usarlo en un repo, asegúrate de excluir explícitamente estos elementos o ejecuta la herramienta solo dentro de una subcarpeta de documentos, nunca en la raíz del repo.
- **Afecta también a carpetas, no solo archivos.** El script no distingue entre archivos y directorios al iterar sobre `*` y `.*`. Revisa la vista previa (`-n`) para confirmar que no se están renombrando carpetas que no querías tocar.
- **No es recursivo.** Solo procesa el directorio actual; si necesitas normalizar subcarpetas, deberás ejecutarlo en cada una.
- **Portabilidad de `-D`/`--date`:** usa `stat -c %y`, sintaxis de GNU/Linux. En macOS (BSD `stat`) el comando falla silenciosamente y la fecha usada será la del sistema (hoy), no la fecha real de modificación del archivo.
- **Colisiones de nombres:** si al normalizar dos archivos distintos terminan con el mismo nombre, `renamex` no sobrescribe — añade automáticamente un sufijo `_dup1`, `_dup2`, etc.
