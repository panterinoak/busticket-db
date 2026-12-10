CREATE UNIQUE INDEX UX_Reserva_Ocupacion ON dbo.Reserva(ViajeID, AsientoID)
    WHERE Estado <> 'CANCELADA';
CREATE INDEX IX_Viaje_Busqueda ON dbo.Viaje(RutaID, SalidaUTC) INCLUDE (BusID, Tarifa);
CREATE INDEX IX_Reserva_Pasajero ON dbo.Reserva(PasajeroID, CreadaUTC);
