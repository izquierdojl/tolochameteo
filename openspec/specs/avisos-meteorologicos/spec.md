# avisos-meteorologicos Specification

## Purpose
Avisos oficiales de AEMET (CAP) filtrados por los favoritos, con nivel, zona, vigencia y
detalle, disponibles sin clave y sin enviar datos personales.

## Requirements

### Requirement: Fuente oficial de avisos sin clave

La app SHALL obtener los avisos oficiales del feed público CAP de AEMET y de los XML CAP
enlazados, sin exigir la clave de AEMET OpenData. El feed SHALL aportar nivel, zona y
vigencia; los XML CAP SHALL aportar polígonos, descripción, instrucción y probabilidad.

#### Scenario: Consulta con el feed disponible

- **WHEN** la app consulta los avisos y el feed público de AEMET responde
- **THEN** obtiene las entradas de aviso y los XML CAP necesarios para mostrar nivel,
  zona, vigencia y polígonos

#### Scenario: Consulta sin clave de AEMET

- **WHEN** el usuario no ha configurado una clave de AEMET
- **THEN** la sección de avisos carga igualmente y no muestra el estado de «sin clave»

#### Scenario: Feed o CAP no disponible

- **WHEN** el feed, un XML CAP o la red no responden
- **THEN** la app muestra un error de consulta con opción de reintentar y no un estado
  vacío que pueda interpretarse como ausencia de avisos

#### Scenario: CAP con campos ausentes

- **WHEN** un XML CAP omite probabilidad, instrucción, descripción o polígono
- **THEN** la app muestra el resto del aviso y no inventa los campos ausentes

### Requirement: Contenido mínimo del aviso

La app SHALL mostrar el nivel (amarillo, naranja o rojo), el fenómeno, la zona, el inicio
y el fin, la probabilidad, la descripción, la instrucción y el enlace oficial cuando
AEMET los publique. NO SHALL mostrar avisos verdes ni presentar un nivel distinto del
publicado.

#### Scenario: Aviso completo

- **WHEN** AEMET publica un aviso naranja por costeros con probabilidad, descripción e
  instrucción
- **THEN** la tarjeta y el detalle muestran el nivel naranja, el fenómeno, la zona, las
  horas, la probabilidad, la descripción y la instrucción

#### Scenario: Probabilidad ausente

- **WHEN** el aviso no incluye probabilidad
- **THEN** la app omite ese dato sin mostrar un valor inventado

#### Scenario: Aviso verde

- **WHEN** el feed incluye una zona en nivel verde o sin aviso
- **THEN** la app no la muestra como aviso

#### Scenario: Nivel rojo

- **WHEN** AEMET publica un aviso rojo que afecta a un favorito
- **THEN** la app lo muestra como el nivel de mayor prioridad y lo coloca antes que los
  naranjas y amarillos

### Requirement: Filtrado por favoritos y proximidad

La app SHALL considerar que un favorito está afectado cuando su coordenada está dentro de
algún polígono de la zona del aviso. SHALL considerar que está cerca cuando queda fuera
del polígono pero a una distancia menor o igual al radio configurado, 15 km por defecto.
Los municipios usan la coordenada de su centro y las estaciones su coordenada.

#### Scenario: Favorito dentro de la zona

- **WHEN** la coordenada de un favorito cae dentro del polígono del aviso
- **THEN** el aviso aparece como «Afecta a» ese favorito

#### Scenario: Favorito cerca de la zona

- **WHEN** la coordenada de un favorito queda fuera del polígono pero dentro del radio
- **THEN** el aviso aparece como «Cerca de» ese favorito con la distancia aproximada

#### Scenario: Favorito fuera del radio

- **WHEN** la coordenada de un favorito queda fuera del polígono y del radio
- **THEN** ese favorito no se asocia al aviso

#### Scenario: Radio cero

- **WHEN** el usuario configura un radio de 0 km
- **THEN** solo se muestran los avisos cuyo polígono contiene la coordenada del favorito

#### Scenario: Aviso costero cerca de un municipio

- **WHEN** un municipio costero queda fuera del polígono marítimo pero a pocos kilómetros
- **THEN** el aviso se muestra como «Cerca de» y no como «Afecta a»

#### Scenario: Sin favoritos

- **WHEN** no hay municipios ni estaciones favoritos
- **THEN** la app no asocia avisos y muestra el estado vacío con la acción de explorar

### Requirement: Agrupación, vigencia y deduplicación

La app SHALL agrupar los avisos por zona, fenómeno y periodo, descartar los caducados,
separar los activos de los próximos y ordenarlos por nivel y luego por inicio. Las
actualizaciones de AEMET NO SHALL duplicar un aviso ya mostrado.

#### Scenario: Aviso caducado

- **WHEN** la hora de fin de un aviso ya ha pasado
- **THEN** la app no lo muestra entre los avisos activos

#### Scenario: Aviso próximo

- **WHEN** un aviso empieza más tarde pero sigue vigente en las próximas 48 horas
- **THEN** la app lo muestra en «Próximas 48 h»

#### Scenario: Periodos consecutivos

- **WHEN** AEMET publica un periodo naranja seguido de un periodo amarillo para la misma
  zona y fenómeno
- **THEN** la app muestra ambos periodos sin fusionarlos en un nivel único

#### Scenario: Actualización del mismo aviso

- **WHEN** AEMET actualiza la descripción o la probabilidad de un aviso ya conocido
- **THEN** la app actualiza el aviso existente sin crear una tarjeta duplicada

