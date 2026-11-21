#!/usr/bin/env python3
"""Genera los catálogos locales de municipios y estaciones.

Los catálogos se empaquetan como assets para que la búsqueda por nombre,
provincia, comunidad autónoma y proximidad funcione sin depender de una
llamada a la API de AEMET.

Fuentes:
  * Municipios y coordenadas: ManuelCebreiro/spanish-cities-info (ISC), a
    partir del INE (relación de municipios 2026) y del centroide municipal
    de georef-spain-municipio (Opendatasoft, CC BY 4.0, datos IGN).
  * Estaciones y coordenadas: inventario de estaciones de AEMET OpenData,
    instantánea publicada en MatheusFeijoo/Aemet_collection (2026-02-18).
    Los datos originales son de AEMET (reutilización autorizada citando a
    AEMET como autora).

Uso: python3 scripts/generate_catalogs.py
"""

from __future__ import annotations

import json
import re
import urllib.request
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
DESTINO = RAIZ / "assets" / "data"
CACHE = Path("/tmp/opencode/tolochameteo-catalogs")

CIUDADES_URL = (
    "https://raw.githubusercontent.com/ManuelCebreiro/spanish-cities-info/"
    "main/src/data/cities.json"
)
PROVINCIAS_URL = (
    "https://raw.githubusercontent.com/ManuelCebreiro/spanish-cities-info/"
    "main/src/data/provinceCommunityMap.json"
)
ESTACIONES_URL = (
    "https://raw.githubusercontent.com/MatheusFeijoo/Aemet_collection/"
    "main/aemet_stations_20260218_130609.json"
)

PROVINCIAS = {
    "01": "Araba",
    "02": "Albacete",
    "03": "Alacant",
    "04": "Almería",
    "05": "Ávila",
    "06": "Badajoz",
    "07": "Illes Balears",
    "08": "Barcelona",
    "09": "Burgos",
    "10": "Cáceres",
    "11": "Cádiz",
    "12": "Castelló",
    "13": "Ciudad Real",
    "14": "Córdoba",
    "15": "A Coruña",
    "16": "Cuenca",
    "17": "Girona",
    "18": "Granada",
    "19": "Guadalajara",
    "20": "Gipuzkoa",
    "21": "Huelva",
    "22": "Huesca",
    "23": "Jaén",
    "24": "León",
    "25": "Lleida",
    "26": "La Rioja",
    "27": "Lugo",
    "28": "Madrid",
    "29": "Málaga",
    "30": "Murcia",
    "31": "Navarra",
    "32": "Ourense",
    "33": "Asturias",
    "34": "Palencia",
    "35": "Las Palmas",
    "36": "Pontevedra",
    "37": "Salamanca",
    "38": "Santa Cruz de Tenerife",
    "39": "Cantabria",
    "40": "Segovia",
    "41": "Sevilla",
    "42": "Soria",
    "43": "Tarragona",
    "44": "Teruel",
    "45": "Toledo",
    "46": "València",
    "47": "Valladolid",
    "48": "Bizkaia",
    "49": "Zamora",
    "50": "Zaragoza",
    "51": "Ceuta",
    "52": "Melilla",
}

COMUNIDADES = {
    "01": "País Vasco",
    "02": "Castilla-La Mancha",
    "03": "Comunitat Valenciana",
    "04": "Andalucía",
    "05": "Castilla y León",
    "06": "Extremadura",
    "07": "Illes Balears",
    "08": "Cataluña",
    "09": "Castilla y León",
    "10": "Extremadura",
    "11": "Andalucía",
    "12": "Comunitat Valenciana",
    "13": "Castilla-La Mancha",
    "14": "Andalucía",
    "15": "Galicia",
    "16": "Castilla-La Mancha",
    "17": "Cataluña",
    "18": "Andalucía",
    "19": "Castilla-La Mancha",
    "20": "País Vasco",
    "21": "Andalucía",
    "22": "Aragón",
    "23": "Andalucía",
    "24": "Castilla y León",
    "25": "Cataluña",
    "26": "La Rioja",
    "27": "Galicia",
    "28": "Madrid",
    "29": "Andalucía",
    "30": "Murcia",
    "31": "Navarra",
    "32": "Galicia",
    "33": "Asturias",
    "34": "Castilla y León",
    "35": "Canarias",
    "36": "Galicia",
    "37": "Castilla y León",
    "38": "Canarias",
    "39": "Cantabria",
    "40": "Castilla y León",
    "41": "Andalucía",
    "42": "Castilla y León",
    "43": "Cataluña",
    "44": "Aragón",
    "45": "Castilla-La Mancha",
    "46": "Comunitat Valenciana",
    "47": "Castilla y León",
    "48": "País Vasco",
    "49": "Castilla y León",
    "50": "Aragón",
    "51": "Ceuta",
    "52": "Melilla",
}


