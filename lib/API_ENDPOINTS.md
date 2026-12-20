# Especificación de Backend y API REST — trae.me (v2)

Documento de contrato entre la app **Flutter** y el servidor **Debian 12 + PostgreSQL**.
Base URL sugerida: `https://api.trae.me/v1`

---

## 1. Tablas de Base de Datos (PostgreSQL)

### `usuarios`
- `id` (UUID, PK)
- `nombre` (TEXT)
- `telefono_whatsapp` (TEXT, UNIQUE)
- `password_hash` (TEXT)
- `rol` (ENUM: `cliente`, `cadete`, `comercio`, `admin`)
- `pedidos_completados` (INT, default 0) -> *>= 2 habilita pago en efectivo*
- `activo` (BOOLEAN, default true)

### `cadetes_perfil`
- `usuario_id` (UUID, PK/FK -> usuarios.id)
- `patente_moto` (TEXT)
- `foto_dni_url`, `foto_carnet_url`, `foto_cedula_url`, `foto_seguro_url` (TEXT)
- `estado_validacion` (ENUM: `pendiente`, `aprobado`, `rechazado`)
- `disponible` (BOOLEAN, default false)
- `acepta_efectivo` (BOOLEAN, default true)
- `lat_actual`, `lng_actual` (DOUBLE PRECISION) -> *GPS en vivo del cadete*
- `ultima_actualizacion_gps` (TIMESTAMP)
- `saldo_comision` (NUMERIC, default 0) -> *Negativo = debe comisión; Positivo = saldo a favor*
- `calificacion_promedio` (NUMERIC, default 5.0)
- `cantidad_calificaciones` (INT, default 0)

### `comercios`
- `id` (UUID, PK)
- `propietario_id` (UUID, FK -> usuarios.id)
- `nombre`, `categoria`, `direccion` (TEXT)
- `lat`, `lng` (DOUBLE PRECISION)
- `abierto` (BOOLEAN, default true)
- `alias_cbu` (TEXT)
- `alerta_llamada_ip` (BOOLEAN, default false) -> *Opcional, desactivado al inicio*

### `productos`
- `id` (UUID, PK)
- `comercio_id` (UUID, FK -> comercios.id)
- `nombre`, `descripcion` (TEXT)
- `precio` (NUMERIC)
- `disponible` (BOOLEAN, default true)
- `foto_url` (TEXT)
- `es_foto_generica` (BOOLEAN, default true)

### `pedidos`
- `id` (UUID, PK)
- `codigo` (TEXT, ej: `MAN-105`, `FAR-106`, `PED-107`)
- `tipo` (ENUM: `comercio`, `mandado`, `farmacia`)
- `cliente_id` (UUID, FK -> usuarios.id)
- `comercio_id` (UUID, nullable, FK -> comercios.id)
- `cadete_id` (UUID, nullable, FK -> usuarios.id)
- `comercio_preferido` (TEXT, nullable) -> *Escenario A: almacén/kiosco no adherido*
- `direccion_retiro`, `direccion_entrega` (TEXT)
- `lat_retiro`, `lng_retiro`, `lat_entrega`, `lng_entrega` (DOUBLE PRECISION)
- `detalle` (TEXT)
- `es_ida_y_vuelta` (BOOLEAN, default false) -> *Farmacia con receta en papel o trámite*
- `contingencia_stock` (ENUM: `avisar`, `traer_parecido`, `cancelar`)
- `distancia_entrega_km` (NUMERIC) -> *Ruta óptima congelada*
- `subtotal_productos`, `costo_envio`, `comision_app`, `comision_mp` (NUMERIC)
- `metodo_pago` (ENUM: `transferencia`, `efectivo`)
- `estado` (ENUM: `pendiente_pago`, `en_preparacion`, `buscando_cadete`, `en_camino`, `entregado`, `cancelado`)
- `aceptado_por_comercio` (BOOLEAN, default false) -> *Si es true, no hay cancelación gratuita*
- `calificacion_cadete` (INT, nullable, 1..5)
- `resena_cadete` (TEXT, nullable)
- `created_at` (TIMESTAMP)

### `pedido_mensajes` (Chat interno: Alias del kiosco / comprobante / stock)
- `id` (UUID, PK)
- `pedido_id` (UUID, FK -> pedidos.id)
- `remitente_id` (UUID, FK -> usuarios.id)
- `mensaje` (TEXT)
- `imagen_url` (TEXT, nullable) -> *Foto de ticket o comprobante*
- `created_at` (TIMESTAMP)

---

## 2. Endpoints Principales (REST API)