### Requirement: Sección Avisos

La app SHALL ofrecer una sección Avisos con la lista de avisos que afectan a los
favoritos, un badge con el número de avisos y un detalle con descripción, instrucción,
favoritos afectados y enlace a AEMET.

#### Scenario: Lista con avisos

- **WHEN** hay avisos que afectan a favoritos
- **THEN** la sección muestra tarjetas con nivel, fenómeno, zona, horas y favoritos
  afectados, ordenadas por prioridad

#### Scenario: Detalle del aviso

- **WHEN** el usuario pulsa una tarjeta
- **THEN** se abre el detalle con la descripción, la instrucción, la lista de favoritos
  afectados y el enlace a la página oficial de AEMET

#### Scenario: Badge del menú

- **WHEN** hay avisos que afectan a favoritos
- **THEN** la entrada Avisos del menú muestra un badge con el número de avisos

#### Scenario: Sin avisos

- **WHEN** AEMET no tiene avisos para los favoritos
- **THEN** la sección muestra un estado vacío y un enlace para consultar el mapa oficial

### Requirement: Estados y semántica de error

La app SHALL mostrar estados explícitos de carga, error, sin favoritos y sin avisos. Un
error de consulta NO SHALL presentarse como ausencia de avisos.

#### Scenario: Cargando

- **WHEN** la sección está consultando AEMET y aún no hay resultados
- **THEN** muestra un estado de carga claro

#### Scenario: Error de consulta

- **WHEN** falla la consulta de avisos
- **THEN** muestra un mensaje que indica que no se han podido consultar y que eso no
  significa que no haya avisos, con opción de reintentar

#### Scenario: Sin avisos para los favoritos

- **WHEN** el feed se ha consultado correctamente y ningún aviso afecta a los favoritos
- **THEN** muestra que no hay avisos para sus favoritos y permite abrir el mapa oficial

#### Scenario: Sin favoritos

- **WHEN** no hay favoritos guardados
- **THEN** muestra el estado vacío con la acción de explorar municipios o estaciones

### Requirement: Resumen en Inicio

La app SHALL mostrar en Inicio un resumen de los avisos que afectan a favoritos y SHALL
permitir abrir la sección Avisos desde ese resumen.

#### Scenario: Inicio con avisos

- **WHEN** hay avisos que afectan a favoritos
- **THEN** Inicio muestra un resumen con el nivel más alto y la acción para ver los
  avisos

#### Scenario: Inicio sin avisos

- **WHEN** no hay avisos que afecten a favoritos
- **THEN** Inicio no muestra el resumen de avisos

### Requirement: Frescura y atribución

La app SHALL mostrar la hora de actualización de AEMET y la atribución «© AEMET. Plan
Meteoalerta», y SHALL enlazar a la página oficial de avisos.

#### Scenario: Datos actualizados

- **WHEN** la app obtiene el feed correctamente
- **THEN** muestra la hora de actualización de AEMET o el tiempo transcurrido

#### Scenario: Atribución visible

- **WHEN** el usuario consulta la sección o el detalle
- **THEN** ve la atribución de AEMET y el enlace a la página oficial

### Requirement: Privacidad y filtrado local

El filtrado SHALL realizarse en el dispositivo. La app SHALL NOT enviar favoritos, clave
ni ubicación a AEMET ni a terceros; las peticiones SHALL limitarse a los recursos
públicos de avisos.

#### Scenario: Petición nativa

- **WHEN** la app consulta los avisos en Android, iOS, Linux o Windows
- **THEN** solo descarga el feed y los CAP públicos y calcula las coincidencias en el
  dispositivo

#### Scenario: Web con proxy

- **WHEN** la app web consulta los avisos
- **THEN** usa la ruta pública del proxy sin token y sin enviar los favoritos

#### Scenario: Sin cuentas ni telemetría

- **WHEN** el usuario utiliza la sección de avisos
- **THEN** no se crea ninguna cuenta ni se envía telemetría

### Requirement: Web/Docker

En la web, la app SHALL obtener el feed y los XML CAP a través de la ruta pública
`/aemet-avisos/` del proxy, sin clave ni token, y SHALL mostrar los mismos estados que en
las apps nativas.

#### Scenario: Web con proxy disponible

- **WHEN** el usuario abre la app web y el proxy responde
- **THEN** la sección carga los avisos desde el mismo origen

#### Scenario: Proxy no disponible

- **WHEN** el proxy no responde
- **THEN** la app muestra el estado de error y permite reintentar

#### Scenario: Sin llamada directa a AEMET desde el navegador

- **WHEN** la app web necesita un recurso de avisos
- **THEN** lo pide al proxy y no directamente a `www.aemet.es`

### Requirement: Plataformas y mapas opcionales

La app SHALL mostrar la sección de avisos en Android, iOS, Linux, Windows y web, y SHALL
funcionar sin mapas y sin clave de AEMET.

#### Scenario: Sin mapas

- **WHEN** el usuario abre la sección sin conexión a teselas o sin radar
- **THEN** los avisos siguen visibles y la app no intenta cargar un mapa

#### Scenario: Pantalla estrecha

- **WHEN** el ancho disponible es de 320 dp
- **THEN** las tarjetas y el detalle se apilan sin desbordamientos ni texto cortado

#### Scenario: Pantalla ancha

- **WHEN** el ancho disponible permite una presentación más amplia
- **THEN** la sección sigue siendo legible y no pierde información