def descargar(url: str, nombre: str) -> Path:
    CACHE.mkdir(parents=True, exist_ok=True)
    destino = CACHE / nombre
    if not destino.exists():
        print(f"Descargando {url}")
        with urllib.request.urlopen(url, timeout=90) as respuesta:
            destino.write_bytes(respuesta.read())
    return destino


def coordenada_dms(valor: str) -> float | None:
    if not valor:
        return None
    texto = valor.strip().upper().replace(" ", "")
    hemisferio = texto[-1]
    if hemisferio not in "NSEW":
        return None
    digitos = re.sub(r"\D", "", texto[:-1])
    if len(digitos) < 5:
        return None
    if len(digitos) == 5:
        digitos = digitos.zfill(6)
    grados = int(digitos[0:2])
    minutos = int(digitos[2:4])
    segundos = int(digitos[4:6])
    decimal = grados + minutos / 60 + segundos / 3600
    if hemisferio in "SW":
        decimal = -decimal
    return round(decimal, 5)


def numero(valor: object) -> float | None:
    if valor in (None, ""):
        return None
    try:
        return float(str(valor).replace(",", "."))
    except ValueError:
        return None


def generar_municipios() -> None:
    ciudades = json.loads(descargar(CIUDADES_URL, "cities.json").read_text())
    comunidades = json.loads(
        descargar(PROVINCIAS_URL, "provinceCommunityMap.json").read_text()
    )

    municipios = []
    for provincia, lista in ciudades.items():
        comunidad = comunidades.get(provincia)
        if not comunidad:
            raise SystemExit(f"Sin comunidad para la provincia {provincia}")
        for nombre, ine, lat, lon in lista:
            municipios.append(
                {
                    "id": str(ine).zfill(5),
                    "n": nombre,
                    "p": provincia,
                    "c": comunidad,
                    "lat": round(float(lat), 4),
                    "lon": round(float(lon), 4),
                }
            )

    municipios.sort(key=lambda m: (m["n"].casefold(), m["id"]))
    salida = DESTINO / "municipios.json"
    salida.write_text(
        json.dumps(municipios, ensure_ascii=False, separators=(",", ":")) + "\n"
    )
    print(f"{salida.relative_to(RAIZ)}: {len(municipios)} municipios")


def generar_estaciones() -> None:
    datos = json.loads(descargar(ESTACIONES_URL, "estaciones.json").read_text())
    estaciones = []
    vistos = set()
    for estacion in datos["stations"]:
        identificador = estacion.get("station_id", "").strip()
        if not identificador or identificador in vistos:
            continue
        codigo_provincia = str(estacion.get("province_code", "")).zfill(2)
        provincia = PROVINCIAS.get(codigo_provincia)
        comunidad = COMUNIDADES.get(codigo_provincia)
        if not provincia or not comunidad:
            continue
        lat = coordenada_dms(estacion.get("latitude", ""))
        lon = coordenada_dms(estacion.get("longitude", ""))
        if lat is None or lon is None:
            continue
        vistos.add(identificador)
        estaciones.append(
            {
                "id": identificador,
                "n": estacion.get("station_name", "").strip(),
                "p": provincia,
                "c": comunidad,
                "lat": lat,
                "lon": lon,
                "alt": int(numero(estacion.get("altitude")) or 0),
            }
        )

    estaciones.sort(key=lambda e: (e["n"].casefold(), e["id"]))
    salida = DESTINO / "estaciones.json"
    salida.write_text(
        json.dumps(estaciones, ensure_ascii=False, separators=(",", ":")) + "\n"
    )
    print(f"{salida.relative_to(RAIZ)}: {len(estaciones)} estaciones")


def main() -> None:
    DESTINO.mkdir(parents=True, exist_ok=True)
    generar_municipios()
    generar_estaciones()


if __name__ == "__main__":
    main()
