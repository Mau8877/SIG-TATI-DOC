# Configuracion de latexmk: la usan .\dev y VS Code
$pdf_mode = 4;                      # LuaLaTeX
$out_dir  = 'build';
# --enable-installer (MiKTeX): instala los paquetes que falten sin abrir ventanas
$lualatex = 'lualatex --enable-installer -synctex=1 -interaction=nonstopmode -halt-on-error -file-line-error %O %S';
$bibtex_use = 2;                    # ejecuta biber y limpia el .bbl
@default_files = ('main.tex');
$clean_ext = 'run.xml synctex.gz';
