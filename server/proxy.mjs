import { createServer } from 'node:http'
import { timingSafeEqual } from 'node:crypto'

const PORT = Number(process.env.PORT ?? 8081)
const AEMET_API_KEY = (process.env.AEMET_API_KEY ?? '').trim()
const PROXY_TOKEN = (process.env.PROXY_TOKEN ?? '').trim()
const ALLOWED_ORIGIN = (process.env.ALLOWED_ORIGIN ?? '').trim()
const MAX_REQUESTS_PER_MINUTE = Number(
  process.env.MAX_REQUESTS_PER_MINUTE ?? 120,
)
const USER_AGENT =
  'TolochaMeteo/0.1 (+https://github.com/izquierdojl/tolochameteo)'

function esJwt(valor) {
  const partes = valor.split('.')
  return (
    valor.startsWith('eyJ') &&
    partes.length === 3 &&
    partes.every(Boolean) &&
    !/\s/.test(valor)
  )
}

if (!esJwt(AEMET_API_KEY)) {
  console.error(
    'AEMET_API_KEY no está definida o no tiene formato JWT (debe empezar por eyJ y tener dos puntos).',
  )
  process.exit(1)
}
if (PROXY_TOKEN.length < 16) {
  console.error('PROXY_TOKEN debe tener al menos 16 caracteres.')
  process.exit(1)
}

const RUTAS = [
  {
    prefijo: '/aemet-api/',
    destino: 'https://opendata.aemet.es/opendata/api/',
    requiereToken: true,
    inyectaClave: true,
  },
  {
    prefijo: '/aemet-sh/',
    destino: 'https://opendata.aemet.es/opendata/sh/',
    requiereToken: true,
    inyectaClave: false,
  },
  {
    prefijo: '/aemet-xml/',
    destino: 'https://www.aemet.es/xml/',
    requiereToken: false,
    inyectaClave: false,
  },
  {
    prefijo: '/aemet-eltiempo/',
    destino: 'https://www.aemet.es/es/api-eltiempo/',
    requiereToken: false,
    inyectaClave: false,
  },
  {
    prefijo: '/aemet-avisos/',
    destino: 'https://www.aemet.es/documentos_d/eltiempo/prediccion/avisos/',
    requiereToken: false,
    inyectaClave: false,
  },
]

const limite = new Map()

function permitirPeticion(ip) {
  const ahora = Date.now()
  const entrada = limite.get(ip)
  if (!entrada || entrada.reinicio <= ahora) {
    limite.set(ip, { contador: 1, reinicio: ahora + 60_000 })
    return true
  }
  if (entrada.contador >= MAX_REQUESTS_PER_MINUTE) return false
  entrada.contador += 1
  return true
}

setInterval(() => {
  const ahora = Date.now()
  for (const [ip, entrada] of limite) {
    if (entrada.reinicio <= ahora) limite.delete(ip)
  }
}, 60_000).unref()

function tokenCorrecto(recibido) {
  if (typeof recibido !== 'string' || recibido.length !== PROXY_TOKEN.length) {
    return false
  }
  return timingSafeEqual(Buffer.from(recibido), Buffer.from(PROXY_TOKEN))
}

function cabecerasCors(req) {
  const origen = req.headers.origin
  if (!ALLOWED_ORIGIN || !origen) return {}
  if (ALLOWED_ORIGIN === '*' || origen === ALLOWED_ORIGIN) {
    return {
      'access-control-allow-origin': ALLOWED_ORIGIN === '*' ? '*' : origen,
      'access-control-allow-methods': 'GET, HEAD, OPTIONS',
      'access-control-allow-headers': 'X-Tolocha-Token, Content-Type',
      'access-control-max-age': '86400',
      vary: 'Origin',
    }
  }
  return {}
}

function responderJson(res, status, cuerpo, extra = {}) {
  const texto = JSON.stringify(cuerpo)
  res.writeHead(status, {
    'content-type': 'application/json; charset=utf-8',
    'content-length': Buffer.byteLength(texto),
    'cache-control': 'no-store',
    ...extra,
  })
  res.end(texto)
}

