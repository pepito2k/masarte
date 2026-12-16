# Masarte

App web mobile-first para que el distribuidor de Masarte lleve clientes, productos,
pedidos, entregas y cobros (cuenta corriente por cliente).

Stack: Rails 8.1 (Ruby 4.0.10), PostgreSQL, Hotwire (Turbo + Stimulus), CSS propio sin build.

## Desarrollo local

```bash
export ASDF_RUBY_VERSION=4.0.10   # asdf en esta Mac no lee .ruby-version
bundle install
bin/rails db:prepare              # crea la base, carga catálogo y datos de ejemplo
bin/rails server -p 3070
```

Usuario de desarrollo: `admin@masarte.uy` / `masarte123` (sólo se crea en development).

## Qué hace

- **Inicio**: repartos de hoy, pedidos atrasados, total por cobrar, cobrado y vendido en el mes.
- **Pedidos**: vista por día, pendientes o todos. El formulario lista todos los productos activos
  con botones +/− para cargar cantidades rápido desde el celular. Un pedido se marca
  "entregado y cobrado" o "entregado, queda a cuenta".
- **Clientes**: datos de contacto (llamar, WhatsApp, mapa), saldo de cuenta corriente y movimientos.
  Botón para guardar la ubicación GPS del celular ("Guardar aquí" en la ficha o "Usar mi ubicación
  actual" al editar); con ubicación, el cliente y sus pedidos muestran "Cómo llegar". El navegador
  sólo da la ubicación por HTTPS (o en localhost).
- **Productos**: catálogo por categoría, precio y unidad. Lista de precios imprimible / PDF.
- **Stock**: cada producto tiene stock y un historial de movimientos. Se suma con "Ingreso",
  se corrige con "Ajustar conteo" y baja solo cuando un pedido se entrega (si el pedido se edita,
  vuelve a pendiente o se cancela, se registra la diferencia). Se ve lo reservado en pedidos
  pendientes y hay aviso de stock bajo según el mínimo de cada producto. La pantalla
  **Cargar stock** (`/stock`) permite cargar ingresos o un conteo de todos los productos a la vez.
- **Cobros**: por mes, con totales por forma de pago. Pueden ir a cuenta o a un pedido.
- **Reportes** (`/reportes`, desde Más): ventas entregadas por período (hoy, semana, mes, mes anterior
  o rango), comparación con el período anterior, cobrado, descuentos y ventas por día, categoría,
  producto y cliente.
- **Objetivo diario y medallas**: en Más → Ajustes se carga cuánto vender por día (puede variar
  según el día de la semana; 0 = día libre, no corta la racha) y el % de cada medalla
  (oro 100 %, plata 75 %, bronce 50 % por defecto). Inicio muestra la barra de avance, cuánto falta
  para el oro, la racha de días con medalla y festeja al llegar al oro. **Medallas** (`/medallas`)
  muestra el calendario del mes; Reportes cuenta las medallas del período. Se calcula con lo
  entregado neto de descuentos, igual que Reportes. Sin objetivo cargado no aparece nada.
- **Presupuestos** (`/presupuestos`, desde Más): para un cliente o para alguien que todavía no lo es.
  Cada producto puede llevar precio especial y unidades bonificadas (sin cargo); además hay descuento
  general y una lista de beneficios. Se comparten por WhatsApp o con un link público
  (`/p/<token>`, no pide usuario) que se puede imprimir o guardar en PDF. "Pasar a pedido" crea el pedido
  con los mismos precios, bonificaciones y descuento (si no era cliente, lo da de alta). Las unidades
  bonificadas también descuentan stock al entregar.
- **Usuarios**: alta de personas que pueden entrar, con dos permisos: **Puede editar** o
  **Solo lectura**. Un usuario de solo lectura ve todas las pantallas pero no ve los botones para
  crear, editar o borrar, y el servidor rechaza cualquier cambio que intente. Sólo puede cambiar su
  nombre y contraseña. Nadie puede cambiar su propio permiso, así la app nunca queda sin editores.

El saldo de un cliente es lo entregado menos lo cobrado. Los pedidos pendientes o cancelados no suman.

## Deploy en Coolify

1. Crear un recurso PostgreSQL en Coolify y copiar su URL interna.
2. Crear la aplicación desde el repo con build pack **Dockerfile**, puerto **80**.
3. Variables de entorno:
   - `DATABASE_URL` = URL de la base de Coolify
   - `SECRET_KEY_BASE` = salida de `bin/rails secret`
   - `ADMIN_EMAIL` y `ADMIN_PASSWORD` = primer usuario (se crea al inicializar la base)
4. Healthcheck: `GET /up`.

Al arrancar, el contenedor corre `bin/rails db:prepare`: crea las tablas y, la primera vez,
crea el usuario admin. Los productos se cargan desde la app (el catálogo de ejemplo sólo se usa en desarrollo).

Si una base de producción quedó con los productos de ejemplo de una versión anterior:
`bin/rails masarte:limpiar_productos_de_ejemplo` los lista, y con `CONFIRMAR=1` borra los que
nunca se usaron (sin precio, stock, pedidos ni movimientos).

Coolify termina SSL en su proxy; la app asume HTTPS. Para probar la imagen sin HTTPS:
`FORCE_SSL=false ASSUME_SSL=false`.
