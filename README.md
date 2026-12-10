# BusTicket � Base de datos
SQL Server 2022. Ocho tablas del negocio: Ruta, Bus, Asiento, Viaje, Pasajero, Reserva, Pago y Comprobante. El diagrama se encuentra en `diagrama.svg`.

## Ejecutar junto al backend
Mantenga las carpetas `busticket-db` y `busticket-api` en el mismo directorio. Siga el README de la API. El servicio de migraci�n aplica los cuatro archivos en orden, registra sus nombres y omite los ya aplicados. La tabla t�cnica Migracion pertenece al instalador.

## Ejecutar el esquema por separado en SSMS
Cree una base vac�a para las pruebas, selecci�nela en SSMS y ejecute por orden:
1. `sql/01-tablas.sql`: tablas, claves for�neas compuestas y restricciones.
2. `sql/02-indices.sql`: unicidad de la ocupaci�n y b�squeda.
3. `sql/03-procedimientos.sql`: reserva y pago con transacciones.
4. `sql/04-datos.sql`: dos rutas, dos buses de 12 asientos y tres salidas una semana despu�s de la instalaci�n.

En una base de demostraci�n reci�n creada, `pruebas/reglas.sql` verifica la repetici�n de solicitudes, el conflicto de asiento, la unicidad del comprobante y otra salida del mismo bus. El script genera operaciones ficticias. GitHub Actions lo ejecuta en una instancia nueva y temporal. Use la instalaci�n por migraciones o la manual en bases distintas.

## Regla de venta
Una reserva est� RESERVADA, VENDIDA o CANCELADA. La cancelaci�n libera la plaza y conserva su historia. Las reservas se mantienen hasta cancelaci�n o venta. Los viajes pasados quedan fuera de la b�squeda y de nuevas ventas. Un pago corresponde a una sola reserva. Los importes se expresan en soles (PEN).
