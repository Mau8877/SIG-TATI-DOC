# SIG Bibliotecas UAGRM — Documentación

Documento en LaTeX con formato **APA 7**, organizado por capítulos.
Se compila con **LuaLaTeX**, `latexmk` y `biber`. La fuente actual es **Times New Roman 12 pt**.

## Inicio rápido

Desde la raíz del proyecto:

```powershell
.\dev
```

Este comando compila, abre el PDF y queda vigilando. Cada vez que **guardas** un
archivo, el PDF se actualiza solo. Para salir, pulsa `Ctrl+C`.

El PDF se abre con SumatraPDF si está instalado. Si no, se abre en una pestaña de
VS Code mediante la extensión LaTeX Workshop. Para ver código y PDF lado a lado,
arrastra la pestaña del PDF hacia la derecha.

La primera compilación en un equipo puede tardar varios minutos, porque MiKTeX
descarga los paquetes que falten y LuaLaTeX indexa las fuentes.

## Comandos

| Comando                          | Qué hace                                     |
|----------------------------------|----------------------------------------------|
| `.\dev`                          | Vista en tiempo real                         |
| `.\dev build`                    | Compila una vez y genera `build\main.pdf`    |
| `.\dev nuevo "Título del capítulo"` | Crea un capítulo y lo agrega al documento |
| `.\dev clean`                    | Borra `build\`. Úsalo si algo queda trabado  |

## Estructura

```text
├── main.tex              Ensambla el documento
├── dev.cmd               Comando único (llama a scripts\latex.ps1)
├── config/
│   ├── fuente.tex        Fuente y tamaño
│   ├── metadatos.tex     Título, integrantes, materia, docente
│   ├── paquetes.tex      Paquetes de LaTeX
│   ├── formato-apa7.tex  Reglas de formato APA 7
│   └── comandos.tex      Comandos propios
├── preliminares/         Carátula e índices
├── capitulos/            Una carpeta por capítulo
│   ├── indice.tex        Orden de los capítulos
│   └── 01-definicion-problema/
│       ├── capitulo.tex  Entrada del capítulo
│       ├── secciones/    Un archivo por sección
│       ├── imagenes/     Imágenes de este capítulo (opcional)
│       └── tablas/       Tablas de este capítulo (opcional)
├── anexos/               Apéndices (van después de las referencias)
├── bibliografia/
│   └── referencias.bib   Datos de las fuentes que se citan
├── referencias/          PDF y notas de consulta (no se compilan)
├── recursos/             Imágenes y tablas compartidas
└── build/                Salida generada (ignorada por Git)
```

## Cómo trabajar

### Portada
Edita `config/metadatos.tex`.

### Capítulos
```powershell
.\dev nuevo "Resultados y discusión"
```
Para reordenarlos, mueve las líneas de `capitulos/indice.tex`.

Dentro de un capítulo, `\RutaCapitulo` apunta a su propia carpeta:

```latex
\input{\RutaCapitulo/secciones/mi-seccion}
\input{\RutaCapitulo/tablas/mi-tabla}
\includegraphics[width=\linewidth]{\RutaCapitulo/imagenes/diagrama.png}
```

### Encabezados
| Nivel APA | Comando           |
|-----------|-------------------|
| 1         | `\chapter`        |
| 2         | `\section`        |
| 3         | `\subsection`     |
| 4         | `\subsubsection`  |
| 5         | `\paragraph`      |

### Citas
Agrega la fuente en `bibliografia/referencias.bib` y cítala por su clave. Google
Scholar, Zotero y muchas revistas exportan en formato BibTeX; revisa los datos
antes de usarlos. La lista de referencias solo incluye lo que citas.

| Código                        | Resultado aproximado       |
|-------------------------------|----------------------------|
| `\textcite{knuth1984}`        | Knuth (1984)               |
| `\parencite{knuth1984}`       | (Knuth, 1984)              |
| `\parencite[p.~97]{knuth1984}`| (Knuth, 1984, p. 97)       |

Las citas textuales de 40 palabras o más van en el entorno `quote`.

### Tablas y figuras
Respeta este orden:
`\caption`, `\label`, contenido y `\notaapa{...}`. Para referenciarlas usa
`\cref{tab:ejemplo}` o `\cref{fig:ejemplo}`; la numeración es automática.
Una tabla ancha puede ir en una página horizontal con el entorno `landscape`.

### Cambiar la fuente
En `config/fuente.tex`, deja activo un solo bloque: Georgia, Times New Roman,
Calibri, Arial o Computer Modern. Después ejecuta `.\dev clean` y `.\dev build`.

### Compilar más rápido
En `main.tex`, descomenta `\includeonly{...}` para compilar solo el capítulo en el
que trabajas. Vuelve a comentarlo antes de generar la versión final.

## Requisitos (instalación en otro equipo)

El proyecto está preparado para Windows con:

1. MiKTeX
   ```powershell
   winget install MiKTeX.MiKTeX
   ```
2. Strawberry Perl, que `latexmk` necesita
   ```powershell
   winget install StrawberryPerl.StrawberryPerl
   ```
3. VS Code con LaTeX Workshop
   ```powershell
   code --install-extension james-yu.latex-workshop
   ```
4. Opcional: SumatraPDF, un visor ligero que recarga solo
   ```powershell
   winget install SumatraPDF.SumatraPDF
   ```

Georgia y Consolas vienen incluidas en Windows.

### Actualizar LaTeX
```powershell
miktex packages update-package-database
```
```powershell
miktex packages update
```

## Problemas frecuentes

- **La compilación falla:** busca en `build\main.log` la primera línea que mencione
  un error. Tiene el formato `archivo.tex:línea: mensaje`. Después ejecuta
  `.\dev clean`.
- **`cannot retrieve attributes for the directory '...algo.exe\'`:** el PATH de
  Windows contiene un archivo `.exe` en lugar de su carpeta. `.\dev` lo ignora,
  pero conviene corregir el PATH. Abre una terminal nueva después del cambio.
- **No se puede escribir `main.pdf`:** otro visor, como Adobe Acrobat, lo tiene
  bloqueado. Ciérralo.
- **Una cita aparece en negrita como la clave:** la clave no coincide con ninguna
  entrada de `referencias.bib`.

## Compilar desde VS Code

La compilación automática de LaTeX Workshop está desactivada para que no compita
con `.\dev`. Si prefieres no usar la terminal, cambia
`latex-workshop.latex.autoBuild.run` a `onSave` en `.vscode/settings.json`.

> **Nota:** las reglas de portada, capítulos e índices pueden variar según la guía
> de cada institución. Si la tuya pide algo distinto de APA 7, su guía tiene prioridad.