function limpiarCabeceras(cabeceras, longitud) {
  const resultado = {}
  for (const [clave, valor] of cabeceras.entries()) {
    if (
      [
        'content-encoding',
        'content-length',
        'transfer-encoding',
        'connection',
        'keep-alive',
        'set-cookie',
      ].includes(clave.toLowerCase())
    ) {
      continue
    }
    resultado[clave] = valor
  }
  resultado['content-length'] = String(longitud)
  return resultado
}

async function reenviar(req, res, ruta, cors) {
  const entrada = new URL(req.url, 'http://localhost')
  const prefijo = ruta.prefijo
  if (!entrada.pathname.startsWith(prefijo)) {
    responderJson(res, 404, { error: 'ruta no encontrada' }, cors)
    return
  }

  if (ruta.requiereToken && !tokenCorrecto(req.headers['x-tolocha-token'])) {
    responderJson(
      res,
      401,
      { error: 'token' },
      { ...cors, 'x-tolocha-error': 'token' },
    )
    return
  }

  const sufijo = entrada.pathname.slice(prefijo.length)
  const destino = new URL(`${ruta.destino}${sufijo}`)
  destino.search = entrada.search
  if (ruta.inyectaClave) destino.searchParams.set('api_key', AEMET_API_KEY)

  try {
    const respuesta = await fetch(destino, {
      method: req.method === 'HEAD' ? 'HEAD' : 'GET',
      headers: {
        accept: 'application/json, application/xml, text/xml, image/*, */*',
        'user-agent': USER_AGENT,
      },
      redirect: 'follow',
      signal: AbortSignal.timeout(25_000),
    })
    const cuerpo =
      req.method === 'HEAD' ? Buffer.alloc(0) : Buffer.from(await respuesta.arrayBuffer())
    console.log(
      `${new Date().toISOString()} ${req.method} ${entrada.pathname} -> ${respuesta.status}`,
    )
    res.writeHead(respuesta.status, {
      ...limpiarCabeceras(respuesta.headers, cuerpo.length),
      ...cors,
    })
    res.end(cuerpo)
  } catch (error) {
    console.error(
      `${new Date().toISOString()} ERROR ${entrada.pathname}: ${error.name}`,
    )
    responderJson(
      res,
      502,
      { error: 'AEMET no ha respondido' },
      cors,
    )
  }
}

const servidor = createServer(async (req, res) => {
  const cors = cabecerasCors(req)

  if (req.method === 'OPTIONS') {
    res.writeHead(204, cors)
    res.end()
    return
  }

  if (req.method !== 'GET' && req.method !== 'HEAD') {
    responderJson(res, 405, { error: 'método no permitido' }, cors)
    return
  }

  const ip =
    req.socket.remoteAddress ??
    req.headers['x-forwarded-for']?.toString() ??
    'desconocida'
  if (!permitirPeticion(ip)) {
    responderJson(res, 429, { error: 'demasiadas peticiones' }, cors)
    return
  }

  const ruta = RUTAS.find((elemento) =>
    req.url.startsWith(elemento.prefijo),
  )
  if (!ruta) {
    if (req.url === '/healthz') {
      responderJson(
        res,
        200,
        { ok: true, servicio: 'tolochameteo-proxy' },
        cors,
      )
      return
    }
    responderJson(res, 404, { error: 'ruta no encontrada' }, cors)
    return
  }

  await reenviar(req, res, ruta, cors)
})

servidor.keepAliveTimeout = 60_000
servidor.listen(PORT, '0.0.0.0', () => {
  console.log(`TolochaMeteo proxy escuchando en http://0.0.0.0:${PORT}`)
  console.log('AEMET_API_KEY configurada (valor no registrado).')
})

function cerrar(senal) {
  console.log(`Cerrando por ${senal}…`)
  servidor.close(() => process.exit(0))
  setTimeout(() => process.exit(1), 5_000).unref()
}

process.on('SIGTERM', () => cerrar('SIGTERM'))
process.on('SIGINT', () => cerrar('SIGINT'))
