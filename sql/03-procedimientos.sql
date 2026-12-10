CREATE OR ALTER PROCEDURE dbo.sp_RegistrarReserva
    @Operador varchar(100), @Solicitud uniqueidentifier, @PasajeroID int, @ViajeID int, @AsientoID int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @bus int, @precio decimal(9,2), @salida datetime2, @id int;
        SELECT @bus=BusID, @precio=Tarifa, @salida=SalidaUTC
        FROM dbo.Viaje WITH (UPDLOCK,HOLDLOCK) WHERE ViajeID=@ViajeID;
        IF @bus IS NULL THROW 51004, 'Viaje inexistente.', 1;
        SELECT @id=ReservaID FROM dbo.Reserva WITH (UPDLOCK,HOLDLOCK)
        WHERE Operador=@Operador AND Solicitud=@Solicitud;
        IF @id IS NOT NULL AND NOT EXISTS (
            SELECT 1 FROM dbo.Reserva WHERE ReservaID=@id AND ViajeID=@ViajeID
            AND PasajeroID=@PasajeroID AND AsientoID=@AsientoID)
            THROW 51009, 'La solicitud ya corresponde a otra reserva.', 1;
        IF @id IS NULL
        BEGIN
            IF @salida<=SYSUTCDATETIME() THROW 51009, 'El viaje ya parti�.', 1;
            IF NOT EXISTS (SELECT 1 FROM dbo.Pasajero WHERE PasajeroID=@PasajeroID AND Operador=@Operador)
                THROW 51004, 'Pasajero inexistente.', 1;
            IF NOT EXISTS (SELECT 1 FROM dbo.Asiento WHERE AsientoID=@AsientoID AND BusID=@bus)
                THROW 51004, 'Asiento inexistente para este viaje.', 1;
            IF EXISTS (SELECT 1 FROM dbo.Reserva WHERE ViajeID=@ViajeID AND AsientoID=@AsientoID AND Estado<>'CANCELADA')
                THROW 51009, 'Este asiento ya est� ocupado.', 1;
            INSERT dbo.Reserva(ViajeID,BusID,AsientoID,PasajeroID,Operador,Solicitud,Precio)
                VALUES (@ViajeID,@bus,@AsientoID,@PasajeroID,@Operador,@Solicitud,@precio);
            SET @id=CONVERT(int,SCOPE_IDENTITY());
        END;
        COMMIT;
        SELECT ReservaID,ViajeID,AsientoID,PasajeroID,Estado,Precio FROM dbo.Reserva WHERE ReservaID=@id;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT>0 ROLLBACK;
        THROW;
    END CATCH
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_RegistrarPago
    @Operador varchar(100), @ReservaID int, @Metodo varchar(16)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @estado varchar(12), @monto decimal(9,2), @pago int;
        SELECT @estado=Estado,@monto=Precio FROM dbo.Reserva WITH (UPDLOCK,HOLDLOCK)
        WHERE ReservaID=@ReservaID AND Operador=@Operador;
        IF @estado IS NULL THROW 51004, 'Reserva inexistente.', 1;
        IF @estado='CANCELADA' THROW 51009, 'Reserva cancelada.', 1;
        IF @estado='RESERVADA'
        BEGIN
            IF EXISTS (SELECT 1 FROM dbo.Reserva r JOIN dbo.Viaje v ON v.ViajeID=r.ViajeID
                       WHERE r.ReservaID=@ReservaID AND v.SalidaUTC<=SYSUTCDATETIME())
                THROW 51009, 'El viaje ya parti�.', 1;
            INSERT dbo.Pago(ReservaID,Metodo,Monto) VALUES (@ReservaID,@Metodo,@monto);
            SET @pago=CONVERT(int,SCOPE_IDENTITY());
            INSERT dbo.Comprobante(PagoID) VALUES (@pago);
            UPDATE dbo.Reserva SET Estado='VENDIDA' WHERE ReservaID=@ReservaID;
        END
        ELSE IF EXISTS (SELECT 1 FROM dbo.Pago WHERE ReservaID=@ReservaID AND Metodo<>@Metodo)
            THROW 51009, 'Ya existe un pago con otro m�todo.', 1;
        COMMIT;
        SELECT p.ReservaID,p.PagoID,p.Monto,p.Metodo,c.Numero FROM dbo.Pago p
        JOIN dbo.Comprobante c ON c.PagoID=p.PagoID WHERE p.ReservaID=@ReservaID;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT>0 ROLLBACK;
        THROW;
    END CATCH
END;
