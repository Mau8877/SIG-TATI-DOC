# recursos/tablas/

Tablas compartidas por varios capítulos o anexos. Se incluyen con
`\input{recursos/tablas/nombre}`.

Las tablas de un único capítulo van en `capitulos/<capitulo>/tablas/`.

## Tablas modelo de Scrum

Definidas en `config/plantillas-scrum.tex`. Para usar una, copia el bloque de su
archivo modelo en el capítulo y completa los campos.

| Tabla                    | Comando              | Archivo modelo                |
|--------------------------|----------------------|-------------------------------|
| Historia de usuario      | `\historiausuario{}` | `modelo-historia-usuario.tex` |
| Retrospectiva de Sprint  | `\retrospectiva{}`   | `modelo-retrospectiva.tex`    |
| Sprint Backlog           | `\sprintbacklog{}`   | `modelo-sprint-backlog.tex`   |
| Revisión de Sprint       | `\revision{}`         | `modelo-revision.tex`         |

Cada tabla se numera sola y aparece en el índice de tablas. No debe superar una
página: un Sprint Backlog muy largo conviene partirlo en dos.
