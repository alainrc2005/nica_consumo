# Generación de `assets/data/ley_842.json`

Fuente oficial: **Texto Consolidado, Ley N.º 842, Ley de Protección de los Derechos
de las Personas Consumidoras y Usuarias**, aprobado el 25 de noviembre de 2021 y
publicado en *La Gaceta, Diario Oficial* N.º 137 del 26 de julio de 2022 (Digesto
Jurídico Nicaragüense de la Materia de Empresa, Industria y Comercio).

- PDF utilizado: <https://faolex.fao.org/docs/pdf/nic138640.pdf> (copia del texto
  consolidado del Digesto Jurídico Nicaragüense).
- Extracción: `pdftohtml -xml -hidden -nodrm -i nic138640.pdf ley842.xml` y luego
  `python3 parse_ley.py ley842.xml ../../assets/data/ley_842.json`.
- El script conserva el texto íntegro de los 138 artículos (4 títulos, 17 capítulos)
  y normaliza `contenido_norm` (minúsculas y sin tildes) para la búsqueda FTS4.
- Se verificó que la multiset de palabras del JSON coincide exactamente con el texto
  extraído por `pdftotext` (25 513 palabras).
