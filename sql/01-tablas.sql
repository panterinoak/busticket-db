CREATE TABLE dbo.Ruta (
    RutaID int IDENTITY PRIMARY KEY,
    Origen nvarchar(70) NOT NULL, Destino nvarchar(70) NOT NULL,
    UNIQUE (Origen, Destino), CHECK (Origen <> Destino)
);
CREATE TABLE dbo.Bus (
    BusID int IDENTITY PRIMARY KEY, Placa varchar(12) NOT NULL UNIQUE
);
CREATE TABLE dbo.Asiento (
    AsientoID int IDENTITY PRIMARY KEY,
    BusID int NOT NULL REFERENCES dbo.Bus, Numero smallint NOT NULL CHECK (Numero > 0),
    UNIQUE (BusID, Numero), UNIQUE (AsientoID, BusID)
);
CREATE TABLE dbo.Viaje (
    ViajeID int IDENTITY PRIMARY KEY, RutaID int NOT NULL REFERENCES dbo.Ruta,
    BusID int NOT NULL REFERENCES dbo.Bus, SalidaUTC datetime2(0) NOT NULL,
    Tarifa decimal(9,2) NOT NULL CHECK (Tarifa > 0),
    UNIQUE (BusID, SalidaUTC), UNIQUE (ViajeID, BusID)
);
CREATE TABLE dbo.Pasajero (
    PasajeroID int IDENTITY PRIMARY KEY, Operador varchar(100) NOT NULL,
    Documento varchar(16) NOT NULL, Nombre nvarchar(100) NOT NULL,
    UNIQUE (Operador, Documento), UNIQUE (PasajeroID, Operador)
);
CREATE TABLE dbo.Reserva (
    ReservaID int IDENTITY PRIMARY KEY,
    ViajeID int NOT NULL, BusID int NOT NULL, AsientoID int NOT NULL,
    PasajeroID int NOT NULL, Operador varchar(100) NOT NULL,
    Solicitud uniqueidentifier NOT NULL, Estado varchar(12) NOT NULL DEFAULT 'RESERVADA',
    Precio decimal(9,2) NOT NULL CHECK (Precio > 0),
    CreadaUTC datetime2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    UNIQUE (Operador, Solicitud),
    CHECK (Estado IN ('RESERVADA','VENDIDA','CANCELADA')),
    FOREIGN KEY (ViajeID, BusID) REFERENCES dbo.Viaje (ViajeID, BusID),
    FOREIGN KEY (AsientoID, BusID) REFERENCES dbo.Asiento (AsientoID, BusID),
    FOREIGN KEY (PasajeroID, Operador) REFERENCES dbo.Pasajero (PasajeroID, Operador)
);
CREATE TABLE dbo.Pago (
    PagoID int IDENTITY PRIMARY KEY, ReservaID int NOT NULL UNIQUE REFERENCES dbo.Reserva,
    Metodo varchar(16) NOT NULL CHECK (Metodo IN ('EFECTIVO','TRANSFERENCIA')),
    Monto decimal(9,2) NOT NULL CHECK (Monto > 0),
    FechaUTC datetime2(0) NOT NULL DEFAULT SYSUTCDATETIME()
);
CREATE TABLE dbo.Comprobante (
    ComprobanteID int IDENTITY PRIMARY KEY, PagoID int NOT NULL UNIQUE REFERENCES dbo.Pago,
    Numero AS ('BT-' + CONVERT(varchar(12),ComprobanteID)) PERSISTED
);