### Autenticación
| Método | Ruta | Descripción |
| :--- | :--- | :--- |
| `POST` | `/auth/register` | Registro con WhatsApp, nombre, contraseña y rol |
| `POST` | `/auth/login` | Devuelve JWT + perfil del usuario |

### GPS y Cotización Congelada
| Método | Ruta | Descripción |
| :--- | :--- | :--- |
| `POST` | `/envios/cotizar` | Recibe `lat/lng` retiro y entrega + `es_ida_y_vuelta`. Calcula ruta óptima (OSRM/OpenStreetMap) y devuelve precio congelado (tarifa fija hasta 15 cuadras + extra por cuadra excedente, con ~6% MP incluido). |
| `PATCH` | `/cadetes/ubicacion` | El cadete envía `{ "lat": -27.289, "lng": -60.412 }` cada 15–30 seg mientras está `disponible: true`. |

### Pedidos (Vecino, Comercio y Cadete)
| Método | Ruta | Descripción |
| :--- | :--- | :--- |
| `POST` | `/pedidos` | Crea pedido (`comercio`, `mandado` o `farmacia`). Valida que clientes con `< 2` pedidos solo usen `transferencia`. |
| `GET` | `/pedidos/mis-pedidos` | Historial y pedidos activos del vecino. |
| `GET` | `/pedidos/radar` | Lista de pedidos disponibles para el cadete. Calcula **Tramo 1** (GPS cadete -> retiro) + **Tramo 2** (retiro -> cliente) y **ganancia neta**. Prioriza 20–30 seg antes a cadetes con `calificacion >= 4.5`. Filtra efectivo si `saldo_comision <= -3000` o `acepta_efectivo == false`. |
| `PATCH` | `/pedidos/:id/aceptar-comercio` | Comercio acepta pedido (`aceptado_por_comercio = true`, bloquea cancelación gratis). |
| `PATCH` | `/pedidos/:id/listo` | Comercio marca listo (`estado = buscando_cadete`). |
| `PATCH` | `/pedidos/:id/tomar` | Cadete toma el viaje (`estado = en_camino`). |
| `PATCH` | `/pedidos/:id/entregar` | Cadete entrega (`estado = entregado`), suma `pedidos_completados` del vecino y actualiza `saldo_comision` del cadete. |
| `PATCH` | `/pedidos/:id/cancelar` | Cancela pedido. Si era efectivo y `aceptado_por_comercio == true`, resetea `pedidos_completados = 0`. |
| `POST` | `/pedidos/:id/calificar` | Vecino envía `{ "estrellas": 5, "resena": "..." }` y recalcula promedio del cadete. |

### Chat Interno (Escenario A)
| Método | Ruta | Descripción |
| :--- | :--- | :--- |
| `GET` | `/pedidos/:id/mensajes` | Lista mensajes del chat del pedido. |
| `POST` | `/pedidos/:id/mensajes` | Envía texto o foto (ticket / comprobante de transferencia al kiosco). |

### Comercios y Menú (Escenario B)
| Método | Ruta | Descripción |
| :--- | :--- | :--- |
| `GET` | `/comercios` | Lista comercios adheridos y sus productos activos. |
| `GET` | `/plantillas/:rubro` | Devuelve los 15–20 productos clásicos precargados del rubro. |
| `POST` | `/comercios/:id/productos/lote` | Alta rápida de productos seleccionados desde la plantilla. |
| `PATCH` | `/productos/:id` | Actualiza `precio`, `disponible` (interruptor de stock) o `foto_url` (foto real). |

### Billetera Híbrida del Cadete y Admin
| Método | Ruta | Descripción |
| :--- | :--- | :--- |
| `POST` | `/cadetes/recargar-saldo` | Registra carga opcional de saldo a favor o pago de comisión. |
| `PATCH` | `/admin/cadetes/:id/validar` | Aprueba o rechaza documentación del cadete. |
| `GET` | `/admin/alertas` | Cadetes con `calificacion < 3.5` o pedidos sin aceptar > 2 min (dispara WhatsApp automático). |

---

## 3. Reglas de Tiempo Real y Alertas (Backend)
1. **Tiempo real:** Usar WebSockets (o polling cada 5s en MVP) para actualizar el Radar de cadetes, tablero de comercios y chat interno.
2. **Escalera de alertas al comercio:**
   - **Minuto 0:** Push + alarma sonora en la app.
   - **Minuto 2 (sin aceptar):** Mensaje automático por WhatsApp al local.
   - **Minuto 5 (sin aceptar):** Cancelación automática + aviso al vecino.